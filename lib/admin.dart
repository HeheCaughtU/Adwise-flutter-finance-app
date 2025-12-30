import 'package:flutter/material.dart';
import 'package:firebase_storage/firebase_storage.dart';

class AdminDashboard extends StatelessWidget {
  final storageRef = FirebaseStorage.instance.ref('pdfs');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Admin - Form PDFs')),
      body: FutureBuilder<List<Reference>>(
        future: storageRef.listAll().then((listResult) => listResult.items),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return CircularProgressIndicator();
          final files = snapshot.data!;
          return ListView(
            children: files.map((file) {
              return ListTile(
                title: Text(file.name),
                trailing: IconButton(
                  icon: Icon(Icons.download),
                  onPressed: () async {
                    final url = await file.getDownloadURL();
                    // Open PDF URL in browser or download.
                    print('PDF URL: $url');
                  },
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
