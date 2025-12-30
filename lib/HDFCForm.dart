import 'package:flutter/material.dart';

class HDFCForm extends StatelessWidget {
  const HDFCForm({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("HDFC Bank Form"),
        backgroundColor: const Color(0xFF037ab6),
      ),
      body: Center(
        child: const Text(
          "This is the HDFC Bank Form",
          style: TextStyle(fontSize: 18, color: Colors.black),
        ),
      ),
    );
  }
}
