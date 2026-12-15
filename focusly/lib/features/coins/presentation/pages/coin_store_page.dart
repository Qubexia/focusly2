import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:zakerly/l10n/app_localizations.dart';

import '../../../../core/services/payment_flow_guard.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../auth/data/repositories/auth_repository_impl.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event_state.dart';
import '../../../ai/data/models/ai_models.dart';
import '../../../ai/presentation/widgets/ai_type_style.dart';
import '../../data/models/coin_models.dart';
import '../cubit/coins_cubit.dart';
import '../widgets/coin_widgets.dart';

/// Buy coins. Also the landing page of the Paymob return deep link
/// (`paymentResult` = `1` success, `0` failure).
class CoinStorePage extends StatefulWidget {
  const CoinStorePage({super.key, this.paymentResult});

  final String? paymentResult;

  @override
  State<CoinStorePage> createState() => _CoinStorePageState();
}

class _CoinStorePageState extends State<CoinStorePage> {
  @override
  void initState() {
    super.initState();
    final cubit = context.read<CoinsCubit>();
    unawaited(cubit.refreshWallet());
    unawaited(cubit.loadPackages());
    WidgetsBinding.instance.addPostFrameCallback((_) => _handlePaymentReturn());
  }

  @override
  void didUpdateWidget(covariant CoinStorePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.paymentResult != null && widget.paymentResult != oldWidget.paymentResult) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _handlePaymentReturn());
    }
  }

  /// Back from the hosted Paymob page: the webhook credits the coins, so wait
  /// for the balance to move rather than trusting the redirect.
  Future<void> _handlePaymentReturn() async {
    final result = widget.paymentResult;
    if (result == null || !mounted) return;
    final l10n = AppLocalizations.of(context);
    if (result != '1') {
      _snack(l10n.subscriptionPaymentNotCompleted, isError: true);
      return;
    }
    if (!PaymentFlowGuard.instance.claimSuccessHandling()) return;
    final cubit = context.read<CoinsCubit>();
    final before = cubit.state.wallet?.balance;
    _snack(l10n.coinsPurchaseProcessing);
    final credited = await cubit.waitForCredit(balanceBefore: before);
    if (!mounted) return;
    _snack(credited ? l10n.coinsPurchaseCredited : l10n.coinsPurchaseProcessing);
  }

  /// Purchases need a verified email; offer to send the link right here.
  Future<void> _askToVerifyEmail() async {
    final l10n = AppLocalizations.of(context);
    final authState = context.read<AuthBloc>().state;
    final email =
        authState is AuthAuthenticated ? authState.user.email : '';
    final send = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.mark_email_unread_outlined,
            size: 36, color: AppColors.primary),
        title: Text(l10n.coinsVerifyEmailTitle, textAlign: TextAlign.center),
        content: Text(
          l10n.coinsVerifyEmailBody(email),
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.coinsVerifyEmailSend),
          ),
        ],
      ),
    );
    if (send != true || !mounted) return;
    try {
      await AuthRepository().resendVerificationEmail();
      if (!mounted) return;
      _snack(l10n.profileVerificationEmailSent);
    } catch (_) {
      if (!mounted) return;
      _snack(l10n.profileVerificationEmailError, isError: true);
    }
  }

  void _snack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? AppColors.error : null,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
        ),
      );
  }

  Future<void> _refresh() async {
    final cubit = context.read<CoinsCubit>();
    await Future.wait([cubit.refreshWallet(), cubit.loadPackages()]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<CoinsCubit, CoinsState>(
      listenWhen: (a, b) =>
          b.feedbackType != CoinsFeedbackType.none &&
          b.feedbackMessage != null &&
          (a.feedbackType != b.feedbackType || a.feedbackMessage != b.feedbackMessage),
      listener: (context, state) {
        if (state.feedbackType == CoinsFeedbackType.verifyEmail) {
          context.read<CoinsCubit>().clearFeedback();
          unawaited(_askToVerifyEmail());
          return;
        }
        _snack(state.feedbackMessage!, isError: state.feedbackType == CoinsFeedbackType.error);
        context.read<CoinsCubit>().clearFeedback();
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.coinsStoreTitle),
            actions: [
              IconButton(
                tooltip: l10n.coinsHistoryTitle,
                onPressed: () => context.push('/coins/history'),
                icon: const Icon(Icons.history_rounded),
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                _BalanceCard(wallet: state.wallet),
                const SizedBox(height: 24),
                Text(
                  l10n.coinsChoosePackage,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                ..._packages(context, state),
                const SizedBox(height: 20),
                if (state.wallet != null) _CostsCard(wallet: state.wallet!),
                const SizedBox(height: 12),
                Text(
                  l10n.coinsStoreFootnote,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _packages(BuildContext context, CoinsState state) {
    final l10n = AppLocalizations.of(context);
    if (state.isLoadingPackages && state.packages.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 32),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (state.packagesError != null && state.packages.isEmpty) {
      return [
        _Message(
          text: state.packagesError!,
          action: TextButton(
            onPressed: () => context.read<CoinsCubit>().loadPackages(),
            child: Text(l10n.commonRetry),
          ),
        ),
      ];
    }
    if (state.packages.isEmpty) {
      return [_Message(text: l10n.coinsNoPackages)];
    }
    final cheapestPerCoin = state.packages
        .map((p) => p.priceCents / p.coins)
        .reduce((a, b) => a < b ? a : b);
    return [
      for (final package in state.packages)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _PackageCard(
            package: package,
            isBestValue:
                state.packages.length > 1 && package.priceCents / package.coins == cheapestPerCoin,
            isBuying: state.purchasingPackageId == package.id,
            disabled: state.isPurchasing,
            onBuy: () => context.read<CoinsCubit>().buy(package),
          ),
        ),
    ];
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.wallet});

  final CoinWallet? wallet;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: AppColors.premiumGradient,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.coinsYourBalance,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  wallet == null ? '—' : formatCoinCount(context, wallet!.balance),
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  l10n.coinsUnit,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: const CoinIcon(size: 40),
          ),
        ],
      ),
    );
  }
}

class _PackageCard extends StatelessWidget {
  const _PackageCard({
    required this.package,
    required this.isBestValue,
    required this.isBuying,
    required this.disabled,
    required this.onBuy,
  });

  final CoinPackage package;
  final bool isBestValue;
  final bool isBuying;
  final bool disabled;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final lang = Localizations.localeOf(context).languageCode;
    final badge = package.badge ?? (isBestValue ? l10n.coinsBestValue : null);
    final highlighted = package.badge != null || isBestValue;

    return Material(
      color: isDark ? AppColors.cardDark : AppColors.cardLight,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: highlighted
              ? AppColors.primary
              : (isDark ? AppColors.borderDark : AppColors.borderLight),
          width: highlighted ? 1.6 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: disabled ? null : onBuy,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.coin.withValues(alpha: isDark ? 0.16 : 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const CoinIcon(size: 32),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (badge != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          badge,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                    ],
                    Text(
                      l10n.coinsAmount(package.coins),
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                    ),
                    Text(
                      package.nameFor(lang),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: disabled ? null : onBuy,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(96, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                child: isBuying
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                      )
                    : Text(formatCoinPrice(context, package.priceCents, package.currency)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What each AI feature costs, so students know what a package buys.
class _CostsCard extends StatelessWidget {
  const _CostsCard({required this.wallet});

  final CoinWallet wallet;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final rows = <(IconData, String, String)>[
      for (final type in AiJobType.values)
        (AiTypeStyle.of(type).icon, type.title(l10n), type.key),
      (Icons.graphic_eq_rounded, l10n.coinsFeatureAudio, AiFeature.audioSurcharge),
    ];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.secondaryLight,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.coinsWhatCostsTitle,
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          for (final (icon, label, feature) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.cardDark : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, size: 20, color: AppColors.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
                  Text(
                    wallet.costOf(feature) == 0
                        ? l10n.coinsFree
                        : l10n.coinsAmount(wallet.costOf(feature)),
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          Text(text, textAlign: TextAlign.center),
          if (action != null) ...[const SizedBox(height: 8), action!],
        ],
      ),
    );
  }
}
