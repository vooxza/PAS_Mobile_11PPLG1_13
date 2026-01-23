import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PaymentPage extends StatefulWidget {
  final String snapUrl;
  final String orderId;
  final double amount;

  const PaymentPage({
    required this.snapUrl,
    required this.orderId,
    required this.amount,
    super.key,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  late final WebViewController _controller;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white) // Putih agar tidak kedap-kedip
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            if (mounted) setState(() => isLoading = true);
          },
          onPageFinished: (url) {
            if (mounted) setState(() => isLoading = false);
            
            // Logika deteksi sukses Midtrans
            if (url.contains('pdf_status=true') || 
                url.contains('status_code=200') || 
                url.contains('/finish')) {
              Get.back();
              Get.snackbar("Sukses", "Pembayaran sedang diproses / Berhasil!");
            }
          },
          onWebResourceError: (error) {
            print("WebView Error: ${error.description}");
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.snapUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Pembayaran ${widget.orderId}"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (isLoading)
            const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 10),
                  Text("Menyiapkan Halaman Pembayaran..."),
                ],
              ),
            ),
        ],
      ),
    );
  }
}