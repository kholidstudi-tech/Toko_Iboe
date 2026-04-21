import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class MidtransPaymentScreen extends StatefulWidget {
  final String paymentUrl;
  final String orderId;

  const MidtransPaymentScreen({
    Key? key,
    required this.paymentUrl,
    required this.orderId,
  }) : super(key: key);

  @override
  State<MidtransPaymentScreen> createState() => _MidtransPaymentScreenState();
}

class _MidtransPaymentScreenState extends State<MidtransPaymentScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() {
              _isLoading = true;
            });
          },
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
            });
            // Anda bisa menambahkan logika di sini untuk mengecek URL redirect
            // Misalnya jika URL berisi '/success' atau 'transaction_status=settlement'
            if (url.contains('transaction_status=settlement') || url.contains('transaction_status=capture')) {
              // Pembayaran Berhasil (Bisa juga update Firestore di sini atau via Webhook Backend)
            }
          },
          onWebResourceError: (WebResourceError error) {
            debugPrint('WebView Error: ${error.description}');
          },
          onNavigationRequest: (NavigationRequest request) {
            // Jika Anda memiliki URL callback khusus di Midtrans (redirect URL)
            // Anda bisa mencegatnya di sini untuk langsung menutup WebView
            if (request.url.startsWith('https://domain-anda.com/finish')) {
              Navigator.pop(context, true); // true = sukses
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.paymentUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pembayaran Midtrans'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            // Tanyakan apakah yakin ingin membatalkan
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Batal Bayar?'),
                content: const Text('Apakah Anda yakin ingin membatalkan proses pembayaran ini?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Tidak'),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context); // Tutup dialog
                      Navigator.pop(context, false); // Tutup WebView, false = batal/gagal
                    },
                    child: const Text('Ya'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }
}
