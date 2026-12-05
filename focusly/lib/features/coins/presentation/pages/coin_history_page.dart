import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:zakerly/l10n/app_localizations.dart';

import '../../../../core/theme/app_colors.dart';
import '../../data/coins_repository.dart';
import '../../data/models/coin_models.dart';
import '../widgets/coin_widgets.dart';

/// Every coin movement on the user's wallet, newest first, loaded in pages.
class CoinHistoryPage extends StatefulWidget {
  const CoinHistoryPage({super.key, this.repository});

  final CoinsRepository? repository;

  @override
  State<CoinHistoryPage> createState() => _CoinHistoryPageState();
}

class _CoinHistoryPageState extends State<CoinHistoryPage> {
  late final CoinsRepository _repository = widget.repository ?? CoinsRepository();
  final _scroll = ScrollController();
  final List<CoinTransaction> _items = [];
  String? _cursor;
  bool _hasMore = true;
  bool _loading = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 300) _loadMore();
    });
    _loadMore();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    setState(() {
      _items.clear();
      _cursor = null;
      _hasMore = true;
      _failed = false;
    });
    await _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final page = await _repository.getTransactions(cursor: _cursor);
      if (!mounted) return;
      setState(() {
        _items.addAll(page.items);
        _cursor = page.nextCursor;
        _hasMore = page.nextCursor != null;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.coinsHistoryTitle)),
      body: RefreshIndicator(
        onRefresh: _reload,
        child: _items.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const SizedBox(height: 120),
                  Center(
                    child: _loading
                        ? const CircularProgressIndicator()
                        : Column(
                            children: [
                              Text(_failed ? l10n.coinsLoadFailed : l10n.coinsHistoryEmpty),
                              if (_failed)
                                TextButton(onPressed: _reload, child: Text(l10n.commonRetry)),
                            ],
                          ),
                  ),
                ],
              )
            : ListView.separated(
                controller: _scroll,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                itemCount: _items.length + (_hasMore || _failed ? 1 : 0),
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  if (index >= _items.length) {
                    return Padding(
                      padding: const EdgeInsets.all(16),
                      child: Center(
                        child: _failed
                            ? TextButton(onPressed: _loadMore, child: Text(l10n.commonRetry))
                            : const CircularProgressIndicator(),
                      ),
                    );
                  }
                  return _TransactionTile(transaction: _items[index]);
                },
              ),
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.transaction});

  final CoinTransaction transaction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final t = transaction;
    final positive = t.amount > 0;
    final (IconData icon, String title) = switch (t.type) {
      CoinTransactionType.purchase => (Icons.add_card_rounded, l10n.coinsTxPurchase),
      CoinTransactionType.welcome => (Icons.celebration_rounded, l10n.coinsTxWelcome),
      CoinTransactionType.grant => (Icons.redeem_rounded, l10n.coinsTxGrant),
      CoinTransactionType.spend => (Icons.auto_awesome_rounded, _featureLabel(l10n, t.feature)),
      CoinTransactionType.refund => (Icons.settings_backup_restore_rounded, l10n.coinsTxRefund),
      CoinTransactionType.adminAdjust => (Icons.support_agent_rounded, l10n.coinsTxAdjust),
      CoinTransactionType.unknown => (Icons.swap_vert_rounded, l10n.coinsTxOther),
    };
    final locale = Localizations.localeOf(context).toString();
    final date = DateFormat.yMMMd(locale).add_jm().format(t.createdAt);
    final sign = positive ? '+' : '−';

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: (positive ? AppColors.coin : AppColors.primary).withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: positive ? AppColors.coinDeep : AppColors.primary, size: 22),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(date),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '$sign${formatCoinCount(context, t.amount.abs())}',
            textDirection: TextDirection.ltr,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w900,
              color: positive
                  ? const Color(0xFF12B76A)
                  : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
            ),
          ),
          if (t.balanceAfter != null)
            Text(
              l10n.coinsBalanceAfter(t.balanceAfter!),
              style: theme.textTheme.bodySmall,
            ),
        ],
      ),
    );
  }

  String _featureLabel(AppLocalizations l10n, String? feature) {
    switch (feature) {
      case AiFeature.studyPack:
        return l10n.coinsFeatureStudyPack;
      default:
        return l10n.coinsTxSpend;
    }
  }
}
