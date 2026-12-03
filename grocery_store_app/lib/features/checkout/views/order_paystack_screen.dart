import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Paystack collects payment details; the server verifies the outcome.
class OrderPaystackScreen extends StatefulWidget {
  const OrderPaystackScreen({super.key, required this.url});
  final String url;

  @override
  State<OrderPaystackScreen> createState() => _OrderPaystackScreenState();
}

class _OrderPaystackScreenState extends State<OrderPaystackScreen> {
  late final WebViewController controller;

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse(widget.url));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Pay with Paystack'), actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Check payment')),
    ]),
    body: WebViewWidget(controller: controller),
  );
}
