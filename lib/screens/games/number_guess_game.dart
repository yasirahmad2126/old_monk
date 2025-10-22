import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../models/game.dart';
import '../../providers/user_provider.dart';
import '../../providers/game_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/loading_button.dart';

class NumberGuessGame extends StatefulWidget {
  const NumberGuessGame({super.key});

  @override
  State<NumberGuessGame> createState() => _NumberGuessGameState();
}

class _NumberGuessGameState extends State<NumberGuessGame> {
  final TextEditingController _betController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ConfettiController _confettiController = ConfettiController(
    duration: const Duration(seconds: 3),
  );

  bool _isPlaying = false;
  int _selectedNumber = 1;
  bool _showResult = false;
  Map<String, dynamic>? _gameResult;

  @override
  void dispose() {
    _betController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _playGame() async {
    if (!_formKey.currentState!.validate()) return;

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final gameProvider = Provider.of<GameProvider>(context, listen: false);

    if (userProvider.currentUser == null) return;

    final betAmount = double.parse(_betController.text);
    if (betAmount > userProvider.currentUser!.balance) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Insufficient balance'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() {
      _isPlaying = true;
      _showResult = false;
      _gameResult = null;
    });

    // Simulate game delay
    await Future.delayed(const Duration(seconds: 2));

    try {
      final result = await gameProvider.playNumberGuess(
        userProvider,
        betAmount,
        _selectedNumber,
      );
      setState(() {
        _gameResult = result;
      });

      if (result['isWin']) {
        _confettiController.play();
      }

      setState(() {
        _showResult = true;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error),
      );
    } finally {
      setState(() {
        _isPlaying = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final gameConfig = GameConfigs.numberGuess;

    return Scaffold(
      appBar: const CustomAppBar(title: 'Number Guess'),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppDimensions.md),
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Game info
                    Card(
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.all(AppDimensions.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              gameConfig.name,
                              style: AppTextStyles.headline4,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: AppDimensions.sm),
                            Text(
                              gameConfig.description,
                              style: const TextStyle(
                                color: AppColors.textGrey,
                                fontSize: 13,
                                height: 1.2,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: AppDimensions.md),
                            const Text(
                              'How to Play:',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: AppDimensions.xs),
                            SizedBox(
                              width: double.infinity,
                              child: const Text(
                                '1. Choose a number between 1 and 10\n'
                                '2. Enter your bet amount\n'
                                '3. If your number matches, win 5x your bet',
                                style: TextStyle(
                                  height: 1.2, // Tighter line height
                                  fontSize: 12, // Slightly smaller text
                                ),
                                softWrap: true,
                                overflow: TextOverflow.visible,
                              ),
                            ),
                            const SizedBox(height: AppDimensions.md),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              mainAxisSize: MainAxisSize.max,
                              children: [
                                Flexible(
                                  child: _buildInfoItem(
                                    'Min Bet',
                                    '₹${gameConfig.minBet.toInt()}',
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: _buildInfoItem(
                                    'Max Bet',
                                    '₹${gameConfig.maxBet.toInt()}',
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: _buildInfoItem(
                                    'Payout',
                                    '${gameConfig.payoutMultiplier}x',
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: AppDimensions.lg),

                    // Number selection
                    const Text(
                      'Choose your number:',
                      style: AppTextStyles.headline6,
                    ),
                    const SizedBox(height: AppDimensions.md),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        // Calculate the width available and determine number width
                        final availableWidth = constraints.maxWidth;
                        final itemWidth =
                            (availableWidth / 5) -
                            10; // 5 items per row with spacing

                        return Container(
                          height: 80,
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            vertical: AppDimensions.sm,
                          ),
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: 10,
                            itemBuilder: (context, index) {
                              final number = index + 1;
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                ),
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _selectedNumber = number;
                                    });
                                  },
                                  child: SizedBox(
                                    width: itemWidth,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color:
                                            _selectedNumber == number
                                                ? AppColors.primary
                                                : Colors.grey[200],
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color:
                                              _selectedNumber == number
                                                  ? AppColors.primary
                                                  : Colors.grey[400]!,
                                          width: 2,
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          number.toString(),
                                          style: TextStyle(
                                            fontSize: 20, // Smaller font
                                            fontWeight: FontWeight.bold,
                                            color:
                                                _selectedNumber == number
                                                    ? Colors.white
                                                    : Colors.black,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: AppDimensions.lg),

                    // Bet amount input
                    TextFormField(
                      controller: _betController,
                      decoration: const InputDecoration(
                        labelText: 'Bet Amount',
                        prefixIcon: Icon(Icons.currency_rupee),
                        hintText: 'Enter your bet amount',
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a bet amount';
                        }

                        final amount = double.tryParse(value);
                        if (amount == null || amount <= 0) {
                          return 'Please enter a valid amount';
                        }

                        if (amount < gameConfig.minBet) {
                          return 'Minimum bet is ₹${gameConfig.minBet.toInt()}';
                        }

                        if (amount > gameConfig.maxBet) {
                          return 'Maximum bet is ₹${gameConfig.maxBet.toInt()}';
                        }

                        return null;
                      },
                    ),

                    const SizedBox(height: AppDimensions.lg),

                    // Play button
                    LoadingButton(
                      text: 'PLAY NOW',
                      isLoading: _isPlaying,
                      onPressed: _playGame,
                      width: double.infinity,
                      icon: Icons.casino,
                    ),

                    const SizedBox(height: AppDimensions.lg),

                    // Game result
                    if (_showResult && _gameResult != null) _buildResult(),
                  ],
                ),
              ),
            ),
          ),

          // Confetti overlay
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirection: pi / 2,
              maxBlastForce: 5,
              minBlastForce: 1,
              emissionFrequency: 0.05,
              numberOfParticles: 20,
              gravity: 0.1,
              colors: const [
                Colors.green,
                Colors.blue,
                Colors.pink,
                Colors.orange,
                Colors.purple,
                Colors.yellow,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textGrey,
            fontSize: 11, // Smaller font size
          ),
          textAlign: TextAlign.center, // Center align text
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14, // Slightly smaller font size
          ),
          textAlign: TextAlign.center, // Center align text
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildResult() {
    final isWin = _gameResult!['isWin'] as bool;
    final betAmount = _gameResult!['betAmount'] as double;
    final winAmount = _gameResult!['winAmount'] as double;
    final gameDetails = _gameResult!['gameDetails'] as String;

    return Container(
      width: double.infinity, // Use full width
      padding: const EdgeInsets.all(AppDimensions.md),
      decoration: BoxDecoration(
        color:
            isWin
                ? AppColors.win.withAlpha((255 * 0.1).round())
                : AppColors.lose.withAlpha((255 * 0.1).round()),
        borderRadius: BorderRadius.circular(AppDimensions.cornerRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center, // Center align content
        mainAxisSize: MainAxisSize.min, // Use minimum height
        children: [
          Text(
            isWin ? 'Congratulations! You Won!' : 'Better Luck Next Time!',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: isWin ? AppColors.win : AppColors.lose,
            ),
            textAlign: TextAlign.center, // Center align text
          ),
          const SizedBox(height: AppDimensions.sm),
          Text(
            isWin
                ? 'You bet ₹${betAmount.toStringAsFixed(2)} and won ₹${winAmount.toStringAsFixed(2)}'
                : 'You lost ₹${betAmount.toStringAsFixed(2)}',
            style: const TextStyle(fontSize: 16),
            textAlign: TextAlign.center, // Center align text
          ),
          const SizedBox(height: AppDimensions.sm),
          Text(
            gameDetails,
            style: const TextStyle(fontSize: 14, color: AppColors.textGrey),
            textAlign: TextAlign.center, // Center align text
          ),
        ],
      ).animate().fade(duration: 500.ms).slideY(begin: 0.5, end: 0),
    );
  }
}
