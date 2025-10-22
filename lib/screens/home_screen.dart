import 'package:flutter/material.dart';
import 'package:old_monk/models/game.dart';
import 'package:old_monk/providers/game_provider.dart';
import 'package:old_monk/providers/user_provider.dart';
import 'package:old_monk/screens/games/coin_flip_game.dart';
import 'package:old_monk/screens/games/dice_roll_game.dart';
import 'package:old_monk/screens/games/lucky_spin_game.dart';
import 'package:old_monk/screens/games/number_guess_game.dart';
import 'package:old_monk/screens/history_screen.dart';
import 'package:old_monk/screens/leaderborad_screen.dart';
import 'package:old_monk/screens/profile_screen.dart';
import 'package:old_monk/screens/wallet_screen.dart';
import 'package:old_monk/utils/constants.dart';
import 'package:old_monk/widgets/balance_card.dart';
import 'package:old_monk/widgets/custom_app_bar.dart';
import 'package:old_monk/widgets/game_card.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Load user's game history
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final gameProvider = Provider.of<GameProvider>(context, listen: false);

      if (userProvider.currentUser != null) {
        gameProvider.loadGameHistory(userProvider.currentUser!.id!);
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _navigateToPage(int index) {
    setState(() {
      _currentIndex = index;
    });
    _pageController.jumpToPage(index);
  }

  void _navigateToGame(GameType gameType) {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    gameProvider.setCurrentGame(gameType);

    switch (gameType) {
      case GameType.luckySpin:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const LuckySpinGame()),
        );
        break;
      case GameType.numberGuess:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const NumberGuessGame()),
        );
        break;
      case GameType.coinFlip:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CoinFlipGame()),
        );
        break;
      case GameType.diceRoll:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const DiceRollGame()),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _buildDashboardPage(),
          const HistoryScreen(),
          const LeaderboardScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _navigateToPage,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textGrey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_outlined),
            activeIcon: Icon(Icons.history),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.leaderboard_outlined),
            activeIcon: Icon(Icons.leaderboard),
            label: 'Leaderboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardPage() {
    return Consumer<UserProvider>(
      builder: (context, userProvider, _) {
        if (userProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        return Scaffold(
          appBar: const CustomAppBar(
            title: 'Old Monk',
            automaticallyImplyLeading: false,
          ),
          body: Padding(
            padding: const EdgeInsets.all(AppDimensions.md),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Balance Card
                  BalanceCard(
                    onAddMoney: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => const WalletScreen(initialTab: 0),
                        ),
                      );
                    },
                    onWithdraw: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => const WalletScreen(initialTab: 1),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: AppDimensions.lg),

                  // Games Section
                  const Text('Games', style: AppTextStyles.headline4),
                  const SizedBox(height: AppDimensions.sm),
                  const Text(
                    'Choose a game to play and win big!',
                    style: TextStyle(color: AppColors.textGrey, fontSize: 14),
                  ),
                  const SizedBox(height: AppDimensions.md),

                  // Game Cards Grid
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    childAspectRatio: 0.75,
                    crossAxisSpacing: AppDimensions.md,
                    mainAxisSpacing: AppDimensions.md,
                    children:
                        GameConfigs.getAllGames().map((game) {
                          return GameCard(
                            game: game,
                            onTap: () => _navigateToGame(game.type),
                          );
                        }).toList(),
                  ),
                  const SizedBox(height: AppDimensions.xl),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
