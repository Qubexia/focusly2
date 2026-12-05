import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:zakerly/l10n/app_localizations.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/models/coin_models.dart';
import '../cubit/coins_cubit.dart';

/// Coin amounts are always whole numbers; group digits in the user's locale.
String formatCoinCount(BuildContext context, int coins) =>
    NumberFormat.decimalPattern(Localizations.localeOf(context).toString()).format(coins);

/// Price in the smallest unit (piastres) → "50 EGP" / "50 ج.م".
/// Local symbols students actually read on price tags; intl's defaults
/// ("E£", "£E") look foreign in both languages.
const _localCurrencySymbols = {
  'EGP': {'ar': 'ج.م', 'en': 'EGP'},
  'SAR': {'ar': 'ر.س', 'en': 'SAR'},
};

String formatCoinPrice(BuildContext context, int cents, String currency) {
  final locale = Localizations.localeOf(context).toString();
  final amount = cents / 100;
  final digits = cents % 100 == 0 ? 0 : 2;
  final lang = Localizations.localeOf(context).languageCode;
  final symbol = _localCurrencySymbols[currency.toUpperCase()]?[lang];
  if (symbol != null) {
    final number = NumberFormat.decimalPatternDigits(locale: 'en', decimalDigits: digits)
        .format(amount);
    return lang == 'ar' ? '$number $symbol' : '$symbol $number';
  }
  try {
    return NumberFormat.simpleCurrency(locale: locale, name: currency, decimalDigits: digits)
        .format(amount);
  } catch (_) {
    return '${amount.toStringAsFixed(digits)} $currency';
  }
}

class CoinIcon extends StatelessWidget {
  const CoinIcon({super.key, this.size = 18});

  final double size;

  /// The app's own coin: gold with the AI sparkle, deliberately not a
  /// currency sign — coins are not dollars or pounds.
  static const String asset = 'assets/icons/coin.svg';

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SvgPicture.asset(asset, width: size, height: size),
    );
  }
}

/// Compact balance pill for app bars. Tapping opens the coin store.
class CoinBalanceChip extends StatelessWidget {
  const CoinBalanceChip({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BlocBuilder<CoinsCubit, CoinsState>(
      buildWhen: (a, b) => a.wallet?.balance != b.wallet?.balance,
      builder: (context, state) {
        final balance = state.wallet?.balance;
        return Semantics(
          button: true,
          label: balance == null ? l10n.coinsStoreTitle : l10n.coinsBalanceSemantic(balance),
          child: Material(
            color: AppColors.coin.withValues(alpha: isDark ? 0.18 : 0.14),
            shape: const StadiumBorder(),
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: () => context.push('/coins'),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CoinIcon(size: 18),
                    const SizedBox(width: 6),
                    Text(
                      balance == null ? '—' : formatCoinCount(context, balance),
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: isDark ? AppColors.coin : AppColors.coinDeep,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// "Costs 5 coins · you have 20" — shown before an AI action is confirmed.
class CoinCostNote extends StatelessWidget {
  const CoinCostNote({super.key, required this.feature});

  final String feature;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BlocBuilder<CoinsCubit, CoinsState>(
      builder: (context, state) {
        final wallet = state.wallet;
        if (wallet == null) return const SizedBox.shrink();
        final cost = wallet.costOf(feature);
        final enough = wallet.balance >= cost;
        final color = enough
            ? (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight)
            : AppColors.error;
        return Row(
          children: [
            const CoinIcon(size: 18),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                cost == 0
                    ? l10n.coinsFeatureFree
                    : l10n.coinsCostNote(cost, wallet.balance),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Checks the wallet before an AI action that costs [feature] coins. Returns
/// true when the user can go ahead; otherwise shows the "not enough coins"
/// sheet. The server re-checks anyway — this only saves a wasted upload.
Future<bool> ensureCoinsFor(BuildContext context, String feature) async {
  final cubit = context.read<CoinsCubit>();
  final wallet = cubit.state.wallet ?? await cubit.refreshWallet();
  if (wallet == null) return true; // Offline: let the server decide.
  final cost = wallet.costOf(feature);
  if (wallet.balance >= cost) return true;
  if (!context.mounted) return false;
  await showInsufficientCoinsSheet(
    context,
    InsufficientCoins(required: cost, balance: wallet.balance),
  );
  return false;
}

Future<void> showInsufficientCoinsSheet(BuildContext context, InsufficientCoins info) {
  context.read<CoinsCubit>().setBalance(info.balance);
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) {
      final l10n = AppLocalizations.of(sheetContext);
      final theme = Theme.of(sheetContext);
      final isDark = theme.brightness == Brightness.dark;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.coin.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const CoinIcon(size: 26),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.coinsNotEnoughTitle,
                      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                info.required > 0
                    ? l10n.coinsNotEnoughBody(info.required, info.balance)
                    : l10n.coinsNotEnoughBodyGeneric,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  context.push('/coins');
                },
                icon: const Icon(Icons.account_balance_wallet_rounded),
                label: Text(l10n.coinsGetMore),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(sheetContext).pop(),
                child: Text(l10n.commonNotNow),
              ),
            ],
          ),
        ),
      );
    },
  );
}
