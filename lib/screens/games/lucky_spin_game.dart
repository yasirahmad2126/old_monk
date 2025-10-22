import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_fortune_wheel/flutter_fortune_wheel.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../models/game.dart';
import '../../providers/user_provider.dart';
import '../../providers/game_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/loading_button.dart';

class LuckySpinGame extends StatefulWidget {
  const LuckySpinGame({super.key});

  @override
  State<LuckySpinGame> createState() => _LuckySpinGameState();
}

class _LuckySpinGameState extends State<LuckySpinGame> {
  final TextEditingController _betController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ConfettiController _confettiController = ConfettiController(
    duration: const Duration(seconds: 3),
  );

  bool _isSpinning = false;
  int _selected = 0;
  bool _showResult = false;
  Map<String, dynamic>? _gameResult;

  // Wheel items (1x, 0x, 2x, 0x, 3x, 0x, 1.5x, 0x)
  final List<double> _multipliers = [1.0, 0.0, 2.0, 0.0, 3.0, 0.0, 1.5, 0.0];
  final List<Color> _colors = [
    AppColors.primary,
    AppColors.error,
    AppColors.success,
    AppColors.error,
    AppColors.secondary,
    AppColors.error,
    AppColors.info,
    AppColors.error,
  ];

  @override
  void dispose() {
    _betController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _spinWheel() async {
    if (!_formKey.currentState!.validate()) return;

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final gameProvider = Provider.of<GameProvider>(context, listen: false);

    if (userProvider.currentUser == null) return;

    final betAmount = double.parse(_betController.text);
    if (betAmount > userProvider.currentUser!.balance) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Insufficient balance'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() {
      _isSpinning = true;
      _showResult = false;
      _gameResult = null;
      _selected = Fortune.randomInt(0, _multipliers.length);
    });

    // Simulate wheel spinning time
    await Future.delayed(const Duration(seconds: 3));

    try {
      final result = await gameProvider.playLuckySpin(userProvider, betAmount);

      if (!mounted) return;
      setState(() {
        _gameResult = result;
      });

      if (result['isWin']) {
        _confettiController.play();
      }
      if (!mounted) return;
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
        _isSpinning = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final gameConfig = GameConfigs.luckySpin;

    return Scaffold(
      appBar: const CustomAppBar(title: 'Lucky Spin'),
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
                              '1. Enter your bet amount\n'
                              '2. Spin the wheel\n'
                              '3. If the wheel lands on a multiplier, you win that multiple of your bet',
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
                                _buildInfoItem('Max Payout', '3.0x'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: AppDimensions.lg),

                    // Fortune wheel
                    SizedBox(
                      height: 300,
                      child: FortuneWheel(
                        selected: Stream.value(_selected),
                        animateFirst: false,
                        physics: CircularPanPhysics(
                          duration: const Duration(seconds: 1),
                          curve: Curves.decelerate,
                        ),
                        onAnimationEnd: () {
                          // Animation has ended
                        },
                        items: List.generate(_multipliers.length, (index) {
                          return FortuneItem(
                            style: FortuneItemStyle(
                              color: _colors[index],
                              borderWidth: 0,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.only(left: 40),
                              child: Text(
                                '${_multipliers[index]}x',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 20,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),

                    const SizedBox(height: AppDimensions.xl),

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

                    // Spin button
                    LoadingButton(
                      text: 'SPIN THE WHEEL',
                      isLoading: _isSpinning,
                      onPressed: _spinWheel,
                      width: double.infinity,
                      icon: Icons.track_changes,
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
            _gameResult!['gameDetails'] as String,
            style: const TextStyle(fontSize: 14, color: AppColors.textGrey),
          ),
        ],
      ).animate().fade(duration: 500.ms).slideY(begin: 0.5, end: 0),
    );
  }
}
