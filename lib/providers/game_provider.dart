import 'dart:math';
import 'package:flutter/material.dart';
import '../models/database_helper.dart';
import '../models/game.dart';
import '../models/transaction.dart';
import './user_provider.dart';

class GameProvider extends ChangeNotifier {
  final Random _random = Random();
  List<GameHistory> _gameHistory = [];
  bool _isLoading = false;
  GameType? _currentGame;

  List<GameHistory> get gameHistory => _gameHistory;
  bool get isLoading => _isLoading;
  GameType? get currentGame => _currentGame;

  Future<void> loadGameHistory(int userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _gameHistory = await DatabaseHelper.instance.getGameHistoryByUserId(
        userId,
      );
    } catch (e) {
      debugPrint('Error loading game history: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setCurrentGame(GameType gameType) {
    _currentGame = gameType;
    notifyListeners();
  }

  Future<Map<String, dynamic>> playLuckySpin(
    UserProvider userProvider,
    double betAmount,
  ) async {
    // Wheel sections (1x, 0x, 2x, 0x, 3x, 0x, 1.5x, 0x)
    final List<double> multipliers = [1.0, 0.0, 2.0, 0.0, 3.0, 0.0, 1.5, 0.0];
    final int index = _random.nextInt(multipliers.length);
    final double multiplier = multipliers[index];

    return _processGameResult(
      userProvider,
      GameType.luckySpin,
      betAmount,
      multiplier > 0,
      betAmount * multiplier,
      'Landed on ${multiplier}x multiplier',
    );
  }

  Future<Map<String, dynamic>> playNumberGuess(
    UserProvider userProvider,
    double betAmount,
    int userGuess,
  ) async {
    // User guesses a number between 1 and 10
    final int correctNumber = _random.nextInt(10) + 1;
    final bool isWin = userGuess == correctNumber;

    return _processGameResult(
      userProvider,
      GameType.numberGuess,
      betAmount,
      isWin,
      isWin ? betAmount * 5.0 : 0.0,
      'Your guess: $userGuess, Correct number: $correctNumber',
    );
  }

  Future<Map<String, dynamic>> playCoinFlip(
    UserProvider userProvider,
    double betAmount,
    bool isHeads,
  ) async {
    // Coin flip (true = Heads, false = Tails)
    final bool coinResult = _random.nextBool();
    final bool isWin = coinResult == isHeads;

    return _processGameResult(
      userProvider,
      GameType.coinFlip,
      betAmount,
      isWin,
      isWin ? betAmount * 1.95 : 0.0,
      'Your choice: ${isHeads ? 'Heads' : 'Tails'}, Result: ${coinResult ? 'Heads' : 'Tails'}',
    );
  }

  Future<Map<String, dynamic>> playDiceRoll(
    UserProvider userProvider,
    double betAmount,
    int userChoice,
  ) async {
    // Dice roll (1-6)
    final int diceResult = _random.nextInt(6) + 1;
    final bool isWin = userChoice == diceResult;

    return _processGameResult(
      userProvider,
      GameType.diceRoll,
      betAmount,
      isWin,
      isWin ? betAmount * 5.0 : 0.0,
      'Your choice: $userChoice, Dice rolled: $diceResult',
    );
  }

  Future<Map<String, dynamic>> _processGameResult(
    UserProvider userProvider,
    GameType gameType,
    double betAmount,
    bool isWin,
    double winAmount,
    String gameDetails,
  ) async {
    if (userProvider.currentUser == null) {
      throw Exception('No user found!');
    }

    // Record game history
    final gameHistory = GameHistory(
      userId: userProvider.currentUser!.id!,
      gameType: gameType,
      betAmount: betAmount,
      winAmount: winAmount,
      isWin: isWin,
      gameDetails: gameDetails,
      playedAt: DateTime.now(),
    );

    await DatabaseHelper.instance.createGameHistory(gameHistory);

    // Update user's game stats
    await userProvider.updateUserStats(gamesPlayed: 1, wins: isWin ? 1 : 0);

    // Record financial transaction
    await userProvider.addTransaction(
      isWin ? TransactionType.gameWin : TransactionType.gameLoss,
      isWin ? winAmount : betAmount,
      isWin
          ? 'Won ${winAmount.toStringAsFixed(2)} from ${GameConfigs.getGameByType(gameType).name}'
          : 'Lost ${betAmount.toStringAsFixed(2)} on ${GameConfigs.getGameByType(gameType).name}',
    );

    // Reload game history
    await loadGameHistory(userProvider.currentUser!.id!);

    // Return result for UI feedback
    return {
      'isWin': isWin,
      'betAmount': betAmount,
      'winAmount': winAmount,
      'gameDetails': gameDetails,
    };
  }

  Future<List<Map<String, dynamic>>> getLeaderboard(
    String type,
    int limit,
  ) async {
    switch (type) {
      case 'earnings':
        return await DatabaseHelper.instance.getTopEarners(limit);
      case 'wins':
        return await DatabaseHelper.instance.getTopWinners(limit);
      default:
        return [];
    }
  }
}
