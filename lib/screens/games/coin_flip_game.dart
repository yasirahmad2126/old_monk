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

class CoinFlipGame extends StatefulWidget {
  const CoinFlipGame({super.key});

  @override
  State<CoinFlipGame> createState() => _CoinFlipGameState();
}

class _CoinFlipGameState extends State<CoinFlipGame>
    with SingleTickerProviderStateMixin {
  final TextEditingController _betController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ConfettiController _confettiController = ConfettiController(
    duration: const Duration(seconds: 3),
  );

  late AnimationController _animationController;
  late Animation<double> _animation;

  bool _isFlipping = false;
  bool _chosenSide = true; // true = Heads, false = Tails
  bool _showResult = false;
  Map<String, dynamic>? _gameResult;
  bool? _coinResult;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutBack,
    );
  }

  @override
  void dispose() {
    _betController.dispose();
    _confettiController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _flipCoin() async {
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
      _isFlipping = true;
      _showResult = false;
      _gameResult = null;
      _coinResult = null;
    });

    // Start the coin flip animation
    _animationController.reset();
    _animationController.forward();

    // Simulate game delay
    await Future.delayed(const Duration(milliseconds: 1500));

    try {
      final result = await gameProvider.playCoinFlip(
        userProvider,
        betAmount,
        _chosenSide,
      );

      // Extract coin result from game details
      final gameDetails = result['gameDetails'] as String;
      _coinResult = gameDetails.contains('Result: Heads');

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
        _isFlipping = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final gameConfig = GameConfigs.coinFlip;

    return Scaffold(
      appBar: const CustomAppBar(title: 'Coin Flip'),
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
                              '1. Choose Heads or Tails\n'
                              '2. Enter your bet amount\n'
                              '3. If your prediction is correct, you win 1.95x your bet',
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

                    // Coin animation
                    Center(
                      child: AnimatedBuilder(
                        animation: _animation,
                        builder: (context, child) {
                          return Transform(
                            alignment: Alignment.center,
                            transform:
                                Matrix4.identity()
                                  ..setEntry(3, 2, 0.001)
                                  ..rotateX(_animation.value * pi * 3),
                            child: Container(
                              width: 150,
                              height: 150,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color:
                                    _animation.value < 0.5
                                        ? Colors.amber.shade300
                                        : Colors.amber.shade600,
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
                              child: Center(
                                child:
                                    _animation.value < 0.5
                                        ? Icon(
                                          Icons.face,
                                          size: 70,
                                          color: Colors.amber.shade800,
                                        )
                                        : const Icon(
                                          Icons.monetization_on,
                                          size: 70,
                                          color: Colors.amber,
                                        ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: AppDimensions.lg),

                    // Heads or Tails selection
                    const Text(
                      'Choose your prediction:',
                      style: AppTextStyles.headline6,
                    ),
                    const SizedBox(height: AppDimensions.md),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _chosenSide = true;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.all(AppDimensions.md),
                              decoration: BoxDecoration(
                                color:
                                    _chosenSide
                                        ? AppColors.primary.withAlpha(
                                          (255 * 0.2).round(),
                                        )
                                        : Colors.grey[200],
                                borderRadius: BorderRadius.circular(
                                  AppDimensions.cornerRadius,
                                ),
                                border: Border.all(
                                  color:
                                      _chosenSide
                                          ? AppColors.primary
                                          : Colors.grey[400]!,
                                  width: 2,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.face,
                                    size: 48,
                                    color:
                                        _chosenSide
                                            ? AppColors.primary
                                            : Colors.grey[600],
                                  ),
                                  const SizedBox(height: AppDimensions.xs),
                                  Text(
                                    'Heads',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color:
                                          _chosenSide
                                              ? AppColors.primary
                                              : Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppDimensions.md),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _chosenSide = false;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.all(AppDimensions.md),
                              decoration: BoxDecoration(
                                color:
                                    !_chosenSide
                                        ? AppColors.primary.withAlpha(
                                          (255 * 0.2).round(),
                                        )
                                        : Colors.grey[200],
                                borderRadius: BorderRadius.circular(
                                  AppDimensions.cornerRadius,
                                ),
                                border: Border.all(
                                  color:
                                      !_chosenSide
                                          ? AppColors.primary
                                          : Colors.grey[400]!,
                                  width: 2,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.monetization_on,
                                    size: 48,
                                    color:
                                        !_chosenSide
                                            ? AppColors.primary
                                            : Colors.grey[600],
                                  ),
                                  const SizedBox(height: AppDimensions.xs),
                                  Text(
                                    'Tails',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color:
                                          !_chosenSide
                                              ? AppColors.primary
                                              : Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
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

                    // Flip button
                    LoadingButton(
                      text: 'FLIP THE COIN',
                      isLoading: _isFlipping,
                      onPressed: _flipCoin,
                      width: double.infinity,
                      icon: Icons.currency_exchange,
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
          // Display the coin result icon
          Container(
            padding: const EdgeInsets.all(AppDimensions.md),
            decoration: BoxDecoration(
              color:
                  isWin
                      ? AppColors.win.withAlpha((255 * 0.2).round())
                      : AppColors.lose.withAlpha((255 * 0.2).round()),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _coinResult == true ? Icons.face : Icons.monetization_on,
              size: 48,
              color: isWin ? AppColors.win : AppColors.lose,
            ),
          ),
          const SizedBox(height: AppDimensions.md),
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
            'Result: ${_coinResult == true ? 'Heads' : 'Tails'}',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppDimensions.xs),
          Text(
            gameDetails,
            style: const TextStyle(fontSize: 14, color: AppColors.textGrey),
          ),
        ],
      ).animate().fade(duration: 500.ms).slideY(begin: 0.5, end: 0),
    );
  }
}
