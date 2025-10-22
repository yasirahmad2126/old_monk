import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:uuid/uuid.dart';

import '../models/transaction.dart';
import '../providers/user_provider.dart';

class PaymentService {
  static final PaymentService _instance = PaymentService._internal();
  final Razorpay _razorpay = Razorpay();
  final Uuid _uuid = const Uuid();
  late UserProvider _userProvider;

  // Completer to handle async payment results
  Completer<Map<String, dynamic>>? _paymentCompleter;

  factory PaymentService() {
    return _instance;
  }

  PaymentService._internal() {
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  void initialize(UserProvider userProvider) {
    _userProvider = userProvider;
  }

  Future<Map<String, dynamic>> initiatePayment({
    required double amount,
    required String name,
    required String email,
    String? description,
  }) async {
    _paymentCompleter = Completer<Map<String, dynamic>>();

    try {
      final String keyId = dotenv.get(
        'RAZORPAY_KEY_ID',
        fallback: 'rzp_test_123456789',
      );
      final orderId = _uuid.v4();

      final options = {
        'key': keyId,
        'amount':
            (amount * 100).toInt(), // Amount in the smallest currency unit
        'name': 'Gambling Games App',
        'order_id': orderId,
        'description': description ?? 'Add money to wallet',
        'timeout': 120, // in seconds
        'prefill': {'name': name, 'email': email},
        'theme': {'color': '#6C5CE7'},
      };

      _razorpay.open(options);
      return await _paymentCompleter!.future;
    } catch (e) {
      debugPrint('Error initializing payment: $e');
      _paymentCompleter!.completeError('Failed to initialize payment: $e');
      return await _paymentCompleter!.future;
    }
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    try {
      _userProvider.addTransaction(
        TransactionType.deposit,
        _getAmountFromResponse(response),
        'Deposit via Razorpay',
        transactionId: response.paymentId,
      );

      _paymentCompleter?.complete({
        'success': true,
        'paymentId': response.paymentId,
        'orderId': response.orderId,
        'signature': response.signature,
      });
    } catch (e) {
      debugPrint('Error handling success: $e');
      _paymentCompleter?.completeError('Failed to process payment: $e');
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    _paymentCompleter?.complete({
      'success': false,
      'code': response.code.toString(),
      'message': response.message ?? 'Payment failed',
    });
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    _paymentCompleter?.complete({
      'success': true,
      'externalWallet': response.walletName,
    });
  }

  // Extract amount from successful payment response
  double _getAmountFromResponse(PaymentSuccessResponse response) {
    // In a real app, you'd parse this from the response or maintain it in state
    // For this simplified example, we'll return a default amount
    return 100.0; // This should be the actual amount the user paid
  }

  Future<bool> initiateWithdrawal(
    UserProvider userProvider,
    double amount,
  ) async {
    // In a real app, this would interact with Razorpay's payout API
    // For this demo, we'll simulate a successful withdrawal
    try {
      if (userProvider.currentUser!.balance < amount) {
        return false;
      }

      await userProvider.addTransaction(
        TransactionType.withdrawal,
        amount,
        'Withdrawal request',
        transactionId: 'W-${_uuid.v4().substring(0, 8)}',
      );

      return true;
    } catch (e) {
      debugPrint('Error processing withdrawal: $e');
      return false;
    }
  }

  void dispose() {
    _razorpay.clear();
  }
}
