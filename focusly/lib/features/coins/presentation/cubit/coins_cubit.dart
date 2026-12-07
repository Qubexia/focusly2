import 'dart:async';

import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:paymob/paymob.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/localization/app_l10n.dart';
import '../../../../core/services/paymob_transaction.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/coins_repository.dart';
import '../../data/models/coin_models.dart';

part 'coins_state.dart';

/// App-wide wallet: the balance shown in the chip, the AI feature costs, the
/// store's packages and the Paymob purchase flow.
class CoinsCubit extends Cubit<CoinsState> {
  CoinsCubit({CoinsRepository? repository})
    : _repository = repository ?? CoinsRepository(),
      super(const CoinsState());

  final CoinsRepository _repository;

  /// Reloads balance and costs. Safe to call often; failures keep the last
  /// known wallet so the chip never flickers to zero on a bad connection.
  Future<CoinWallet?> refreshWallet() async {
    emit(state.copyWith(isLoadingWallet: true));
    try {
      final wallet = await _repository.getWallet();
      emit(state.copyWith(wallet: wallet, isLoadingWallet: false));
      return wallet;
    } catch (_) {
      emit(state.copyWith(isLoadingWallet: false));
      return state.wallet;
    }
  }

  /// The server answered with a fresh balance (e.g. after an AI job was
  /// charged) — show it without another round trip.
  void setBalance(int balance) {
    final wallet = state.wallet;
    if (wallet == null) {
      unawaited(refreshWallet());
      return;
    }
    emit(state.copyWith(wallet: wallet.copyWith(balance: balance)));
  }

  Future<void> loadPackages() async {
    emit(state.copyWith(isLoadingPackages: true, clearPackagesError: true));
    try {
      final packages = await _repository.getPackages();
      emit(state.copyWith(packages: packages, isLoadingPackages: false));
    } catch (_) {
      emit(
        state.copyWith(
          isLoadingPackages: false,
          packagesError: AppL10n.current.coinsLoadFailed,
        ),
      );
    }
  }

  void reset() => emit(const CoinsState());

  void clearFeedback() => emit(state.copyWith(clearFeedback: true));

  Future<void> buy(CoinPackage package) async {
    if (state.purchasingPackageId != null) return;
    emit(state.copyWith(purchasingPackageId: package.id, clearFeedback: true));
    try {
      final checkout = await _repository.createCheckout(package.id);
      final publicKey = (checkout['publicKey'] as String?)?.trim() ?? '';
      final clientSecret = (checkout['clientSecret'] as String?)?.trim() ?? '';
      final checkoutUrl = (checkout['checkoutUrl'] as String?)?.trim() ?? '';
      final canUseNativeSdk =
          checkout['canUseNativeSdk'] == true ||
          clientSecret.startsWith('egy_csk_') ||
          clientSecret.startsWith('csk_');

      if (canUseNativeSdk && publicKey.isNotEmpty && clientSecret.isNotEmpty) {
        await _payWithNativeSdk(
          package: package,
          publicKey: publicKey,
          clientSecret: clientSecret,
        );
        return;
      }

      // Legacy / VPC integrations cannot use the native SDK — open the hosted
      // page; the payment-return deep link brings the user back to the store.
      if (checkoutUrl.isNotEmpty && await _openHostedCheckout(checkoutUrl)) {
        _finish(CoinsFeedbackType.info, AppL10n.current.coinsCompletePaymentInBrowser);
        return;
      }

      _finish(CoinsFeedbackType.error, AppL10n.current.subscriptionPaymobUnavailable);
    } on DioException catch (e) {
      debugPrint('[Coins] checkout failed status=${e.response?.statusCode} data=${e.response?.data}');
      // Server-side failures carry operator text ("set PAYMOB_API_KEY…");
      // students get the plain "payments unavailable" line instead.
      final status = e.response?.statusCode ?? 0;
      final data = e.response?.data;
      if (data is Map && data['code'] == 'EMAIL_VERIFICATION_REQUIRED') {
        _finish(CoinsFeedbackType.verifyEmail, AppL10n.current.coinsVerifyEmailTitle);
        return;
      }
      _finish(
        CoinsFeedbackType.error,
        status >= 500 || status == 0
            ? AppL10n.current.subscriptionPaymobUnavailable
            : _extractMessage(e),
      );
    } catch (e, st) {
      debugPrint('[Coins] checkout failed: $e\n$st');
      _finish(CoinsFeedbackType.error, AppL10n.current.subscriptionCheckoutFailed);
    }
  }

  Future<void> _payWithNativeSdk({
    required CoinPackage package,
    required String publicKey,
    required String clientSecret,
  }) async {
    final balanceBefore = state.wallet?.balance;
    final PaymobPaymentResult result;
    try {
      result = await Paymob.pay(
        publicKey: publicKey,
        clientSecret: clientSecret,
        appName: 'Zakerly',
        buttonBackgroundColor: AppColors.premium,
        buttonTextColor: Colors.white,
        saveCardDefault: false,
        showSaveCard: true,
      );
    } on PlatformException catch (e) {
      debugPrint('[Coins] Paymob SDK error code=${e.code} message=${e.message}');
      _finish(
        CoinsFeedbackType.error,
        e.message?.trim().isNotEmpty == true
            ? e.message!.trim()
            : AppL10n.current.subscriptionPaymentFailed,
      );
      return;
    }

    final message = result.errorMessage?.trim();
    if (result.isSuccessful) {
      final txId = extractPaymobTransactionId(result.transactionDetails);
      if (txId != null) {
        try {
          await _repository.confirmSdkPayment(txId);
        } catch (e) {
          // The Paymob webhook credits the coins anyway; keep polling below.
          debugPrint('[Coins] confirm-sdk failed, waiting for webhook: $e');
        }
      }
      final credited = await waitForCredit(balanceBefore: balanceBefore);
      _finish(
        credited ? CoinsFeedbackType.purchased : CoinsFeedbackType.info,
        credited
            ? AppL10n.current.coinsPurchaseSuccess(package.coins)
            : AppL10n.current.coinsPurchaseProcessing,
      );
      return;
    }

    if (result.status == PaymobTransactionStatus.pending) {
      _finish(CoinsFeedbackType.info, AppL10n.current.coinsPurchaseProcessing);
      unawaited(waitForCredit(balanceBefore: balanceBefore));
      return;
    }

    _finish(
      CoinsFeedbackType.error,
      message?.isNotEmpty == true
          ? message!
          : result.status == PaymobTransactionStatus.rejected
          ? AppL10n.current.subscriptionPaymentRejected
          : AppL10n.current.subscriptionPaymentFailed,
    );
  }

  /// Polls the wallet until the balance grows past [balanceBefore] — the
  /// webhook can land a moment after the SDK or browser reports success.
  Future<bool> waitForCredit({
    int? balanceBefore,
    int attempts = 8,
    Duration interval = const Duration(milliseconds: 1500),
  }) async {
    final before = balanceBefore ?? state.wallet?.balance ?? 0;
    for (var i = 0; i < attempts; i++) {
      final wallet = await refreshWallet();
      if (wallet != null && wallet.balance > before) return true;
      if (i < attempts - 1) await Future<void>.delayed(interval);
    }
    return false;
  }

  void _finish(CoinsFeedbackType type, String message) {
    emit(
      state.copyWith(
        clearPurchasing: true,
        feedbackType: type,
        feedbackMessage: message,
      ),
    );
  }

  Future<bool> _openHostedCheckout(String checkoutUrl) async {
    final uri = Uri.tryParse(checkoutUrl);
    if (uri == null) return false;
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('[Coins] could not open hosted checkout: $e');
      return false;
    }
  }

  String _extractMessage(DioException e) {
    final data = e.response?.data;
    if (data is Map) {
      final message = data['message'];
      if (message is String && message.trim().isNotEmpty) return message.trim();
      if (message is List && message.isNotEmpty) return message.join('; ');
    }
    return AppL10n.current.commonError;
  }
}
