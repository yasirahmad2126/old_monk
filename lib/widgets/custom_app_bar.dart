import 'package:flutter/material.dart';
import 'package:old_monk/providers/user_provider.dart';
import 'package:provider/provider.dart';
import 'package:old_monk/utils/constants.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBalance;
  final List<Widget>? actions;
  final bool automaticallyImplyLeading;
  const CustomAppBar({
    super.key,
    required this.title,
    this.showBalance = true,
    this.actions,
    this.automaticallyImplyLeading = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      automaticallyImplyLeading: automaticallyImplyLeading,
      actions: [
        if (showBalance) _buildBalanceIndicator(context),
        if (actions != null) ...actions!,
      ],
      elevation: 0,
    );
  }

  Widget _buildBalanceIndicator(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, _) {
        final user = userProvider.currentUser;

        if (user == null) {
          return const SizedBox.shrink();
        }
        return Container(
          margin: const EdgeInsets.only(right: AppDimensions.md),
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.md,
            vertical: AppDimensions.xs,
          ),
          decoration: BoxDecoration(
            color: Colors.white24,
            borderRadius: BorderRadius.circular(AppDimensions.cornerRadius),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.account_balance_wallet_outlined,
                size: 16,
                color: Colors.white,
              ),
              const SizedBox(width: 4),
              Text(
                '₹${user.balance.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
