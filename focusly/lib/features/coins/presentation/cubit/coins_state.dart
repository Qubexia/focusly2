part of 'coins_cubit.dart';

enum CoinsFeedbackType { none, purchased, info, error, verifyEmail }

class CoinsState extends Equatable {
  const CoinsState({
    this.wallet,
    this.packages = const [],
    this.isLoadingWallet = false,
    this.isLoadingPackages = false,
    this.packagesError,
    this.purchasingPackageId,
    this.feedbackType = CoinsFeedbackType.none,
    this.feedbackMessage,
  });

  /// Null until the first successful load.
  final CoinWallet? wallet;
  final List<CoinPackage> packages;
  final bool isLoadingWallet;
  final bool isLoadingPackages;
  final String? packagesError;

  /// The package whose checkout is in progress; blocks a second purchase.
  final String? purchasingPackageId;
  final CoinsFeedbackType feedbackType;
  final String? feedbackMessage;

  bool get isPurchasing => purchasingPackageId != null;

  CoinsState copyWith({
    CoinWallet? wallet,
    List<CoinPackage>? packages,
    bool? isLoadingWallet,
    bool? isLoadingPackages,
    String? packagesError,
    bool clearPackagesError = false,
    String? purchasingPackageId,
    bool clearPurchasing = false,
    CoinsFeedbackType? feedbackType,
    String? feedbackMessage,
    bool clearFeedback = false,
  }) {
    return CoinsState(
      wallet: wallet ?? this.wallet,
      packages: packages ?? this.packages,
      isLoadingWallet: isLoadingWallet ?? this.isLoadingWallet,
      isLoadingPackages: isLoadingPackages ?? this.isLoadingPackages,
      packagesError: clearPackagesError ? null : (packagesError ?? this.packagesError),
      purchasingPackageId:
          clearPurchasing ? null : (purchasingPackageId ?? this.purchasingPackageId),
      feedbackType: clearFeedback ? CoinsFeedbackType.none : (feedbackType ?? this.feedbackType),
      feedbackMessage: clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
    );
  }

  @override
  List<Object?> get props => [
    wallet,
    packages,
    isLoadingWallet,
    isLoadingPackages,
    packagesError,
    purchasingPackageId,
    feedbackType,
    feedbackMessage,
  ];
}
