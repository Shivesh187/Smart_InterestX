import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app_theme.dart';
import '../../core/interest_calculator.dart';
import '../providers.dart';
import '../../models/transaction.dart';
import '../screens/contacts_screen.dart';
import '../screens/transactions_screen.dart';
import '../screens/analytics_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/add__transaction.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0;

  final _pages = const [
    DashboardTab(),
    ContactsScreen(),
    TransactionsScreen(),
    AnalyticsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: 'Contacts'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'Loans'),
          NavigationDestination(icon: Icon(Icons.bar_chart_outlined), selectedIcon: Icon(Icons.bar_chart), label: 'Analytics'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
      floatingActionButton: _currentIndex == 0 || _currentIndex == 2
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Add Loan'),
            )
          : null,
    );
  }
}

class DashboardTab extends ConsumerWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txAsync = ref.watch(allTransactionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('SmartInterestX'),
        actions: [
          IconButton(icon: const Icon(Icons.notifications_outlined), onPressed: () {}),
        ],
      ),
      body: txAsync.when(
        data: (transactions) {
          final given = transactions.where((t) => t.type == 'given').toList();
          final taken = transactions.where((t) => t.type == 'taken').toList();

          double totalEarned = 0;
          double totalPaidInterest = 0;
          double receivable = 0;
          double payable = 0;

          for (final t in given) {
            final interest = InterestCalculator.calculateSimpleInterest(
              principal: t.principal,
              annualRatePercent: t.interestRate,
              startDate: t.startDate,
              endDate: DateTime.now(),
              isMonthlyRate: t.interestType == 'monthly',
            );
            totalEarned += interest;
            receivable += InterestCalculator.remainingAmount(
              principal: t.principal,
              interest: interest,
              totalPaid: t.totalPaid,
            );
          }

          for (final t in taken) {
            final interest = InterestCalculator.calculateSimpleInterest(
              principal: t.principal,
              annualRatePercent: t.interestRate,
              startDate: t.startDate,
              endDate: DateTime.now(),
              isMonthlyRate: t.interestType == 'monthly',
            );
            totalPaidInterest += interest;
            payable += InterestCalculator.remainingAmount(
              principal: t.principal,
              interest: interest,
              totalPaid: t.totalPaid,
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Overview Cards
                Row(
                  children: [
                    Expanded(child: _StatCard(title: 'Interest Earned', value: '₹${totalEarned.toStringAsFixed(0)}', color: AppTheme.success, icon: Icons.trending_up)),
                    const SizedBox(width: 12),
                    Expanded(child: _StatCard(title: 'Interest Paid', value: '₹${totalPaidInterest.toStringAsFixed(0)}', color: AppTheme.danger, icon: Icons.trending_down)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _StatCard(title: 'Receivable', value: '₹${receivable.toStringAsFixed(0)}', color: AppTheme.primary, icon: Icons.call_received)),
                    const SizedBox(width: 12),
                    Expanded(child: _StatCard(title: 'Payable', value: '₹${payable.toStringAsFixed(0)}', color: AppTheme.warning, icon: Icons.call_made)),
                  ],
                ),
                const SizedBox(height: 24),
                Text('Recent Transactions', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                ...transactions.take(5).map((t) => _TransactionTile(tx: t)),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  final IconData icon;

  const _StatCard({required this.title, required this.value, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 12),
            Text(title, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final LoanTransaction tx;
  const _TransactionTile({required this.tx});

  @override
  Widget build(BuildContext context) {
    final isGiven = tx.type == 'given';
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isGiven ? AppTheme.success.withOpacity(0.15) : AppTheme.danger.withOpacity(0.15),
          child: Icon(isGiven ? Icons.arrow_upward : Icons.arrow_downward,
              color: isGiven ? AppTheme.success : AppTheme.danger),
        ),
        title: Text(tx.contactName, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('${tx.type.toUpperCase()} • ₹${tx.principal.toStringAsFixed(0)}'),
        trailing: Text(
          tx.status.toUpperCase(),
          style: TextStyle(
            fontSize: 12,
            color: tx.status == 'settled' ? AppTheme.success : AppTheme.warning,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}