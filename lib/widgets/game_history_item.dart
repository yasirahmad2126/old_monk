import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/game.dart';
import '../utils/constants.dart';

class GameHistoryItem extends StatelessWidget {
  final GameHistory gameHistory;

  const GameHistoryItem({super.key, required this.gameHistory});

  // Get game name
  String get gameName {
    return GameConfigs.getGameByType(gameHistory.gameType).name;
  }

  // Get appropriate icon for each game type
  IconData get gameIcon {
    switch (gameHistory.gameType) {
      case GameType.luckySpin:
        return Icons.track_changes;
      case GameType.numberGuess:
        return Icons.filter_9_plus;
      case GameType.coinFlip:
        return Icons.monetization_on;
      case GameType.diceRoll:
        return Icons.casino;
    }
  }

  // Get appropriate background color for result
  Color get resultColor {
    return gameHistory.isWin
        ? AppColors.win.withAlpha((255 * 0.1).round())
        : AppColors.lose.withAlpha((255 * 0.1).round());
  }

  // Get appropriate text color for result
  Color get resultTextColor {
    return gameHistory.isWin ? AppColors.win : AppColors.lose;
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat(
      'MMM dd, yyyy • h:mm a',
    ).format(gameHistory.playedAt);

    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimensions.cornerRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha((255 * 0.05).round()),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.md,
          vertical: AppDimensions.xs,
        ),
        leading: CircleAvatar(
          backgroundColor: resultColor,
          child: Icon(gameIcon, color: resultTextColor),
        ),
        title: Text(
          gameName,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              formattedDate,
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: resultColor,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                gameHistory.isWin ? 'WON' : 'LOST',
                style: TextStyle(
                  color: resultTextColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              gameHistory.isWin
                  ? '+₹${gameHistory.winAmount.toStringAsFixed(2)}'
                  : '-₹${gameHistory.betAmount.toStringAsFixed(2)}',
              style: TextStyle(
                color: gameHistory.isWin ? AppColors.win : AppColors.lose,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            Text(
              'Bet: ₹${gameHistory.betAmount.toStringAsFixed(2)}',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(AppDimensions.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(),
                const SizedBox(height: AppDimensions.sm),
                Text(
                  'Game Details',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                const SizedBox(height: AppDimensions.xs),
                Text(
                  gameHistory.gameDetails,
                  style: TextStyle(color: Colors.grey[700]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
