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

class DiceRollGame extends StatefulWidget {
  const DiceRollGame({super.key});

  @override
  State<DiceRollGame> createState() => _DiceRollGameState();
}

class _DiceRollGameState extends State<DiceRollGame>
    with SingleTickerProviderStateMixin {
  final TextEditingController _betController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ConfettiController _confettiController = ConfettiController(
    duration: const Duration(seconds: 3),
  );

  late AnimationController _animationController;
  late Animation<double> _animation;

  bool _isRolling = false;
  int _selectedNumber = 1;
  bool _showResult = false;
  Map<String, dynamic>? _gameResult;
  int? _diceResult;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    );
  }

  @override
  void dispose() {
    _betController.dispose();
    _confettiController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _rollDice() async {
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
      _isRolling = true;
      _showResult = false;
      _gameResult = null;
      _diceResult = null;
    });

    // Start the dice roll animation
    _animationController.reset();
    _animationController.forward();

    // Simulate game delay
    await Future.delayed(const Duration(milliseconds: 1200));

    try {
      final result = await gameProvider.playDiceRoll(
        userProvider,
        betAmount,
        _selectedNumber,
      );

      // Extract dice result from game details
      final gameDetails = result['gameDetails'] as String;
      final resultPattern = RegExp(r'Dice rolled: (\d+)');
      final match = resultPattern.firstMatch(gameDetails);
      if (match != null && match.groupCount >= 1) {
        _diceResult = int.parse(match.group(1)!);
      }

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
        _isRolling = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final gameConfig = GameConfigs.diceRoll;

    return Scaffold(
      appBar: const CustomAppBar(title: 'Dice Roll'),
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
                            ),
                            const SizedBox(height: AppDimensions.sm),
                            Text(
                              gameConfig.description,
                              style: const TextStyle(color: AppColors.textGrey),
                            ),
                            const SizedBox(height: AppDimensions.md),
                            const Text(
                              'How to Play:',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: AppDimensions.xs),
                            const Text(
                              '1. Choose a number between 1 and 6\n'
                              '2. Enter your bet amount\n'
                              '3. If the dice shows your chosen number, you win 5x your bet',
                            ),
                            const SizedBox(height: AppDimensions.md),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildInfoItem(
                                  'Min Bet',
                                  '₹${gameConfig.minBet.toInt()}',
                                ),
                                _buildInfoItem(
                                  'Max Bet',
                                  '₹${gameConfig.maxBet.toInt()}',
                                ),
                                _buildInfoItem(
                                  'Payout',
                                  '${gameConfig.payoutMultiplier}x',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: AppDimensions.lg),

                    // Dice animation
                    Center(
                      child: AnimatedBuilder(
                        animation: _animation,
                        builder: (context, child) {
                          return Transform.rotate(
                            angle: _animation.value * 4 * pi,
                            child: Transform.scale(
                              scale: 0.8 + _animation.value * 0.4,
                              child: Container(
                                width: 120,
                                height: 120,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withAlpha(
                                        (255 * 0.2).round(),
                                      ),
                                      blurRadius: 10,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: _buildDiceDisplay(_diceResult),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: AppDimensions.lg),

                    // Number selection
                    const Text(
                      'Choose your number:',
                      style: AppTextStyles.headline6,
                    ),
                    const SizedBox(height: AppDimensions.md),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 3,
                      childAspectRatio: 1.2,
                      mainAxisSpacing: AppDimensions.sm,
                      crossAxisSpacing: AppDimensions.sm,
                      children: List.generate(6, (index) {
                        final number = index + 1;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedNumber = number;
                            });
                          },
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
                              child: _buildDiceDots(
                                number,
                                isSmall: true,
                                isSelected: _selectedNumber == number,
                              ),
                            ),
                          ),
                        );
                      }),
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

                    // Roll button
                    LoadingButton(
                      text: 'ROLL THE DICE',
                      isLoading: _isRolling,
                      onPressed: _rollDice,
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
      children: [
        Text(
          label,
          style: const TextStyle(color: AppColors.textGrey, fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ],
    );
  }

  Widget _buildDiceDisplay(int? diceValue) {
    if (diceValue == null) {
      return const Icon(Icons.casino, size: 60, color: AppColors.primary);
    }

    return _buildDiceDots(diceValue);
  }

  Widget _buildDiceDots(
    int value, {
    bool isSmall = false,
    bool isSelected = false,
  }) {
    final dotSize = isSmall ? 8.0 : 16.0;
    final dotColor = isSelected ? Colors.white : AppColors.primary;

    switch (value) {
      case 1:
        return Center(
          child: Container(
            width: dotSize,
            height: dotSize,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
        );
      case 2:
        return Padding(
          padding: EdgeInsets.all(isSmall ? 8.0 : 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: Container(
                  width: dotSize,
                  height: dotSize,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomLeft,
                child: Container(
                  width: dotSize,
                  height: dotSize,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        );
      case 3:
        return Padding(
          padding: EdgeInsets.all(isSmall ? 8.0 : 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: Container(
                  width: dotSize,
                  height: dotSize,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Center(
                child: Container(
                  width: dotSize,
                  height: dotSize,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomLeft,
                child: Container(
                  width: dotSize,
                  height: dotSize,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        );
      case 4:
        return Padding(
          padding: EdgeInsets.all(isSmall ? 8.0 : 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: dotSize,
                    height: dotSize,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Container(
                    width: dotSize,
                    height: dotSize,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: dotSize,
                    height: dotSize,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Container(
                    width: dotSize,
                    height: dotSize,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      case 5:
        return Padding(
          padding: EdgeInsets.all(isSmall ? 8.0 : 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: dotSize,
                    height: dotSize,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Container(
                    width: dotSize,
                    height: dotSize,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
              Center(
                child: Container(
                  width: dotSize,
                  height: dotSize,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: dotSize,
                    height: dotSize,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Container(
                    width: dotSize,
                    height: dotSize,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      case 6:
        return Padding(
          padding: EdgeInsets.all(isSmall ? 8.0 : 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: dotSize,
                    height: dotSize,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Container(
                    width: dotSize,
                    height: dotSize,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: dotSize,
                    height: dotSize,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Container(
                    width: dotSize,
                    height: dotSize,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: dotSize,
                    height: dotSize,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  Container(
                    width: dotSize,
                    height: dotSize,
                    decoration: BoxDecoration(
                      color: dotColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      default:
        return Container();
    }
  }

  Widget _buildResult() {
    final isWin = _gameResult!['isWin'] as bool;
    final betAmount = _gameResult!['betAmount'] as double;
    final winAmount = _gameResult!['winAmount'] as double;
    final gameDetails = _gameResult!['gameDetails'] as String;

    return Container(
      padding: const EdgeInsets.all(AppDimensions.md),
      decoration: BoxDecoration(
        color:
            isWin
                ? AppColors.win.withAlpha((255 * 0.1).round())
                : AppColors.lose.withAlpha((255 * 0.1).round()),
        borderRadius: BorderRadius.circular(AppDimensions.cornerRadius),
      ),
      child: Column(
        children: [
          Text(
            isWin ? 'Congratulations! You Won!' : 'Better Luck Next Time!',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: isWin ? AppColors.win : AppColors.lose,
            ),
          ),
          const SizedBox(height: AppDimensions.sm),
          Text(
            isWin
                ? 'You bet ₹${betAmount.toStringAsFixed(2)} and won ₹${winAmount.toStringAsFixed(2)}'
                : 'You lost ₹${betAmount.toStringAsFixed(2)}',
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: AppDimensions.sm),
          Text(
            gameDetails,
            style: const TextStyle(fontSize: 14, color: AppColors.textGrey),
          ),
        ],
      ).animate().fade(duration: 500.ms).slideY(begin: 0.5, end: 0),
    );
  }
}
