import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';
import '../services/export_service.dart';
import '../models/contact.dart';
import '../models/transaction.dart';

final firestoreServiceProvider = Provider((ref) => FirestoreService());
final storageServiceProvider = Provider((ref) => StorageService());
final exportServiceProvider = Provider((ref) => ExportService());

final contactsProvider = StreamProvider<List<Contact>>((ref) {
  return ref.watch(firestoreServiceProvider).watchContacts();
});

final transactionsProvider = StreamProvider.family<List<LoanTransaction>, String?>((ref,type){
  return ref.watch(firestoreServiceProvider).watchTransactions(type: type);
});

final allTransactionsProvider = StreamProvider<List<LoanTransaction>>((ref) {
  return ref.watch(firestoreServiceProvider).watchTransactions();
});