import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/user_provider.dart';
import '../services/payment_service.dart';
import '../utils/constants.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/loading_button.dart';
import '../widgets/transaction_item.dart';

class WalletScreen extends StatefulWidget {
  final int initialTab;

  const WalletScreen({super.key, this.initialTab = 0});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _amountController = TextEditingController();
  bool _isLoading = false;
  final PaymentService _paymentService = PaymentService();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Predefined amount options
  final List<double> _amountOptions = [100, 500, 1000, 2000];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: widget.initialTab,
    );

    // Initialize payment service
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    _paymentService.initialize(userProvider);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _addMoney() async {
    if (!_formKey.currentState!.validate()) return;

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    if (userProvider.currentUser == null) return;

    final amount = double.parse(_amountController.text);
    if (amount <= 0) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final result = await _paymentService.initiatePayment(
        amount: amount,
        name: userProvider.currentUser!.name,
        email: userProvider.currentUser!.email,
      );

      if (result['success'] == true) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Money added successfully!'),
            backgroundColor: AppColors.success,
          ),
        );

        // Clear the input
        _amountController.clear();
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Payment failed: ${result['message']}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _withdraw() async {
    if (!_formKey.currentState!.validate()) return;

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    if (userProvider.currentUser == null) return;

    final amount = double.parse(_amountController.text);
    if (amount <= 0) return;

    if (amount > userProvider.currentUser!.balance) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Insufficient balance'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final result = await _paymentService.initiateWithdrawal(
        userProvider,
        amount,
      );

      if (result) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Withdrawal request submitted successfully!'),
            backgroundColor: AppColors.success,
          ),
        );

        // Clear the input
        _amountController.clear();
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Withdrawal failed'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: AppColors.error),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _selectAmount(double amount) {
    _amountController.text = amount.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Wallet'),
      body: Column(
        children: [
          Container(
            color: AppColors.primary,
            child: TabBar(
              controller: _tabController,
              indicatorColor: Colors.white,
              tabs: const [Tab(text: 'ADD MONEY'), Tab(text: 'WITHDRAW')],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [_buildAddMoneyTab(), _buildWithdrawTab()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddMoneyTab() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.md),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Add Money to Wallet', style: AppTextStyles.headline5),
              const SizedBox(height: AppDimensions.sm),
              const Text(
                'Choose an amount or enter a custom value to add to your wallet.',
                style: TextStyle(color: AppColors.textGrey),
              ),
              const SizedBox(height: AppDimensions.lg),

              // Amount options
              Wrap(
                spacing: AppDimensions.sm,
                runSpacing: AppDimensions.sm,
                children:
                    _amountOptions.map((amount) {
                      return GestureDetector(
                        onTap: () => _selectAmount(amount),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimensions.md,
                            vertical: AppDimensions.sm,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(
                              AppDimensions.buttonRadius,
                            ),
                            border: Border.all(
                              color: AppColors.primary.withAlpha(
                                (255 * 0.1).round(),
                              ),
                            ),
                          ),
                          child: Text(
                            '₹${amount.toStringAsFixed(0)}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      );
                    }).toList(),
              ),

              const SizedBox(height: AppDimensions.lg),

              // Custom amount input
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  prefixIcon: Icon(Icons.currency_rupee),
                  hintText: 'Enter amount',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an amount';
                  }

                  final amount = double.tryParse(value);
                  if (amount == null || amount <= 0) {
                    return 'Please enter a valid amount';
                  }

                  if (amount < 10) {
                    return 'Minimum amount is ₹10';
                  }

                  return null;
                },
              ),

              const SizedBox(height: AppDimensions.xl),

              // Add money button
              LoadingButton(
                text: 'ADD MONEY',
                isLoading: _isLoading,
                onPressed: _addMoney,
                width: double.infinity,
                icon: Icons.add,
              ),

              const SizedBox(height: AppDimensions.xl),

              // Recent transactions
              _buildTransactionsList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWithdrawTab() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.md),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Withdraw Money', style: AppTextStyles.headline5),
              const SizedBox(height: AppDimensions.sm),
              const Text(
                'Enter the amount you want to withdraw to your bank account.',
                style: TextStyle(color: AppColors.textGrey),
              ),
              const SizedBox(height: AppDimensions.lg),

              // Available balance
              Consumer<UserProvider>(
                builder: (context, userProvider, _) {
                  final user = userProvider.currentUser;

                  if (user == null) {
                    return const SizedBox.shrink();
                  }

                  return Container(
                    padding: const EdgeInsets.all(AppDimensions.md),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withAlpha((255 * 0.1).round()),
                      borderRadius: BorderRadius.circular(
                        AppDimensions.cornerRadius,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.account_balance_wallet,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: AppDimensions.sm),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Available Balance',
                              style: TextStyle(color: AppColors.textGrey),
                            ),
                            Text(
                              '₹${user.balance.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: AppDimensions.lg),

              // Withdraw amount input
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  prefixIcon: Icon(Icons.currency_rupee),
                  hintText: 'Enter amount to withdraw',
                ),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an amount';
                  }

                  final amount = double.tryParse(value);
                  if (amount == null || amount <= 0) {
                    return 'Please enter a valid amount';
                  }

                  final userProvider = Provider.of<UserProvider>(
                    context,
                    listen: false,
                  );
                  if (userProvider.currentUser != null &&
                      amount > userProvider.currentUser!.balance) {
                    return 'Amount exceeds available balance';
                  }

                  if (amount < 100) {
                    return 'Minimum withdrawal amount is ₹100';
                  }

                  return null;
                },
              ),

              const SizedBox(height: AppDimensions.xl),

              // Withdraw button
              LoadingButton(
                text: 'WITHDRAW',
                isLoading: _isLoading,
                onPressed: _withdraw,
                width: double.infinity,
                icon: Icons.arrow_outward,
              ),

              const SizedBox(height: AppDimensions.xl),

              // Recent transactions
              _buildTransactionsList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTransactionsList() {
    return Consumer<UserProvider>(
      builder: (context, userProvider, _) {
        if (userProvider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final transactions = userProvider.transactions;

        if (transactions.isEmpty) {
          return const Center(
            child: Text(
              'No transactions yet',
              style: TextStyle(color: AppColors.textGrey),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Recent Transactions', style: AppTextStyles.headline6),
            const SizedBox(height: AppDimensions.md),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: transactions.length > 5 ? 5 : transactions.length,
              itemBuilder: (context, index) {
                return TransactionItem(transaction: transactions[index]);
              },
            ),
          ],
        );
      },
    );
  }
}
