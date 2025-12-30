import 'package:flutter/material.dart';

class AxisForm extends StatelessWidget {
  const AxisForm({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Axis Bank Form"),
        backgroundColor: const Color(0xFF037ab6),
      ),
      body: Center(
        child: const Text(
          "This is the Axis Bank Form",
          style: TextStyle(fontSize: 18, color: Colors.black),
        ),
      ),
    );
  }
}
