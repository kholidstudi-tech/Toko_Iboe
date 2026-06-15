import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/order_provider.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  bool _isLoading = true;
  List<dynamic> _orders = [];

  @override
  void initState() {
    super.initState();
    _fetchHistory();
  }

  Future<void> _fetchHistory() async {
    final auth = context.read<AuthProvider>();
    final userId = auth.userId ?? '1'; // Default ke '1' untuk user demo jika belum login

    final localOrders = context.read<OrderProvider>().ordersForUser(userId);
    setState(() {
      _orders = localOrders;
      _isLoading = false;
    });
  }

  Color _getStatusColor(String status) {
    if (status.toLowerCase() == 'sukses') return Colors.green;
    if (status.toLowerCase() == 'gagal') return Colors.red;
    return Colors.orange; // Untuk status 'pending'
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Pesanan'),
      ),
      backgroundColor: const Color(0xFFF8F6F1),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF1F4D45)))
          : _orders.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(28),
                          ),
                          child: Icon(Icons.history_edu, size: 44, color: Colors.grey.shade300),
                        ),
                        const SizedBox(height: 16),
                        const Text('Belum ada pesanan', style: TextStyle(fontSize: 18, color: Color(0xFF111111), fontWeight: FontWeight.w800)),
                        const SizedBox(height: 8),
                        Text('Riwayat pesanan yang berhasil dibuat akan muncul di sini.', textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: Colors.grey.shade600, height: 1.5)),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  itemCount: _orders.length,
                  itemBuilder: (context, index) {
                    final order = _orders[index];
                    final status = order['payment_status'] ?? 'pending';
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Order ${order['order_id']}',
                                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: _getStatusColor(status).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  status.toUpperCase(),
                                  style: TextStyle(
                                    color: _getStatusColor(status),
                                    fontWeight: FontWeight.w800,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text('Tanggal: ${order['created_at']}', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                          const SizedBox(height: 6),
                          Text(
                            'Total: Rp ${double.parse(order['total_price'].toString()).toInt()}',
                            style: const TextStyle(color: Color(0xFF1F4D45), fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}