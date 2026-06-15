import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../models/product_model.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import 'cart_screen.dart';

class ProductDetailScreen extends StatelessWidget {
  final ProductModel product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final currency = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F1),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 360,
            pinned: true,
            backgroundColor: const Color(0xFFF8F6F1),
            leading: const SizedBox.shrink(),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  product.localImageUrl.startsWith('http')
                      ? CachedNetworkImage(
                          imageUrl: product.localImageUrl,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => Container(color: const Color(0xFFF0ECE5)),
                          errorWidget: (_, __, ___) => Container(
                            color: const Color(0xFFF0ECE5),
                            child: const Icon(Icons.image_not_supported, color: Colors.grey),
                          ),
                        )
                      : Image.asset(
                          product.localImageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            color: const Color(0xFFF0ECE5),
                            child: const Icon(Icons.image_not_supported, color: Colors.grey),
                          ),
                        ),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [Color(0xCC000000), Colors.transparent],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 16,
                    left: 16,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.92),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                      ),
                    ),
                  ),
                  if (product.imageUrls.length > 1)
                    Positioned(
                      top: 16,
                      right: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.collections_outlined, color: Colors.white, size: 14),
                            const SizedBox(width: 4),
                            Text('${product.imageUrls.length}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1F4D45).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      product.category,
                      style: const TextStyle(
                          color: Color(0xFF1F4D45),
                          fontSize: 12,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    product.name,
                    style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                        color: Color(0xFF111111)),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, color: Color(0xFFE76F51), size: 18),
                      const SizedBox(width: 4),
                      Text(product.rating.toString(),
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                      const SizedBox(width: 12),
                      Container(width: 1, height: 14, color: Colors.grey.shade300),
                      const SizedBox(width: 12),
                      Icon(Icons.inventory_2_outlined, size: 16, color: Colors.grey.shade600),
                      const SizedBox(width: 4),
                      Text('Stok ${product.stock}',
                          style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
                      const SizedBox(width: 12),
                      Container(width: 1, height: 14, color: Colors.grey.shade300),
                      const SizedBox(width: 12),
                      Icon(Icons.straighten, size: 16, color: Colors.grey.shade600),
                      const SizedBox(width: 4),
                      Text(product.unit,
                          style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    currency.format(product.price),
                    style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1F4D45)),
                  ),
                  Text(
                    'per ${product.unit}',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Deskripsi Produk',
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF111111)),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          product.description,
                          style: TextStyle(
                              height: 1.6, color: Colors.grey.shade700, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: product.stock == 0
                          ? null
                          : () async {
                              final uid = auth.userId;
                              if (uid == null || uid.isEmpty) {
                                Fluttertoast.showToast(
                                  msg: 'Silakan login untuk menambah ke keranjang',
                                  backgroundColor: Colors.redAccent,
                                  textColor: Colors.white,
                                );
                                return;
                              }
                              await context.read<CartProvider>().addToCart(uid, product);
                              Fluttertoast.showToast(
                                msg: '${product.name} ditambahkan ke keranjang',
                                backgroundColor: const Color(0xFF1F4D45),
                                textColor: Colors.white,
                              );
                            },
                      icon: const Icon(Icons.shopping_cart_outlined),
                      label: Text(product.stock == 0 ? 'Stok Habis' : 'Tambah ke Keranjang'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: product.stock == 0
                          ? null
                          : () async {
                              final uid = auth.userId;
                              if (uid == null || uid.isEmpty) {
                                Fluttertoast.showToast(
                                  msg: 'Silakan login untuk menambah ke keranjang',
                                  backgroundColor: Colors.redAccent,
                                  textColor: Colors.white,
                                );
                                return;
                              }
                              await context.read<CartProvider>().addToCart(uid, product);
                              if (!context.mounted) return;
                              Navigator.push(context,
                                  MaterialPageRoute(builder: (_) => const CartScreen()));
                            },
                      child: const Text('Beli Sekarang'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
