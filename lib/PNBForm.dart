import 'package:flutter/material.dart';

class PNBForm extends StatelessWidget {
  const PNBForm({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("PNB Bank Form"),
        backgroundColor: const Color(0xFF037ab6),
      ),
      body: Center(
        child: const Text(
          "This is the PNB Bank Form",
          style: TextStyle(fontSize: 18, color: Colors.black),
        ),
      ),
    );
  }
}
