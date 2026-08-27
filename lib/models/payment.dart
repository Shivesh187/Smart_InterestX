import 'package:cloud_firestore/cloud_firestore.dart';

class Payment {
  final String id;
  final double amount;
  final DateTime date;
  final String mode;
  final String? proofUrl;
  final String? notes;
  final DateTime createdAt;

  Payment({
    required this.id,
    required this.amount,
    required this.date,
    required this.mode,
    required this.createdAt,
    this.notes,
    this.proofUrl,
  });

  factory Payment.fromMap(Map<String, dynamic> map, String id) {
    return Payment(
      id: id,
      amount: (map['amount'] as num).toDouble(),
      date: (map['date'] as Timestamp).toDate(),
      mode: map['mode'] ?? 'Cash',
      proofUrl: map['proofUrl'],
      notes: map['notes'],
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'amount': amount,
      'date': Timestamp.fromDate(date),
      'mode': mode,
      'proofurl': proofUrl,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
