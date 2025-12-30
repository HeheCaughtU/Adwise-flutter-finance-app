import 'package:flutter/material.dart';

class ICICIForm extends StatelessWidget {
  const ICICIForm({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("ICICI Bank Form"),
        backgroundColor: const Color(0xFF037ab6),
      ),
      body: Center(
        child: const Text(
          "This is the ICICI Bank Form",
          style: TextStyle(fontSize: 18, color: Colors.black),
        ),
      ),
    );
  }
}
