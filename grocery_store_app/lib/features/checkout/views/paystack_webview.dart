// Replaced by the native Charge-API payment flow (payment_method_screen.dart
// + card/momo/bank_transfer_screen.dart), which uses our own UI instead of
// Paystack's hosted checkout page. Left here commented out rather than
// deleted, per project convention, in case the hosted-checkout redirect is
// ever needed again (e.g. as a 3DS fallback).
//
// import 'package:flutter/material.dart';
// import 'package:webview_flutter/webview_flutter.dart';
//
// import '../../../core/config/app_config.dart';
//
// /// Result of the Paystack checkout web view.
// class PaystackResult {
//   final bool success;
//   final String reference;
//   const PaystackResult(this.success, this.reference);
// }
//
// /// Hosts the Paystack-hosted checkout page (`authorization_url`) and detects
// /// completion by watching for the configured callback URL. Verification is then
// /// done **server-side** (never trust the client) by the CheckoutCubit.
// class PaystackWebView extends StatefulWidget {
//   const PaystackWebView({
//     super.key,
//     required this.authorizationUrl,
//     required this.reference,
//   });
//
//   final String authorizationUrl;
//   final String reference;
//
//   @override
//   State<PaystackWebView> createState() => _PaystackWebViewState();
// }
//
// class _PaystackWebViewState extends State<PaystackWebView> {
//   late final WebViewController _controller;
//   bool _finished = false;
//
//   @override
//   void initState() {
//     super.initState();
//     _controller = WebViewController()
//       ..setJavaScriptMode(JavaScriptMode.unrestricted)
//       ..setNavigationDelegate(
//         NavigationDelegate(
//           onNavigationRequest: (req) {
//             if (_isCallback(req.url)) {
//               _complete(true);
//               return NavigationDecision.prevent;
//             }
//             return NavigationDecision.navigate;
//           },
//           onUrlChange: (change) {
//             final url = change.url;
//             if (url != null && _isCallback(url)) _complete(true);
//           },
//         ),
//       )
//       ..loadRequest(Uri.parse(widget.authorizationUrl));
//   }
//
//   bool _isCallback(String url) {
//     final cb = AppConfig.paymentCallbackUrl;
//     if (cb.isNotEmpty && url.startsWith(cb)) return true;
//     // Common Paystack patterns when no explicit callback is set.
//     return url.contains('paystack') &&
//         (url.contains('/close') || url.contains('trxref='));
//   }
//
//   void _complete(bool success) {
//     if (_finished) return;
//     _finished = true;
//     Navigator.of(context).pop(PaystackResult(success, widget.reference));
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Complete payment'),
//         leading: IconButton(
//           icon: const Icon(Icons.close),
//           onPressed: () => _complete(false),
//         ),
//       ),
//       body: WebViewWidget(controller: _controller),
//     );
//   }
// }
