import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../core/app_theme.dart';
import '../../core/interest_calculator.dart';
import '../../models/transaction.dart';
import '../providers.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txAsync = ref.watch(allTransactionsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: txAsync.when(
        data: (transactions) {
          if (transactions.isEmpty) {
            return const Center(child: Text('No data available yet'));
          }

          final given = transactions.where((t) => t.type == 'given').toList();
          final taken = transactions.where((t) => t.type == 'taken').toList();

          double totalEarned = 0;
          double totalPaidInterest = 0;
          double totalReceivable = 0;
          double totalPayable = 0;

          for (final t in given) {
            final interest = InterestCalculator.calculateSimpleInterest(
              principal: t.principal,
              annualRatePercent: t.interestRate,
              startDate: t.startDate,
              endDate: DateTime.now(),
              isMonthlyRate: t.interestType == 'monthly',
            );
            totalEarned += interest;
            totalReceivable += InterestCalculator.remainingAmount(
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
            totalPayable += InterestCalculator.remainingAmount(
              principal: t.principal,
              interest: interest,
              totalPaid: t.totalPaid,
            );
          }

          // Monthly interest flow (last 6 months)
          final monthlyData = _buildMonthlyData(transactions);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Summary Cards
                Row(
                  children: [
                    Expanded(
                      child: _SummaryCard(
                        title: 'Interest Earned',
                        value: '₹${totalEarned.toStringAsFixed(0)}',
                        color: AppTheme.success,
                        icon: Icons.trending_up,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SummaryCard(
                        title: 'Interest Paid',
                        value: '₹${totalPaidInterest.toStringAsFixed(0)}',
                        color: AppTheme.danger,
                        icon: Icons.trending_down,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _SummaryCard(
                        title: 'Receivable',
                        value: '₹${totalReceivable.toStringAsFixed(0)}',
                        color: AppTheme.primary,
                        icon: Icons.call_received,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SummaryCard(
                        title: 'Payable',
                        value: '₹${totalPayable.toStringAsFixed(0)}',
                        color: AppTheme.warning,
                        icon: Icons.call_made,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // Given vs Taken Pie Chart
                Text(
                  'Given vs Taken',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 220,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Expanded(
                            child: PieChart(
                              PieChartData(
                                sectionsSpace: 2,
                                centerSpaceRadius: 40,
                                sections: [
                                  PieChartSectionData(
                                    value: given.fold<double>(
                                      0.0,
                                      (sum, t) => sum + t.principal,
                                    ),
                                    title: 'Given',
                                    color: AppTheme.success,
                                    radius: 50,
                                    titleStyle: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  PieChartSectionData(
                                    value: taken.fold<double>(
                                      0.0,
                                      (sum, t) => sum + t.principal,
                                    ),
                                    title: 'Taken',
                                    color: AppTheme.danger,
                                    radius: 50,
                                    titleStyle: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _legendItem(AppTheme.success, 'Given'),
                              const SizedBox(height: 8),
                              _legendItem(AppTheme.danger, 'Taken'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // Monthly Interest Flow
                Text(
                  'Monthly Interest Flow',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 260,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY:
                              monthlyData
                                      .map((e) => e.earned + e.paid)
                                      .fold(0.0, (a, b) => a > b ? a : b) *
                                  1.2 +
                              1,
                          barTouchData: BarTouchData(enabled: true),
                          titlesData: FlTitlesData(
                            show: true,
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  final index = value.toInt();
                                  if (index >= 0 &&
                                      index < monthlyData.length) {
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: Text(
                                        monthlyData[index].label,
                                        style: const TextStyle(fontSize: 11),
                                      ),
                                    );
                                  }
                                  return const SizedBox();
                                },
                              ),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 40,
                                getTitlesWidget: (value, meta) => Text(
                                  value.toInt().toString(),
                                  style: const TextStyle(fontSize: 10),
                                ),
                              ),
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                          ),
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                          ),
                          borderData: FlBorderData(show: false),
                          barGroups: List.generate(monthlyData.length, (i) {
                            final d = monthlyData[i];
                            return BarChartGroupData(
                              x: i,
                              barRods: [
                                BarChartRodData(
                                  toY: d.earned,
                                  color: AppTheme.success,
                                  width: 12,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(4),
                                  ),
                                ),
                                BarChartRodData(
                                  toY: d.paid,
                                  color: AppTheme.danger,
                                  width: 12,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(4),
                                  ),
                                ),
                              ],
                            );
                          }),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _legendItem(AppTheme.success, 'Earned'),
                    const SizedBox(width: 24),
                    _legendItem(AppTheme.danger, 'Paid'),
                  ],
                ),
                const SizedBox(height: 32),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  List<_MonthData> _buildMonthlyData(List<LoanTransaction> transactions) {
    final now = DateTime.now();
    final List<_MonthData> result = [];

    for (int i = 5; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i, 1);
      final nextMonth = DateTime(now.year, now.month - i + 1, 1);
      final label = DateFormat('MMM').format(month);

      double earned = 0;
      double paid = 0;

      for (final t in transactions) {
        // Simplified: interest accrued in this month (very basic approximation)
        if (t.startDate.isBefore(nextMonth) &&
            (t.dueDate == null || t.dueDate!.isAfter(month))) {
          final start = t.startDate.isAfter(month) ? t.startDate : month;
          final end = nextMonth.isBefore(DateTime.now())
              ? nextMonth
              : DateTime.now();
          if (end.isAfter(start)) {
            final interest = InterestCalculator.calculateSimpleInterest(
              principal: t.principal,
              annualRatePercent: t.interestRate,
              startDate: start,
              endDate: end,
              isMonthlyRate: t.interestType == 'monthly',
            );
            if (t.type == 'given') {
              earned += interest;
            } else {
              paid += interest;
            }
          }
        }
      }

      result.add(_MonthData(label: label, earned: earned, paid: paid));
    }
    return result;
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 13)),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  final IconData icon;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthData {
  final String label;
  final double earned;
  final double paid;
  _MonthData({required this.label, required this.earned, required this.paid});
}
