import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/order_provider.dart';
import 'midtrans_payment_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _addressCtrl = TextEditingController();
  String _paymentMethod = 'COD (Bayar di Tempat)';
  bool _isLoading = false;
  bool _isLoadingLocation = false;
  Timer? _paymentStatusTimer;

  late final List<String> _payments;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().userModel;
    _addressCtrl.text = user?.address ?? '';

    final offlineOnly = !context.read<AuthProvider>().isFirebaseAvailable;
    _payments = offlineOnly
        ? ['COD (Bayar di Tempat)']
        : [
            'COD (Bayar di Tempat)',
            'E-Wallet, QRIS, & Transfer Bank',
          ];
    _paymentMethod = _payments.first;
  }

  @override
  void dispose() {
    _paymentStatusTimer?.cancel();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoadingLocation = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Layanan lokasi dinonaktifkan. Mohon hidupkan GPS.');
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Izin lokasi ditolak.');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Izin lokasi ditolak permanen, kita tidak bisa meminta izin.');
      }

      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.best);
      
      try {
        List<Placemark> placemarks = await placemarkFromCoordinates(
            position.latitude, position.longitude);

        if (placemarks.isNotEmpty) {
          Placemark place = placemarks.first;
          String address = '${place.street ?? ''}, ${place.subLocality ?? ''}, ${place.locality ?? ''}, ${place.subAdministrativeArea ?? ''}, ${place.administrativeArea ?? ''} ${place.postalCode ?? ''}'
              .replaceAll(RegExp(r',\s*,'), ',')
              .replaceAll(RegExp(r'^\s*,\s*|\s*,\s*$'), '')
              .trim();
          
          setState(() {
            _addressCtrl.text = address;
          });
        }
      } catch (e) {
        // Fallback jika geocoding gagal (biasanya terjadi di Flutter Web tanpa API Key)
        setState(() {
          _addressCtrl.text = 'Lat: ${position.latitude}, Lng: ${position.longitude} (Gagal memuat alamat detail)';
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lokasi akurat ditemukan, namun gagal menerjemahkan ke alamat teks.')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mendapat lokasi: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoadingLocation = false);
    }
  }

  Future<void> _placeOrder() async {
    if (_addressCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Alamat pengiriman tidak boleh kosong')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final auth = context.read<AuthProvider>();
      final cart = context.read<CartProvider>();
      final uid = auth.userId;
      if (uid == null || uid.isEmpty) {
        throw Exception('User tidak ditemukan. Silakan login terlebih dahulu.');
      }

      final order = {
        'userId': uid,
        'userName': auth.userModel?.name,
        'address': _addressCtrl.text.trim(),
        'paymentMethod': _paymentMethod,
        'items': cart.items.map((i) => i.toMap()).toList(),
        'totalPrice': cart.totalPrice,
        'status': _paymentMethod == 'E-Wallet, QRIS, & Transfer Bank' ? 'Menunggu Pembayaran' : 'Menunggu Konfirmasi',
        'createdAt': auth.isFirebaseAvailable ? FieldValue.serverTimestamp() : DateTime.now(),
      };

      // Simpan total harga di variabel sebelum keranjang dikosongkan
      final int amountToPay = cart.totalPrice.toInt();
      String orderId = 'ORD_${DateTime.now().millisecondsSinceEpoch}';

      if (!auth.isFirebaseAvailable) {
        context.read<OrderProvider>().addLocalOrder(
              orderId: orderId,
              userId: uid,
              totalPrice: amountToPay,
              paymentStatus: 'pending',
            );
        await cart.clearCart(uid);
        if (!mounted) return;
        _showSuccessDialog();
        return;
      }

      // (INFO) Jika menggunakan Backend XAMPP MySQL, pesanan akan dimasukkan ke database "orders"
      // pada saat Anda memanggil _getMidtransSnapData yang merujuk ke get_snap_token.php
      if (auth.isFirebaseAvailable) {
        final docRef = await FirebaseFirestore.instance.collection('orders').add(order);
        orderId = docRef.id;
      } else {
        debugPrint('Mode XAMPP: Menyiapkan order ID $orderId untuk dikirim ke Backend.');
      }
      
      // Keranjang dikosongkan di sini (sehingga cart.totalPrice menjadi 0)
      await cart.clearCart(uid);

      if (!mounted) return;
      
      if (_paymentMethod == 'E-Wallet, QRIS, & Transfer Bank') {
        final paymentData = await _getMidtransSnapData(
          orderId: orderId,
          totalPrice: amountToPay,
          userName: auth.userModel?.name ?? 'Guest',
          userEmail: auth.userModel?.email ?? 'guest@test.com',
          userId: auth.userId ?? '1', // Kirimkan ID user ke backend PHP
        );

        if (paymentData != null && mounted) {
          if (kIsWeb) {
            // Untuk Flutter Web, buka URL Snap di Tab Baru (External Browser)
            final Uri urlObj = Uri.parse(paymentData['redirect_url'] ?? '');
            if (await canLaunchUrl(urlObj)) {
              await launchUrl(urlObj, mode: LaunchMode.externalApplication);
              
              // Setelah membuka tab baru, tampilkan dialog "Menunggu Pembayaran"
              // dan mulai mengecek status transaksi ke Backend/Midtrans setiap 3 detik.
              _showWaitingPaymentDialog(orderId);
              
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Gagal membuka halaman pembayaran Midtrans')),
              );
            }
          } else {
            // Untuk Android/iOS, gunakan WebView Screen
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MidtransPaymentScreen(
                  paymentUrl: paymentData['redirect_url'] ?? '',
                  orderId: orderId,
                ),
              ),
            );
            
            if (result == true) {
              // Jika Anda mengubah URL success di Webview dan dikirim `true` jika kembali.
              _showSuccessDialog();
            } else {
              // Batal atau belum selesai
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Pembayaran belum selesai. Anda dapat melanjutkannya nanti di Pesanan Saya.')),
              );
              Navigator.pop(context); // Kembali ke cart atau home
            }
          }
        }
      } else {
        _showSuccessDialog();
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal membuat pesanan: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<Map<String, dynamic>?> _getMidtransSnapData({
    required String orderId,
    required int totalPrice,
    required String userName,
    required String userEmail,
    required String userId,
  }) async {
    try {
      String targetHost = '10.0.2.2';
      if (kIsWeb) {
        targetHost = 'localhost'; 
      }
      
      final url = Uri.parse('http://$targetHost/toko_iboe_backend/get_snap_token.php');
      
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'order_id': orderId,
          'total_harga': totalPrice,
          'nama_pelanggan': userName,
          'email': userEmail,
          'user_id': userId, 
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'error') {
           throw Exception(data['message'] ?? 'Gagal membuat token pembayaran');
        }
        return {
          'token': data['token'] ?? data['snap_token'],
          'redirect_url': data['redirect_url'],
        };
      } else {
        throw Exception('Gagal mendapatkan informasi pembayaran: HTTP ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      if (!mounted) return null;
      debugPrint('Error koneksi Midtrans: $e'); // Log tambahan untuk debugging console
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Terjadi kesalahan koneksi ke server pembayaran: $e'),
          duration: const Duration(seconds: 4),
        ),
      );
      return null;
    }
  }

  void _showWaitingPaymentDialog(String orderId) {
    showDialog(
      context: context,
      barrierDismissible: false, // Tidak bisa ditutup selain dari program atau tombol Batal
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: Color(0xFF2D6A4F)),
            const SizedBox(height: 24),
            const Text(
              'Menunggu Pembayaran',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1B1B1B)),
            ),
            const SizedBox(height: 8),
            Text(
              'Silakan selesaikan pembayaran Anda di tab penjelajah sebelah. Kami sedang memantau status pesanan $orderId Anda...',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              _paymentStatusTimer?.cancel();
              Navigator.pop(context); // Tutup dialog
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Anda dapat mengecek ulang status nanti di menu Pesanan Saya.')),
              );
              Navigator.pop(context); // Kembali ke cart
            },
            child: const Text('Batal/Tutup', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    // Mulai polling dengan Timer setiap 3 detik
    _paymentStatusTimer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      final statusResp = await _checkTransactionStatus(orderId);
      if (statusResp == 'settlement' || statusResp == 'capture') {
        timer.cancel(); // Hentikan timer jika sukses
        if (mounted) {
          Navigator.pop(context); // Tutup pop-up "Menunggu Pembayaran"
          _showSuccessDialog();   // Tampilkan pop-up "Berhasil"
        }
      } else if (statusResp == 'expire' || statusResp == 'cancel' || statusResp == 'deny') {
        timer.cancel(); // Hentikan timer jika gagal
        if (mounted) {
           Navigator.pop(context);
           ScaffoldMessenger.of(context).showSnackBar(
             SnackBar(content: Text('Pembayaran dibatalkan atau kedaluwarsa. Status: $statusResp')),
           );
        }
      }
    });
  }

  Future<String?> _checkTransactionStatus(String orderId) async {
    try {
      String targetHost = '10.0.2.2';
      if (kIsWeb) targetHost = 'localhost';
      
      final url = Uri.http(
        targetHost,
        '/toko_iboe_backend/check_status.php',
        {'order_id': orderId.trim()},
      );
      final response = await http.get(url);
      
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          return data['transaction_status'];
        }
      }
      return null;
    } catch (e) {
      debugPrint('Gagal cek status: $e');
      return null;
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: Color(0xFF2D6A4F),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded,
                  color: Colors.white, size: 40),
            ),
            const SizedBox(height: 16),
            const Text(
              'Pesanan Berhasil!',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1B1B1B)),
            ),
            const SizedBox(height: 8),
            Text(
              'Pesanan Anda sedang diproses. Terima kasih sudah belanja di TokoSembako!',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.of(context)
                  ..pop()
                  ..pop()
                  ..pop();
              },
              child: const Text('Kembali ke Beranda'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final currency =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      backgroundColor: const Color(0xFFF8F6F1),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1F4D45), Color(0xFF3C7A6E)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(28),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text('Checkout Cepat', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Konfirmasi alamat dan metode pembayaran sebelum pesanan dikirim.',
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800, height: 1.3),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Delivery address
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _sectionTitle('Alamat Pengiriman'),
                TextButton.icon(
                  onPressed: _isLoadingLocation ? null : _getCurrentLocation,
                  icon: _isLoadingLocation 
                    ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.my_location, size: 16),
                  label: const Text('Gunakan Lokasi Saat Ini', style: TextStyle(fontSize: 12)),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF2D6A4F),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _addressCtrl,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Masukkan alamat lengkap pengiriman...',
                filled: true,
                fillColor: Colors.white,
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Color(0xFF2D6A4F)),
                  borderRadius: BorderRadius.circular(12),
                ),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.all(16),
              ),
            ),
            const SizedBox(height: 24),

            // Payment method
            _sectionTitle('Metode Pembayaran'),
            const SizedBox(height: 10),
            ..._payments.map((method) => GestureDetector(
                  onTap: () => setState(() => _paymentMethod = method),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: _paymentMethod == method
                          ? const Color(0xFF2D6A4F).withOpacity(0.05)
                          : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _paymentMethod == method
                            ? const Color(0xFF2D6A4F)
                            : Colors.grey.shade200,
                        width: _paymentMethod == method ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _paymentMethod == method
                              ? Icons.radio_button_checked
                              : Icons.radio_button_off,
                          color: _paymentMethod == method
                              ? const Color(0xFF2D6A4F)
                              : Colors.grey,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Text(method,
                            style: TextStyle(
                                fontWeight: _paymentMethod == method
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                fontSize: 14,
                                color: _paymentMethod == method
                                    ? const Color(0xFF2D6A4F)
                                    : const Color(0xFF444444))),
                      ],
                    ),
                  ),
                )),
            const SizedBox(height: 24),

            // Order summary
            _sectionTitle('Ringkasan Pesanan'),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  ...cart.items.map((item) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${item.product.name} (x${item.quantity})',
                                style: const TextStyle(fontSize: 13),
                              ),
                            ),
                            Text(
                              currency.format(item.subtotal),
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      )),
                  Divider(color: Colors.grey.shade200),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Ongkos kirim',
                          style: TextStyle(
                              color: Colors.grey.shade600, fontSize: 13)),
                      const Text('GRATIS',
                          style: TextStyle(
                              color: Color(0xFFF4A261),
                              fontWeight: FontWeight.w700,
                              fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total',
                          style: TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 15)),
                      Text(
                        currency.format(cart.totalPrice),
                        style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            color: Color(0xFF2D6A4F)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading || cart.items.isEmpty ? null : _placeOrder,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : Text(cart.items.isEmpty ? 'Keranjang Kosong' : 'Buat Pesanan'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) => Text(
        text,
        style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1B1B1B)),
      );
}
