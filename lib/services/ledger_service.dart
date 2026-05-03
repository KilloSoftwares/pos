import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class LedgerService {
  final Dio _dio = Dio();
  final String _backendUrl = dotenv.env['BACKEND_API_URL'] ?? 'https://api.antigravity.io';

  /// Records a double-entry ledger record for the fiat payment and crypto conversion.
  Future<void> recordTransaction({
    required String fiatTxnId,
    required double fiatAmount,
    required String currency,
    required String cryptoTxnId,
    required double cryptoAmount,
    required String cryptoAsset,
  }) async {
    try {
      await _dio.post('$_backendUrl/ledger/record', data: {
        'fiat_entry': {
          'transaction_id': fiatTxnId,
          'amount': fiatAmount,
          'currency': currency,
          'type': 'CREDIT',
        },
        'crypto_entry': {
          'transaction_id': cryptoTxnId,
          'amount': cryptoAmount,
          'asset': cryptoAsset,
          'type': 'DEBIT',
        },
        'timestamp': DateTime.now().toIso8601String(),
        'status': 'RECONCILED',
      });
    } catch (e) {
      // In production, failed ledger entries must be queued for retry (Kafka/RabbitMQ as per architecture)
      throw Exception('Failed to record ledger entry: $e');
    }
  }
}
