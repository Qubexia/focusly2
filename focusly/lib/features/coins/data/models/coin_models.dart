import 'package:equatable/equatable.dart';

/// AI features that cost coins. Keys match the backend's `aiFeatureCosts`.
class AiFeature {
  AiFeature._();

  static const studyPack = 'study_pack';
  static const examQuestions = 'exam_questions';
  static const quiz = 'quiz';
  static const explain = 'explain';
  static const solve = 'solve';
  static const audioSurcharge = 'audio_surcharge';
}

class CoinWallet extends Equatable {
  const CoinWallet({
    required this.balance,
    required this.costs,
    required this.currency,
  });

  final int balance;

  /// Coins each AI feature costs right now (admin-controlled).
  final Map<String, int> costs;
  final String currency;

  int costOf(String feature) => costs[feature] ?? 0;

  bool canAfford(String feature) => balance >= costOf(feature);

  CoinWallet copyWith({int? balance}) =>
      CoinWallet(balance: balance ?? this.balance, costs: costs, currency: currency);

  factory CoinWallet.fromJson(Map<String, dynamic> json) {
    final rawCosts = json['costs'];
    return CoinWallet(
      balance: (json['balance'] as num?)?.toInt() ?? 0,
      costs: rawCosts is Map
          ? rawCosts.map((k, v) => MapEntry(k.toString(), (v as num?)?.toInt() ?? 0))
          : const {},
      currency: (json['currency'] as String?) ?? 'EGP',
    );
  }

  @override
  List<Object?> get props => [balance, costs, currency];
}

class CoinPackage extends Equatable {
  const CoinPackage({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.coins,
    required this.priceCents,
    required this.currency,
    this.badge,
  });

  final String id;
  final String nameAr;
  final String nameEn;
  final int coins;

  /// Smallest currency unit (piastres) — divide by 100 only for display.
  final int priceCents;
  final String currency;
  final String? badge;

  String nameFor(String languageCode) => languageCode == 'ar' ? nameAr : nameEn;

  factory CoinPackage.fromJson(Map<String, dynamic> json) {
    return CoinPackage(
      id: json['id'] as String,
      nameAr: (json['nameAr'] as String?) ?? '',
      nameEn: (json['nameEn'] as String?) ?? '',
      coins: (json['coins'] as num?)?.toInt() ?? 0,
      priceCents: (json['priceCents'] as num?)?.toInt() ?? 0,
      currency: (json['currency'] as String?) ?? 'EGP',
      badge: (json['badge'] as String?)?.trim().isNotEmpty == true
          ? (json['badge'] as String).trim()
          : null,
    );
  }

  @override
  List<Object?> get props => [id, nameAr, nameEn, coins, priceCents, currency, badge];
}

enum CoinTransactionType { purchase, welcome, grant, spend, refund, adminAdjust, unknown }

class CoinTransaction extends Equatable {
  const CoinTransaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.createdAt,
    this.balanceAfter,
    this.feature,
    this.note,
  });

  final String id;
  final CoinTransactionType type;

  /// Signed: positive adds coins, negative takes them.
  final int amount;
  final int? balanceAfter;
  final String? feature;
  final String? note;
  final DateTime createdAt;

  static CoinTransactionType _parseType(String? raw) {
    switch (raw) {
      case 'purchase':
        return CoinTransactionType.purchase;
      case 'welcome':
        return CoinTransactionType.welcome;
      case 'grant':
        return CoinTransactionType.grant;
      case 'spend':
        return CoinTransactionType.spend;
      case 'refund':
        return CoinTransactionType.refund;
      case 'admin_adjust':
        return CoinTransactionType.adminAdjust;
      default:
        return CoinTransactionType.unknown;
    }
  }

  factory CoinTransaction.fromJson(Map<String, dynamic> json) {
    return CoinTransaction(
      id: json['id'] as String,
      type: _parseType(json['type'] as String?),
      amount: (json['amount'] as num?)?.toInt() ?? 0,
      balanceAfter: (json['balanceAfter'] as num?)?.toInt(),
      feature: json['feature'] as String?,
      note: json['note'] as String?,
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '')?.toLocal() ?? DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [id, type, amount, balanceAfter, feature, note, createdAt];
}

class CoinTransactionPage {
  const CoinTransactionPage({required this.items, this.nextCursor});

  final List<CoinTransaction> items;
  final String? nextCursor;

  factory CoinTransactionPage.fromJson(Map<String, dynamic> json) {
    final items = json['items'];
    return CoinTransactionPage(
      items: items is List
          ? items
              .whereType<Map<String, dynamic>>()
              .map(CoinTransaction.fromJson)
              .toList()
          : const [],
      nextCursor: json['nextCursor'] as String?,
    );
  }
}

/// The backend refused an AI request because the wallet is short.
/// Parsed from HTTP 402 `{ code: INSUFFICIENT_COINS, details: { required, balance } }`.
class InsufficientCoins {
  const InsufficientCoins({required this.required, required this.balance});

  final int required;
  final int balance;

  int get missing => (required - balance).clamp(0, required);

  static InsufficientCoins? fromResponse(int? statusCode, Object? data) {
    if (statusCode != 402 || data is! Map) return null;
    if (data['code'] != 'INSUFFICIENT_COINS') return null;
    final details = data['details'];
    if (details is! Map) return const InsufficientCoins(required: 0, balance: 0);
    return InsufficientCoins(
      required: (details['required'] as num?)?.toInt() ?? 0,
      balance: (details['balance'] as num?)?.toInt() ?? 0,
    );
  }
}
