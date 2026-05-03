import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class CryptoService {
  final Dio _dio = Dio();
  
  // Base URLs for production APIs
  final String _exchangeBaseUrl = dotenv.env['EXCHANGE_API_URL'] ?? 'https://api.coinbase.com/v2';
  final String _apiKey = dotenv.env['EXCHANGE_API_KEY'] ?? '';

  /// Converts a specified amount of fiat currency to crypto immediately.
  /// This is an atomic operation in the production workflow.
  Future<Map<String, dynamic>> convertFiatToCrypto({
    required double amount,
    required String currency,
    required String targetCrypto,
  }) async {
    try {
      // 1. Get current exchange rate
      final rateResponse = await _dio.get('$_exchangeBaseUrl/prices/$currency-$targetCrypto/spot');
      final double rate = double.parse(rateResponse.data['data']['amount']);

      // 2. Execute buy/swap order
      // IMPORTANT: In production, this requires signed requests and secure API handling.
      // This is a structural representation of the conversion call.
      final response = await _dio.post(
        '$_exchangeBaseUrl/accounts/primary/buys',
        data: {
          'amount': amount,
          'currency': currency,
          'payment_method': 'fiat_account_id', // Linked from the POS payment
        },
        options: Options(headers: {
          'Authorization': 'Bearer $_apiKey',
          'CB-VERSION': '2021-01-01',
        }),
      );

      return {
        'status': 'success',
        'cryptoAmount': amount / rate,
        'rate': rate,
        'transactionId': response.data['data']['id'],
        'timestamp': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      throw Exception('Crypto conversion failed: $e');
    }
  }
}
