import 'package:flutter_test/flutter_test.dart';
import 'package:zakerly/core/services/paymob_transaction.dart';
import 'package:zakerly/features/coins/data/models/coin_models.dart';

void main() {
  group('CoinWallet', () {
    test('parses balance and per-feature costs', () {
      final wallet = CoinWallet.fromJson({
        'balance': 42,
        'costs': {'study_pack': 10, 'audio_surcharge': 5},
        'currency': 'EGP',
      });
      expect(wallet.balance, 42);
      expect(wallet.costOf(AiFeature.studyPack), 10);
      expect(wallet.canAfford(AiFeature.studyPack), isTrue);
    });

    test('a feature missing from costs is free', () {
      final wallet = CoinWallet.fromJson({'balance': 0, 'costs': {}});
      expect(wallet.costOf(AiFeature.studyPack), 0);
      expect(wallet.canAfford(AiFeature.studyPack), isTrue);
    });

    test('cannot afford when the balance is short', () {
      final wallet = CoinWallet.fromJson({
        'balance': 3,
        'costs': {'study_pack': 10},
      });
      expect(wallet.canAfford(AiFeature.studyPack), isFalse);
    });
  });

  group('CoinTransactionPage', () {
    test('parses every ledger type and the cursor', () {
      final page = CoinTransactionPage.fromJson({
        'items': [
          for (final type in [
            'purchase',
            'welcome',
            'grant',
            'spend',
            'refund',
            'admin_adjust',
            'something_new',
          ])
            {
              'id': type,
              'type': type,
              'amount': type == 'spend' ? -10 : 10,
              'balanceAfter': 20,
              'createdAt': '2026-12-01T10:00:00.000Z',
            },
        ],
        'nextCursor': 'abc',
      });
      expect(page.nextCursor, 'abc');
      expect(page.items.map((t) => t.type), [
        CoinTransactionType.purchase,
        CoinTransactionType.welcome,
        CoinTransactionType.grant,
        CoinTransactionType.spend,
        CoinTransactionType.refund,
        CoinTransactionType.adminAdjust,
        CoinTransactionType.unknown,
      ]);
      expect(page.items[3].amount, -10);
    });

    test('last page has no cursor', () {
      final page = CoinTransactionPage.fromJson({'items': [], 'nextCursor': null});
      expect(page.items, isEmpty);
      expect(page.nextCursor, isNull);
    });
  });

  group('InsufficientCoins.fromResponse', () {
    test('reads required and balance from a 402', () {
      final info = InsufficientCoins.fromResponse(402, {
        'code': 'INSUFFICIENT_COINS',
        'message': 'Not enough coins',
        'details': {'required': 10, 'balance': 4},
      });
      expect(info, isNotNull);
      expect(info!.required, 10);
      expect(info.balance, 4);
      expect(info.missing, 6);
    });

    test('ignores other errors', () {
      expect(InsufficientCoins.fromResponse(400, {'code': 'INSUFFICIENT_COINS'}), isNull);
      expect(InsufficientCoins.fromResponse(402, {'code': 'OTHER'}), isNull);
      expect(InsufficientCoins.fromResponse(402, 'oops'), isNull);
      expect(InsufficientCoins.fromResponse(null, null), isNull);
    });
  });

  group('extractPaymobTransactionId', () {
    test('accepts every key spelling the SDK uses', () {
      expect(extractPaymobTransactionId({'id': 1}), '1');
      expect(extractPaymobTransactionId({'transaction_id': '2'}), '2');
      expect(extractPaymobTransactionId({'transactionId': 3}), '3');
      expect(extractPaymobTransactionId({'transactionID': ' 4 '}), '4');
    });

    test('returns null when there is no id', () {
      expect(extractPaymobTransactionId(null), isNull);
      expect(extractPaymobTransactionId({}), isNull);
      expect(extractPaymobTransactionId({'id': '  '}), isNull);
    });
  });
}
