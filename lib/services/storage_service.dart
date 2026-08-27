import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadProof(String transactionId, File image) async {
    final filename = '${const Uuid().v4()}.jpg';
    final ref = _storage
        .ref()
        .child('payment_proofs')
        .child(transactionId)
        .child(filename);

    final UploadTask = await ref.putFile(
      image,
      SettableMetadata(contentType: 'image/jpeg'),
    );

    return await UploadTask.ref.getDownloadURL();
  }

  Future<void> deleteProof(String url) async{
    try{
      await _storage.refFromURL(url).delete();
    }catch(_){
      
    }
  }
}
