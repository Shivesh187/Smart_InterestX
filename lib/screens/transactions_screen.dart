import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/app_theme.dart';
import '../core/interest_calculator.dart';
import '../providers.dart';
import 'transaction_detail.dart';
import 'add__transaction.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  String? _filterType; // null = all, given, taken

  @override
  Widget build(BuildContext context) {
    final txAsync = ref.watch(transactionsProvider(_filterType));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transactions'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: _filterType == null,
                  onSelected: (_) => setState(() => _filterType = null),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Given'),
                  selected: _filterType == 'given',
                  onSelected: (_) => setState(() => _filterType = 'given'),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Taken'),
                  selected: _filterType == 'taken',
                  onSelected: (_) => setState(() => _filterType = 'taken'),
                ),
              ],
            ),
          ),
          Expanded(
            child: txAsync.when(
              data: (transactions) {
                if (transactions.isEmpty) {
                  return const Center(child: Text('No transactions found'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: transactions.length,
                  itemBuilder: (context, index) {
                    final tx = transactions[index];
                    final interest = InterestCalculator.calculateSimpleInterest(
                      principal: tx.principal,
                      annualRatePercent: tx.interestRate,
                      startDate: tx.startDate,
                      endDate: DateTime.now(),
                      isMonthlyRate: tx.interestType == 'monthly',
                    );

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        leading: CircleAvatar(
                          backgroundColor: tx.type == 'given'
                              ? AppTheme.success.withOpacity(0.15)
                              : AppTheme.danger.withOpacity(0.15),
                          child: Icon(
                            tx.type == 'given' ? Icons.arrow_upward : Icons.arrow_downward,
                            color: tx.type == 'given' ? AppTheme.success : AppTheme.danger,
                          ),
                        ),
                        title: Text(tx.contactName, style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(
                          '₹${tx.principal.toStringAsFixed(0)} • Interest: ₹${interest.toStringAsFixed(0)}\n'
                          '${DateFormat('dd MMM yyyy').format(tx.startDate)}'
                          '${tx.dueDate != null ? ' → ${DateFormat('dd MMM yyyy').format(tx.dueDate!)}' : ''}',
                        ),
                        isThreeLine: true,
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: tx.status == 'settled'
                                ? AppTheme.success.withOpacity(0.15)
                                : AppTheme.warning.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            tx.status.toUpperCase(),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: tx.status == 'settled' ? AppTheme.success : AppTheme.warning,
                            ),
                          ),
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => TransactionDetailScreen(transactionId: tx.id),
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }
}