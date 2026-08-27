import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/app_theme.dart';
import '../../core/interest_calculator.dart';
import '../../models/transaction.dart';
import '../../models/payment.dart';
import '../providers.dart';
import '/screens/add__transaction.dart';

class TransactionDetailScreen extends ConsumerStatefulWidget {
  final String transactionId;

  const TransactionDetailScreen({super.key, required this.transactionId});

  @override
  ConsumerState<TransactionDetailScreen> createState() => _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends ConsumerState<TransactionDetailScreen> {
  bool _isLoading = false;

  Future<void> _recordPayment(LoanTransaction tx) async {
    final amountController = TextEditingController();
    String mode = 'UPI';
    File? proofImage;

    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Record Payment', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  TextField(
                    controller: amountController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Amount *',
                      prefixText: '₹ ',
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: mode,
                    decoration: const InputDecoration(labelText: 'Payment Mode'),
                    items: ['UPI', 'Bank Transfer', 'Cash', 'Other']
                        .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                        .toList(),
                    onChanged: (v) => setModalState(() => mode = v!),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () async {
                          final picker = ImagePicker();
                          final picked = await picker.pickImage(source: ImageSource.gallery);
                          if (picked != null) {
                            setModalState(() => proofImage = File(picked.path));
                          }
                        },
                        icon: const Icon(Icons.image),
                        label: Text(proofImage == null ? 'Attach Proof' : 'Change Proof'),
                      ),
                      if (proofImage != null) ...[
                        const SizedBox(width: 12),
                        const Icon(Icons.check_circle, color: AppTheme.success),
                      ],
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        if (amountController.text.isEmpty ||
                            double.tryParse(amountController.text) == null) {
                          return;
                        }
                        Navigator.pop(ctx, true);
                      },
                      child: const Text('Save Payment'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    if (result == true && amountController.text.isNotEmpty) {
      setState(() => _isLoading = true);
      try {
        final amount = double.parse(amountController.text);
        String? proofUrl;

        if (proofImage != null) {
          proofUrl = await ref.read(storageServiceProvider).uploadProof(tx.id, proofImage!);
        }

        final payment = Payment(
          id: '',
          amount: amount,
          date: DateTime.now(),
          mode: mode,
          proofUrl: proofUrl,
          createdAt: DateTime.now(),
        );

        await ref.read(firestoreServiceProvider).addPayment(tx.id, payment);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Payment recorded'), backgroundColor: AppTheme.success),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: AppTheme.danger),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final txFuture = ref.watch(firestoreServiceProvider).getTransaction(widget.transactionId);
    final paymentsStream = ref.watch(firestoreServiceProvider).watchPayments(widget.transactionId);

    return FutureBuilder<LoanTransaction?>(
      future: txFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (!snapshot.hasData || snapshot.data == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Transaction not found')),
          );
        }

        final tx = snapshot.data!;
        final interestToday = InterestCalculator.calculateSimpleInterest(
          principal: tx.principal,
          annualRatePercent: tx.interestRate,
          startDate: tx.startDate,
          endDate: DateTime.now(),
          isMonthlyRate: tx.interestType == 'monthly',
        );
        final totalToday = InterestCalculator.totalPayable(principal: tx.principal, interest: interestToday);
        final remaining = InterestCalculator.remainingAmount(
          principal: tx.principal,
          interest: interestToday,
          totalPaid: tx.totalPaid,
        );

        return Scaffold(
          appBar: AppBar(
            title: const Text('Transaction Details'),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddTransactionScreen(existing: tx),
                    ),
                  );
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Header Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: tx.type == 'given'
                            ? AppTheme.success.withOpacity(0.15)
                            : AppTheme.danger.withOpacity(0.15),
                        child: Icon(
                          tx.type == 'given' ? Icons.arrow_upward : Icons.arrow_downward,
                          color: tx.type == 'given' ? AppTheme.success : AppTheme.danger,
                          size: 28,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(tx.contactName,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(
                        '${tx.type.toUpperCase()} • ${tx.status.toUpperCase()}',
                        style: TextStyle(
                          color: tx.status == 'settled' ? AppTheme.success : AppTheme.warning,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Amount Summary
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _detailRow('Principal', '₹${tx.principal.toStringAsFixed(2)}'),
                      _detailRow('Interest Rate', '${tx.interestRate}% ${tx.interestType}'),
                      _detailRow('Interest till today', '₹${interestToday.toStringAsFixed(2)}'),
                      _detailRow('Total till today', '₹${totalToday.toStringAsFixed(2)}'),
                      const Divider(height: 24),
                      _detailRow('Total Paid', '₹${tx.totalPaid.toStringAsFixed(2)}',
                          valueColor: AppTheme.success),
                      _detailRow('Remaining', '₹${remaining.toStringAsFixed(2)}',
                          valueColor: remaining > 0 ? AppTheme.danger : AppTheme.success),
                      if (tx.dueDate != null)
                        _detailRow('Due Date', DateFormat('dd MMM yyyy').format(tx.dueDate!)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Notes
              if (tx.notes.isNotEmpty) ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Notes', style: TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        Text(tx.notes),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Payments Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Payment History', style: Theme.of(context).textTheme.titleMedium),
                  TextButton.icon(
                    onPressed: _isLoading ? null : () => _recordPayment(tx),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Payment'),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              StreamBuilder<List<Payment>>(
                stream: paymentsStream,
                builder: (context, paySnap) {
                  if (paySnap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final payments = paySnap.data ?? [];
                  if (payments.isEmpty) {
                    return const Card(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: Text('No payments recorded yet')),
                      ),
                    );
                  }
                  return Column(
                    children: payments.map((p) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: const Icon(Icons.payment, color: AppTheme.primary),
                          title: Text('₹${p.amount.toStringAsFixed(2)}',
                              style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text('${p.mode} • ${DateFormat('dd MMM yyyy').format(p.date)}'),
                          trailing: p.proofUrl != null
                              ? IconButton(
                                  icon: const Icon(Icons.image),
                                  onPressed: () {
                                    showDialog(
                                      context: context,
                                      builder: (_) => Dialog(
                                        child: CachedNetworkImage(imageUrl: p.proofUrl!),
                                      ),
                                    );
                                  },
                                )
                              : null,
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
              const SizedBox(height: 32),
            ],
          ),
        );
      },
    );
  }

  Widget _detailRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600)),
          Text(value,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: valueColor,
              )),
        ],
      ),
    );
  }
}