import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebViewScreen extends StatefulWidget {
  final String url;
  final String title;

  const WebViewScreen({super.key, required this.url, required this.title});

  @override
  _WebViewScreenState createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.title, // Dynamically set from the API
          style: const TextStyle(
            color: Colors.white, // Set text color to white
            fontSize: 20, // Optional: Adjust font size
            fontWeight: FontWeight.bold, // Optional: Add bold style
          ),
        ),
        backgroundColor: const Color(0xFF041e3f), // AppBar background color
        iconTheme: const IconThemeData(color: Colors.white), // Drawer icon color
      ),
      body: WebViewWidget(controller: _controller),
    );
  }
}
