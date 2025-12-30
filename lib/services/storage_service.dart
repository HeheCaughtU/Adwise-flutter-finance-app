import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<void> uploadSignature(String docId, File file) async {
    try {
      final ref = _storage.ref().child('signatures/$docId.png');
      await ref.putFile(file);
      print("Signature uploaded successfully.");
    } catch (e) {
      print("Error uploading signature: $e");
    }
  }

  Future<String> uploadPdfToFirestore(String documentId, File pdfFile) async {
    try {
      final ref = FirebaseStorage.instance.ref().child('pdfs/$documentId.pdf');
      await ref.putFile(pdfFile);
      return await ref.getDownloadURL();
    } catch (e) {
      print("❌ Error uploading PDF: $e");
      return '';
    }
  }

}
