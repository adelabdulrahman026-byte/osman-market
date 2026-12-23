import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../core/config.dart';
import '../core/l10n.dart';
import '../core/theme.dart';

/// PayMob's hosted checkout page, opened inside the app.
///
/// The page belongs to PayMob: the card number is typed there and never
/// reaches this app or its server. When PayMob is done it sends the browser to
/// our payment-return URL; seeing that navigation is the signal to close this
/// screen, and the caller then waits for PayMob's webhook to mark the order
/// paid. Closing the screen early is allowed: the order simply stays unpaid and
/// the customer can pay again from the order screen.
class PaymentCheckoutPage extends StatefulWidget {
  const PaymentCheckoutPage({super.key, required this.checkoutUrl});

  final String checkoutUrl;

  @override
  State<PaymentCheckoutPage> createState() => _PaymentCheckoutPageState();
}

class _PaymentCheckoutPageState extends State<PaymentCheckoutPage> {
  late final WebViewController _controller;
  bool _loading = true;
  bool _finished = false;

  String get _returnPrefix => AppConfig.paymentReturnUrl;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: _onUrl,
          onPageFinished: (url) {
            _onUrl(url);
            if (mounted && _loading) setState(() => _loading = false);
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.checkoutUrl));
  }

  /// PayMob's return page means the payment attempt is over, whatever its
  /// result: close and let the caller read the order from the server.
  void _onUrl(String url) {
    if (_finished || !url.startsWith(_returnPrefix)) return;
    _finished = true;
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: Text(
          tr('pay.cardTitle'),
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w900,
            color: kInk,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: kInk),
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_loading)
            const Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: LinearProgressIndicator(minHeight: 2, color: kMint),
            ),
        ],
      ),
    );
  }
}
