enum GameType { luckySpin, numberGuess, coinFlip, diceRoll }

class GameHistory {
  final int? id;
  final int userId;
  final GameType gameType;
  final double betAmount;
  final double winAmount;
  final bool isWin;
  final String gameDetails;
  final DateTime playedAt;

  GameHistory({
    this.id,
    required this.userId,
    required this.gameType,
    required this.betAmount,
    required this.winAmount,
    required this.isWin,
    required this.gameDetails,
    required this.playedAt,
  });

  // Convert GameHistory to Map for database operations
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'game_type': gameType.index,
      'bet_amount': betAmount,
      'win_amount': winAmount,
      'is_win': isWin ? 1 : 0,
      'game_details': gameDetails,
      'played_at': playedAt.toIso8601String(),
    };
  }

  // Create GameHistory from Map
  factory GameHistory.fromMap(Map<String, dynamic> map) {
    return GameHistory(
      id: map['id'],
      userId: map['user_id'],
      gameType: GameType.values[map['game_type']],
      betAmount: map['bet_amount'],
      winAmount: map['win_amount'],
      isWin: map['is_win'] == 1,
      gameDetails: map['game_details'],
      playedAt: DateTime.parse(map['played_at']),
    );
  }
}

class GameConfig {
  final GameType type;
  final String name;
  final String description;
  final String iconPath;
  final double houseFeePercentage;
  final double minBet;
  final double maxBet;
  final double payoutMultiplier;

  const GameConfig({
    required this.type,
    required this.name,
    required this.description,
    required this.iconPath,
    required this.houseFeePercentage,
    required this.minBet,
    required this.maxBet,
    required this.payoutMultiplier,
  });
}

// Game configurations
class GameConfigs {
  static const luckySpin = GameConfig(
    type: GameType.luckySpin,
    name: 'Lucky Spin',
    description: 'Spin the wheel of fortune and win big!',
    iconPath: 'assets/images/lucky_spin.svg',
    houseFeePercentage: 5.0,
    minBet: 10.0,
    maxBet: 500.0,
    payoutMultiplier: 3.0,
  );

  static const numberGuess = GameConfig(
    type: GameType.numberGuess,
    name: 'Number Guess',
    description: 'Guess the number between 1 and 10',
    iconPath: 'assets/images/number_guess.svg',
    houseFeePercentage: 3.0,
    minBet: 5.0,
    maxBet: 200.0,
    payoutMultiplier: 5.0,
  );

  static const coinFlip = GameConfig(
    type: GameType.coinFlip,
    name: 'Coin Flip',
    description: 'Heads or Tails? Make your guess!',
    iconPath: 'assets/images/coin_flip.svg',
    houseFeePercentage: 2.0,
    minBet: 5.0,
    maxBet: 100.0,
    payoutMultiplier: 1.95,
  );

  static const diceRoll = GameConfig(
    type: GameType.diceRoll,
    name: 'Dice Roll',
    description: 'Bet on the outcome of a dice roll',
    iconPath: 'assets/images/dice_roll.svg',
    houseFeePercentage: 4.0,
    minBet: 10.0,
    maxBet: 300.0,
    payoutMultiplier: 2.5,
  );

  static List<GameConfig> getAllGames() {
    return [luckySpin, numberGuess, coinFlip, diceRoll];
  }

  static GameConfig getGameByType(GameType type) {
    switch (type) {
      case GameType.luckySpin:
        return luckySpin;
      case GameType.numberGuess:
        return numberGuess;
      case GameType.coinFlip:
        return coinFlip;
      case GameType.diceRoll:
        return diceRoll;
    }
  }
}
