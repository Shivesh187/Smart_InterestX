import 'payment.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LoanTransaction {
  final String id;
  final String contactId;
  final String contactName;
  final double principal;
  final String type; // given | taken
  final double interestRate; // annual %
  final String interestType; // yearly | monthly
  final DateTime startDate;
  final DateTime? dueDate;
  final String notes;
  final String status; // active | partially_paid | settled
  final double totalPaid;
  final List<Payment> payments;
  final DateTime createdAt;
  final DateTime updatedAt;

  LoanTransaction({
    required this.id,
    required this.contactId,
    required this.contactName,
    required this.principal,
    required this.type,
    required this.interestRate,
    required this.interestType,
    required this.startDate,
    this.dueDate,
    this.notes = '',
    this.status = 'active',
    this.totalPaid = 0.0,
    this.payments = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory LoanTransaction.fromMap(Map<String, dynamic> map, String id) {
    return LoanTransaction(
      id: id,
      contactId: map['contactId'] ?? '',
      contactName: map['contactName'] ?? '',
      principal: (map['principal'] as num).toDouble(),
      type: map['type'] ?? 'given',
      interestRate: (map['interestRate'] as num).toDouble(),
      interestType: map['interestType'] ?? 'yearly',
      startDate: (map['startDate'] as Timestamp).toDate(),
      dueDate: map['dueDate'] != null
          ? (map['dueDate'] as Timestamp).toDate()
          : null,
      notes: map['notes'] ?? '',
      status: map['status'] ?? 'active',
      totalPaid: (map['totalPaid'] as num?)?.toDouble() ?? 0.0,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: (map['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'contact id': contactId,
      'contactName': contactName,
      'principal': principal,
      'type': type,
      'interestRate': interestRate,
      'interestType': interestType,
      'startDate': Timestamp.fromDate(startDate),
      'dueDate': dueDate != null ? Timestamp.fromDate(dueDate!) : null,
      'notes': notes,
      'status': status,
      'totalPaid': totalPaid,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  LoanTransaction copyWith({
    String? contactId,
    String? contactName,
    double? principal,
    String? type,
    double? interestRate,
    String? interestType,
    DateTime? startDate,
    DateTime? dueDate,
    String? notes,
    String? status,
    double? totalPaid,
  }) {
    return LoanTransaction(
      id: id,
      contactId: contactId ?? this.contactId,
      contactName: contactName ?? this.contactName,
      principal: principal ?? this.principal,
      type: type ?? this.type,
      interestRate: interestRate ?? this.interestRate,
      interestType: interestType ?? this.interestType,
      startDate: startDate ?? this.startDate,
      dueDate: dueDate ?? this.dueDate,
      notes: notes ?? this.notes,
      status: status ?? this.status,
      totalPaid: totalPaid ?? this.totalPaid,
      payments: payments,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
