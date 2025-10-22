import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/game_provider.dart';
import '../utils/constants.dart';
import '../widgets/custom_app_bar.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = false;
  List<Map<String, dynamic>> _topEarners = [];
  List<Map<String, dynamic>> _topWinners = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadLeaderboardData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadLeaderboardData() async {
    setState(() {
      _isLoading = true;
    });

    final gameProvider = Provider.of<GameProvider>(context, listen: false);

    try {
      _topEarners = await gameProvider.getLeaderboard('earnings', 10);
      _topWinners = await gameProvider.getLeaderboard('wins', 10);
    } catch (e) {
      debugPrint('Error loading leaderboard: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'Leaderboard',
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.primary,
            child: TabBar(
              controller: _tabController,
              indicatorColor: Colors.white,
              tabs: const [Tab(text: 'TOP EARNERS'), Tab(text: 'MOST WINS')],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildLeaderboardTab(
                  _topEarners,
                  'total_earnings',
                  'No top earners yet',
                ),
                _buildLeaderboardTab(
                  _topWinners,
                  'total_wins',
                  'No top winners yet',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeaderboardTab(
    List<Map<String, dynamic>> data,
    String valueKey,
    String emptyMessage,
  ) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (data.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.emoji_events_outlined,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: AppDimensions.md),
            Text(
              emptyMessage,
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadLeaderboardData,
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.md),
        child: Column(
          children: [
            // Top 3 winners in a row
            if (data.length >= 3)
              Padding(
                padding: const EdgeInsets.only(bottom: AppDimensions.lg),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // 2nd place
                    _buildTopWinnerItem(data[1], 2, valueKey),

                    // 1st place (taller)
                    _buildTopWinnerItem(data[0], 1, valueKey, isFirst: true),

                    // 3rd place
                    _buildTopWinnerItem(data[2], 3, valueKey),
                  ],
                ),
              ),

            // Rest of the leaderboard
            Expanded(
              child: ListView.builder(
                itemCount: data.length > 3 ? data.length - 3 : 0,
                itemBuilder: (context, index) {
                  final rank = index + 4;
                  final player = data[index + 3];

                  return Card(
                    margin: const EdgeInsets.only(bottom: AppDimensions.sm),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.primary.withAlpha(
                          (255 * 0.1).round(),
                        ),
                        child: Text(
                          rank.toString(),
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(
                        player['name'],
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      trailing: Text(
                        valueKey == 'total_earnings'
                            ? '₹${player[valueKey].toStringAsFixed(2)}'
                            : player[valueKey].toString(),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopWinnerItem(
    Map<String, dynamic> player,
    int rank,
    String valueKey, {
    bool isFirst = false,
  }) {
    final Color podiumColor;
    final IconData medalIcon;

    switch (rank) {
      case 1:
        podiumColor = Colors.amber;
        medalIcon = Icons.emoji_events;
        break;
      case 2:
        podiumColor = Colors.grey.shade300;
        medalIcon = Icons.emoji_events;
        break;
      case 3:
        podiumColor = Colors.brown.shade300;
        medalIcon = Icons.emoji_events;
        break;
      default:
        podiumColor = Colors.grey;
        medalIcon = Icons.emoji_events_outlined;
    }

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(AppDimensions.xs),
          decoration: BoxDecoration(color: podiumColor, shape: BoxShape.circle),
          child: Icon(medalIcon, color: Colors.white, size: isFirst ? 28 : 22),
        ),
        const SizedBox(height: AppDimensions.xs),
        CircleAvatar(
          radius: isFirst ? 32 : 24,
          backgroundColor: AppColors.primary,
          child: Text(
            player['name'].toString().substring(0, 1).toUpperCase(),
            style: TextStyle(
              fontSize: isFirst ? 24 : 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: AppDimensions.xs),
        Text(
          player['name'],
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: isFirst ? 14 : 12,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.sm,
            vertical: 2,
          ),
          decoration: BoxDecoration(
            color: podiumColor.withAlpha((255 * 0.2).round()),
            borderRadius: BorderRadius.circular(AppDimensions.cornerRadius / 2),
          ),
          child: Text(
            valueKey == 'total_earnings'
                ? '₹${player[valueKey].toStringAsFixed(2)}'
                : player[valueKey].toString(),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: isFirst ? 14 : 12,
              color: podiumColor,
            ),
          ),
        ),
        const SizedBox(height: AppDimensions.xs),
        Container(
          width: isFirst ? 80 : 60,
          height: isFirst ? 32 : 24,
          decoration: BoxDecoration(
            color: podiumColor,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(AppDimensions.sm),
              topRight: Radius.circular(AppDimensions.sm),
            ),
          ),
          child: Center(
            child: Text(
              '#$rank',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: isFirst ? 16 : 12,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
