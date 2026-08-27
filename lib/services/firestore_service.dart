import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/contact.dart';
import '../models/transaction.dart';
import '../models/payment.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ==================== CONTACTS ====================
  CollectionReference get _contacts => _db.collection('contacts');

  Future<String> addContact(Contact contact) async {
    final doc = await _contacts.add(contact.toMap());
    return doc.id;
  }

  Future<void> updateContact(Contact contact) async {
    await _contacts.doc(contact.id).update(contact.toMap());
  }

  Future<void> deleteContact(String id) async {
    await _contacts.doc(id).delete();
  }

  Stream<List<Contact>> watchContacts() {
    return _contacts.orderBy('name').snapshots().map(
          (snap) => snap.docs
              .map((d) => Contact.fromMap(d.data() as Map<String, dynamic>, d.id))
              .toList(),
        );
  }

  Future<Contact?> getContact(String id) async {
    final doc = await _contacts.doc(id).get();
    if (!doc.exists) return null;
    return Contact.fromMap(doc.data() as Map<String, dynamic>, doc.id);
  }

  // ==================== TRANSACTIONS ====================
  CollectionReference get _transactions => _db.collection('transactions');

  Future<String> addTransaction(LoanTransaction tx) async {
    final doc = await _transactions.add(tx.toMap());
    return doc.id;
  }

  Future<void> updateTransaction(LoanTransaction tx) async {
    await _transactions.doc(tx.id).update(tx.toMap());
  }

  Future<void> deleteTransaction(String id) async {
    // Also delete payments subcollection if needed
    await _transactions.doc(id).delete();
  }

  Stream<List<LoanTransaction>> watchTransactions({String? type, String? status}) {
    Query query = _transactions.orderBy('startDate', descending: true);

    if (type != null) {
      query = query.where('type', isEqualTo: type);
    }
    if (status != null) {
      query = query.where('status', isEqualTo: status);
    }

    return query.snapshots().map(
          (snap) => snap.docs
              .map((d) => LoanTransaction.fromMap(
                  d.data() as Map<String, dynamic>, d.id))
              .toList(),
        );
  }

  Future<LoanTransaction?> getTransaction(String id) async {
    final doc = await _transactions.doc(id).get();
    if (!doc.exists) return null;
    return LoanTransaction.fromMap(doc.data() as Map<String, dynamic>, doc.id);
  }

  // ==================== PAYMENTS ====================
  Future<void> addPayment(String transactionId, Payment payment) async {
    final txRef = _transactions.doc(transactionId);
    final paymentRef = txRef.collection('payments').doc();

    await _db.runTransaction((transaction) async {
      final txSnap = await transaction.get(txRef);
      if (!txSnap.exists) throw Exception('Transaction not found');

      final data = txSnap.data() as Map<String, dynamic>;
      final currentPaid = (data['totalPaid'] as num?)?.toDouble() ?? 0.0;
      final newPaid = currentPaid + payment.amount;

      // Determine new status
      final principal = (data['principal'] as num).toDouble();
      // Note: You may want to recalculate interest here for accurate status
      String newStatus = 'partially_paid';
      if (newPaid >= principal) {
        newStatus = 'settled'; // simplified – ideally compare with total payable
      }

      transaction.set(paymentRef, payment.toMap());
      transaction.update(txRef, {
        'totalPaid': newPaid,
        'status': newStatus,
        'updatedAt': Timestamp.now(),
      });
    });
  }

  Stream<List<Payment>> watchPayments(String transactionId) {
    return _transactions
        .doc(transactionId)
        .collection('payments')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => Payment.fromMap(d.data(), d.id))
            .toList());
  }
}