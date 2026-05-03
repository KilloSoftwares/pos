import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'crypto_service.dart';
import 'ledger_service.dart';

enum PaymentStatus { success, failure, pending, converting }

class PaymentService {
  final CryptoService _cryptoService = CryptoService();
  final LedgerService _ledgerService = LedgerService();
  final Dio _dio = Dio();
  
  final String _backendUrl = dotenv.env['BACKEND_API_URL'] ?? 'https://api.antigravity.io';
  bool isDemo = true; // Default to demo mode for testing

  /// Processes a payment via Stripe and immediately triggers crypto conversion.
  Future<Map<String, dynamic>> processProductionPayment({
    required double amount,
    required String currency,
    bool convertToCrypto = true,
  }) async {
    if (isDemo) {
      await Future.delayed(const Duration(seconds: 2)); // Simulate network
      return {
        'status': PaymentStatus.success,
        'fiatTransactionId': 'pi_demo_${DateTime.now().millisecondsSinceEpoch}',
        'cryptoResult': {
          'transactionId': '0x${DateTime.now().millisecondsSinceEpoch}demo',
          'cryptoAmount': amount / 67000.0,
          'asset': 'BTC',
        },
      };
    }

    try {
      // 1. Create PaymentIntent on the backend
      final response = await _dio.post('$_backendUrl/create-payment-intent', data: {
        'amount': (amount * 100).toInt(), // Cents
        'currency': currency,
      });

      final paymentIntentData = response.data;

      // 2. Confirm the payment using the Stripe SDK
      await Stripe.instance.confirmPayment(
        paymentIntentClientSecret: paymentIntentData['client_secret'],
        data: const PaymentMethodParams.card(
          paymentMethodData: PaymentMethodData(),
        ),
      );

      // 3. Immediate Crypto Conversion
      if (convertToCrypto) {
        final cryptoResult = await _cryptoService.convertFiatToCrypto(
          amount: amount,
          currency: currency.toUpperCase(),
          targetCrypto: 'USDC',
        );

        // 4. Record to Ledger
        await _ledgerService.recordTransaction(
          fiatTxnId: paymentIntentData['id'],
          fiatAmount: amount,
          currency: currency,
          cryptoTxnId: cryptoResult['transactionId'],
          cryptoAmount: cryptoResult['cryptoAmount'],
          cryptoAsset: 'USDC',
        );

        return {
          'status': PaymentStatus.success,
          'fiatTransactionId': paymentIntentData['id'],
          'cryptoResult': cryptoResult,
        };
      }

      return {
        'status': PaymentStatus.success,
        'fiatTransactionId': paymentIntentData['id'],
      };
    } catch (e) {
      return {
        'status': PaymentStatus.failure,
        'error': e.toString(),
      };
    }
  }

  Future<String> generatePaymentLink(double amount) async {
    await Future.delayed(const Duration(seconds: 1));
    return 'https://pay.antigravity.io/v1/${DateTime.now().millisecondsSinceEpoch}';
  }
}
