import 'dart:io';
import 'package:csv/csv.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/transaction.dart';

class ExportService {
  Future<void> exportTransactionsToCsv(
    List<LoanTransaction> transactions,
  ) async {
    final List<List<dynamic>> rows = [
      [
        'ID',
        'Contact',
        'Type',
        'Principal',
        'Interest Rate',
        'Interest Type',
        'Start Date',
        'Due Date',
        'Status',
        'Total Paid',
        'Notes',
      ],
    ];

    final dateFormat = DateFormat('yyyy-MM-dd');

    for (final tx in transactions) {
      rows.add([
        tx.id,
        tx.contactName,
        tx.type,
        tx.principal,
        tx.interestRate,
        tx.interestType,
        dateFormat.format(tx.startDate),
        tx.dueDate != null ? dateFormat.format(tx.dueDate!) : '',
        tx.status,
        tx.totalPaid,
        tx.notes,
      ]);
    }

    final csv = const CsvEncoder().convert(rows);
    final dir = await getTemporaryDirectory();
    final filePath = '${dir.path}/smartinterestx_export_${DateTime.now().millisecondsSinceEpoch}.csv';
    final file = File(filePath);

    await file.writeAsString(csv);

    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'SmartInterestX Transactions Export',
    );
  }
}