import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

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
  bool _opened = false;

  @override
  void initState() {
    super.initState();
    // Try to open the payment URL in a new tab when this screen is pushed.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!_opened) {
        final uri = Uri.tryParse(widget.paymentUrl);
        if (uri != null) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
          setState(() => _opened = true);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pembayaran Midtrans'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Halaman pembayaran dibuka di tab baru.'),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () async {
                  final uri = Uri.tryParse(widget.paymentUrl);
                  if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication);
                },
                child: const Text('Buka Ulang Halaman Pembayaran'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.pop(context, null),
                child: const Text('Kembali'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
