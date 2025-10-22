import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../providers/game_provider.dart';
import '../utils/constants.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/game_history_item.dart';
import '../widgets/transaction_item.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Load user's game history
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final gameProvider = Provider.of<GameProvider>(context, listen: false);

      if (userProvider.currentUser != null) {
        gameProvider.loadGameHistory(userProvider.currentUser!.id!);
        userProvider.loadTransactions();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'History',
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.primary,
            child: TabBar(
              controller: _tabController,
              indicatorColor: Colors.white,
              tabs: const [
                Tab(text: 'GAME HISTORY'),
                Tab(text: 'TRANSACTIONS'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [_buildGameHistoryTab(), _buildTransactionsTab()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameHistoryTab() {
    return Consumer2<UserProvider, GameProvider>(
      builder: (context, userProvider, gameProvider, _) {
        if (gameProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final gameHistory = gameProvider.gameHistory;

        if (gameHistory.isEmpty) {
          return _buildEmptyState(
            icon: Icons.casino_outlined,
            message: 'No game history yet',
            subMessage: 'Play some games to see your history here',
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            if (userProvider.currentUser != null) {
              await gameProvider.loadGameHistory(userProvider.currentUser!.id!);
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.md),
            child: ListView.builder(
              itemCount: gameHistory.length,
              itemBuilder: (context, index) {
                return GameHistoryItem(gameHistory: gameHistory[index]);
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildTransactionsTab() {
    return Consumer<UserProvider>(
      builder: (context, userProvider, _) {
        if (userProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final transactions = userProvider.transactions;

        if (transactions.isEmpty) {
          return _buildEmptyState(
            icon: Icons.account_balance_wallet_outlined,
            message: 'No transactions yet',
            subMessage: 'Add money or play games to see your transactions',
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            await userProvider.loadTransactions();
          },
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.md),
            child: ListView.builder(
              itemCount: transactions.length,
              itemBuilder: (context, index) {
                return TransactionItem(transaction: transactions[index]);
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String message,
    required String subMessage,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.lg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 80, color: Colors.grey[400]),
            const SizedBox(height: AppDimensions.md),
            Text(
              message,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textGrey,
              ),
            ),
            const SizedBox(height: AppDimensions.sm),
            Text(
              subMessage,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }
}
