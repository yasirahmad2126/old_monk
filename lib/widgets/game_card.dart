import 'package:flutter/material.dart';
import '../models/game.dart';

class GameCard extends StatelessWidget {
  final GameConfig game;
  final VoidCallback onTap;

  const GameCard({super.key, required this.game, required this.onTap});

  // Get appropriate color for each game type
  Color get gameColor {
    switch (game.type) {
      case GameType.luckySpin:
        return const Color(0xFFFF9F43);
      case GameType.numberGuess:
        return const Color(0xFF00D2D3);
      case GameType.coinFlip:
        return const Color(0xFFFF6B6B);
      case GameType.diceRoll:
        return const Color(0xFF54A0FF);
    }
  }

  // Get appropriate icon for each game type
  IconData get gameIcon {
    switch (game.type) {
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

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Get available width to better calculate sizes
              final maxWidth = constraints.maxWidth;
              // Calculate icon size based on available width
              final iconSize = maxWidth * 0.18; // 18% of

              return Column(
                mainAxisSize: MainAxisSize.min, // Important: minimize height
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Game icon - smaller and fixed size
                  Container(
                    width: iconSize,
                    height: iconSize,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: gameColor.withAlpha((255 * 0.2).round()),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: Icon(gameIcon, color: gameColor),
                    ),
                  ), // Tighter line height
                  const SizedBox(height: 8),

                  // Game name - with overflow handling
                  Text(
                    game.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 4),

                  // Game description - fixed height with overflow handling
                  SizedBox(
                    height: 32, // Fixed height for 2 lines
                    child: Text(
                      game.description,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                        height: 1.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Game details - simplified
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        flex: 1,
                        child: _buildInfoChip('Min: ₹${game.minBet.toInt()}'),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        flex: 1,
                        child: _buildInfoChip('${game.payoutMultiplier}x'),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(6),
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
