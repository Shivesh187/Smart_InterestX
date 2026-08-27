import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/app_theme.dart';
import '../../core/interest_calculator.dart';
import '../../models/contact.dart';
import '../../models/transaction.dart';
import '../providers.dart';
import '../screens/add_contact_screen.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  final LoanTransaction? existing;

  const AddTransactionScreen({super.key, this.existing});

  @override
  ConsumerState<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();

  final _amountController = TextEditingController();
  final _rateController = TextEditingController();
  final _notesController = TextEditingController();

  String _type = 'given';
  String _interestType = 'yearly';
  Contact? _selectedContact;
  DateTime _startDate = DateTime.now();
  DateTime? _dueDate;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      final tx = widget.existing!;
      _amountController.text = tx.principal.toString();
      _rateController.text = tx.interestRate.toString();
      _notesController.text = tx.notes;
      _type = tx.type;
      _interestType = tx.interestType;
      _startDate = tx.startDate;
      _dueDate = tx.dueDate;
      // Contact will be loaded later if needed
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _rateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : (_dueDate ?? DateTime.now().add(const Duration(days: 30))),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _dueDate = picked;
        }
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedContact == null && widget.existing == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a contact')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final service = ref.read(firestoreServiceProvider);
      final principal = double.parse(_amountController.text.trim());
      final rate = double.parse(_rateController.text.trim());

      if (widget.existing == null) {
        final tx = LoanTransaction(
          id: '',
          contactId: _selectedContact!.id,
          contactName: _selectedContact!.name,
          principal: principal,
          type: _type,
          interestRate: rate,
          interestType: _interestType,
          startDate: _startDate,
          dueDate: _dueDate,
          notes: _notesController.text.trim(),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        await service.addTransaction(tx);
      } else {
        final updated = widget.existing!.copyWith(
          principal: principal,
          type: _type,
          interestRate: rate,
          interestType: _interestType,
          startDate: _startDate,
          dueDate: _dueDate,
          notes: _notesController.text.trim(),
        );
        await service.updateTransaction(updated);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.existing == null
                ? 'Transaction added successfully'
                : 'Transaction updated'),
            backgroundColor: AppTheme.success,
          ),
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

  @override
  Widget build(BuildContext context) {
    final contactsAsync = ref.watch(contactsProvider);

    // Live interest preview
    double? interestToday;
    double? interestDue;
    double? totalToday;
    double? totalDue;

    final amount = double.tryParse(_amountController.text);
    final rate = double.tryParse(_rateController.text);

    if (amount != null && rate != null && amount > 0 && rate >= 0) {
      interestToday = InterestCalculator.calculateSimpleInterest(
        principal: amount,
        annualRatePercent: rate,
        startDate: _startDate,
        endDate: DateTime.now(),
        isMonthlyRate: _interestType == 'monthly',
      );
      totalToday = InterestCalculator.totalPayable(principal: amount, interest: interestToday);

      if (_dueDate != null) {
        interestDue = InterestCalculator.calculateSimpleInterest(
          principal: amount,
          annualRatePercent: rate,
          startDate: _startDate,
          endDate: _dueDate!,
          isMonthlyRate: _interestType == 'monthly',
        );
        totalDue = InterestCalculator.totalPayable(principal: amount, interest: interestDue);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Add Transaction' : 'Edit Transaction'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Type Selector
            Text('Transaction Type', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'given', label: Text('Given (Lent)'), icon: Icon(Icons.arrow_upward)),
                ButtonSegment(value: 'taken', label: Text('Taken (Borrowed)'), icon: Icon(Icons.arrow_downward)),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
            const SizedBox(height: 24),

            // Contact Selector
            if (widget.existing == null) ...[
              Text('Contact', style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              contactsAsync.when(
                data: (contacts) {
                  return DropdownButtonFormField<Contact>(
                    value: _selectedContact,
                    decoration: const InputDecoration(
                      hintText: 'Select contact',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    items: contacts
                        .map((c) => DropdownMenuItem(value: c, child: Text('${c.name} (${c.mobile})')))
                        .toList(),
                    onChanged: (c) => setState(() => _selectedContact = c),
                    validator: (v) => v == null ? 'Please select a contact' : null,
                  );
                },
                loading: () => const LinearProgressIndicator(),
                error: (_, __) => const Text('Failed to load contacts'),
              ),
              TextButton.icon(
                onPressed: () async {
                  final newContact = await Navigator.push<Contact>(
                    context,
                    MaterialPageRoute(builder: (_) => const AddContactScreen()),
                  );
                  if (newContact != null) {
                    setState(() => _selectedContact = newContact);
                  }
                },
                icon: const Icon(Icons.add),
                label: const Text('Create New Contact'),
              ),
              const SizedBox(height: 16),
            ],

            // Amount
            TextFormField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Principal Amount *',
                prefixText: '₹ ',
                prefixIcon: Icon(Icons.currency_rupee),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Enter amount';
                if (double.tryParse(v) == null || double.parse(v) <= 0) return 'Enter valid amount';
                return null;
              },
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),

            // Interest Rate
            TextFormField(
              controller: _rateController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Interest Rate (%) *',
                suffixText: '%',
                prefixIcon: Icon(Icons.percent),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Enter interest rate';
                if (double.tryParse(v) == null || double.parse(v) < 0) return 'Enter valid rate';
                return null;
              },
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),

            // Interest Type
            Text('Interest Type', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'yearly', label: Text('Yearly')),
                ButtonSegment(value: 'monthly', label: Text('Monthly')),
              ],
              selected: {_interestType},
              onSelectionChanged: (s) => setState(() => _interestType = s.first),
            ),
            const SizedBox(height: 24),

            // Dates
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _pickDate(isStart: true),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Start Date *',
                        prefixIcon: Icon(Icons.calendar_today),
                      ),
                      child: Text(DateFormat('dd MMM yyyy').format(_startDate)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: () => _pickDate(isStart: false),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Due Date (Optional)',
                        prefixIcon: const Icon(Icons.event),
                        suffixIcon: _dueDate != null
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () => setState(() => _dueDate = null),
                              )
                            : null,
                      ),
                      child: Text(_dueDate != null
                          ? DateFormat('dd MMM yyyy').format(_dueDate!)
                          : 'Select date'),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Notes
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Notes (Optional)',
                prefixIcon: Icon(Icons.notes),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),

            // Live Preview Card
            if (interestToday != null) ...[
              Card(
                color: AppTheme.primary.withOpacity(0.08),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.calculate, color: AppTheme.primary),
                          const SizedBox(width: 8),
                          Text('Interest Preview',
                              style: TextStyle(
                                  fontWeight: FontWeight.w600, color: AppTheme.primary)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _previewRow('Interest till today', '₹${interestToday.toStringAsFixed(2)}'),
                      _previewRow('Total till today', '₹${totalToday!.toStringAsFixed(2)}'),
                      if (interestDue != null) ...[
                        const Divider(height: 20),
                        _previewRow('Interest till due', '₹${interestDue.toStringAsFixed(2)}'),
                        _previewRow('Total till due', '₹${totalDue!.toStringAsFixed(2)}'),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Save Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _save,
                child: _isLoading
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Text(widget.existing == null ? 'Save Transaction' : 'Update Transaction'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _previewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade700)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}