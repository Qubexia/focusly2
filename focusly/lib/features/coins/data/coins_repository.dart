import 'package:dio/dio.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import 'models/coin_models.dart';

class CoinsRepository {
  CoinsRepository({Dio? dio}) : _dio = dio ?? ApiClient.instance;

  final Dio _dio;

  Future<CoinWallet> getWallet() async {
    final response = await _dio.get(ApiEndpoints.coinsWallet);
    return CoinWallet.fromJson(response.data as Map<String, dynamic>);
  }

  Future<List<CoinPackage>> getPackages() async {
    final response = await _dio.get(ApiEndpoints.coinsPackages);
    final data = response.data;
    if (data is! List) return const [];
    return data.whereType<Map<String, dynamic>>().map(CoinPackage.fromJson).toList();
  }

  Future<CoinTransactionPage> getTransactions({String? cursor, int limit = 20}) async {
    final response = await _dio.get(
      ApiEndpoints.coinsTransactions,
      queryParameters: {'limit': limit, if (cursor != null) 'cursor': cursor},
    );
    return CoinTransactionPage.fromJson(response.data as Map<String, dynamic>);
  }

  /// Starts a Paymob checkout for [packageId]. The server records what is
  /// being bought; the coins credited come from that record, not the client.
  Future<Map<String, dynamic>> createCheckout(String packageId) async {
    final response = await _dio.post(
      ApiEndpoints.subscriptionPaymobCheckout,
      data: {'packageId': packageId},
    );
    return response.data as Map<String, dynamic>;
  }

  /// Asks the server to verify a native-SDK payment with Paymob and credit it.
  Future<void> confirmSdkPayment(String transactionId) async {
    await _dio.post(
      ApiEndpoints.subscriptionPaymobConfirmSdk,
      data: {'transactionId': transactionId},
    );
  }
}
