import 'package:flutter/material.dart';
import '../models/database_helper.dart';
import '../models/user.dart';
import '../models/transaction.dart';

class UserProvider extends ChangeNotifier {
  User? _currentUser;
  bool _isLoading = false;
  List<Transaction> _transactions = [];

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  List<Transaction> get transactions => _transactions;

  UserProvider() {
    _loadUser();
  }

  Future<void> _loadUser() async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = await DatabaseHelper.instance.getDefaultUser();
      if (user != null) {
        _currentUser = user;
        await loadTransactions();
      }
    } catch (e) {
      debugPrint('Error loading user: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadTransactions() async {
    if (_currentUser == null) return;

    try {
      final transactionsData = await DatabaseHelper.instance
          .getTransactionsByUserId(_currentUser!.id!);
      // Clear the existing list and add all items from the result
      _transactions = List<Transaction>.from(transactionsData);
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading transactions: $e');
    }
  }

  Future<void> updateBalance(double amount) async {
    if (_currentUser == null) return;

    try {
      final updatedUser = _currentUser!.copyWith(
        balance: _currentUser!.balance + amount,
      );

      await DatabaseHelper.instance.updateUser(updatedUser);
      _currentUser = updatedUser;
      notifyListeners();
    } catch (e) {
      debugPrint('Error updating balance: $e');
      rethrow;
    }
  }

  Future<void> addTransaction(
    TransactionType type,
    double amount,
    String description, {
    String? transactionId,
  }) async {
    if (_currentUser == null) return;

    try {
      final transaction = Transaction(
        userId: _currentUser!.id!,
        type: type,
        amount: amount,
        description: description,
        transactionId: transactionId,
        createdAt: DateTime.now(),
      );

      await DatabaseHelper.instance.createTransaction(transaction);

      // Update user balance based on transaction type
      double balanceChange = 0;
      if (type == TransactionType.deposit || type == TransactionType.gameWin) {
        balanceChange = amount;
      } else if (type == TransactionType.withdrawal ||
          type == TransactionType.gameLoss) {
        balanceChange = -amount;
      }

      // Only update earnings for game wins
      double earningsChange = type == TransactionType.gameWin ? amount : 0;

      final updatedUser = _currentUser!.copyWith(
        balance: _currentUser!.balance + balanceChange,
        totalEarnings: _currentUser!.totalEarnings + earningsChange,
      );

      await DatabaseHelper.instance.updateUser(updatedUser);
      _currentUser = updatedUser;

      await loadTransactions();
    } catch (e) {
      debugPrint('Error adding transaction: $e');
      rethrow;
    }
  }

  Future<void> updateUserStats({int? gamesPlayed, int? wins}) async {
    if (_currentUser == null) return;

    try {
      final updatedUser = _currentUser!.copyWith(
        totalGamesPlayed: _currentUser!.totalGamesPlayed + (gamesPlayed ?? 0),
        totalWins: _currentUser!.totalWins + (wins ?? 0),
      );

      await DatabaseHelper.instance.updateUser(updatedUser);
      _currentUser = updatedUser;
      notifyListeners();
    } catch (e) {
      debugPrint('Error updating user stats: $e');
    }
  }
}
