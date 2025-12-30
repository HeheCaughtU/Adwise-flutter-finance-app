import 'package:flutter/material.dart';

class SBIForm extends StatelessWidget {
  const SBIForm({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("SBI Bank Form"),
        backgroundColor: const Color(0xFF037ab6),
      ),
      body: Center(
        child: const Text(
          "This is the SBI Bank Form",
          style: TextStyle(fontSize: 18, color: Colors.black),
        ),
      ),
    );
  }
}
