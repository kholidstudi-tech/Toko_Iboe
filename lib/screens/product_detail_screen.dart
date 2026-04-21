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
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: Colors.white,
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 6)
                  ],
                ),
                child: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: product.localImageUrl.startsWith('http')
                  ? CachedNetworkImage(
                      imageUrl: product.localImageUrl,
                      fit: BoxFit.cover,
                      placeholder: (_, __) =>
                          Container(color: const Color(0xFFEEEEE8)),
                      errorWidget: (_, __, ___) => Container(
                        color: const Color(0xFFEEEEE8),
                        child: const Icon(Icons.image_not_supported,
                            color: Colors.grey),
                      ),
                    )
                  : Image.asset(
                      product.localImageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: const Color(0xFFEEEEE8),
                        child: const Icon(Icons.image_not_supported,
                            color: Colors.grey),
                      ),
                    ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2D6A4F).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      product.category,
                      style: const TextStyle(
                          color: Color(0xFF2D6A4F),
                          fontSize: 12,
                          fontWeight: FontWeight.w500),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Name
                  Text(
                    product.name,
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1B1B1B)),
                  ),
                  const SizedBox(height: 8),

                  // Rating & Stock
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, color: Color(0xFFF4A261), size: 18),
                      const SizedBox(width: 4),
                      Text(product.rating.toString(),
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      const SizedBox(width: 12),
                      Container(width: 1, height: 14, color: Colors.grey.shade300),
                      const SizedBox(width: 12),
                      Icon(Icons.inventory_2_outlined, size: 16, color: Colors.grey.shade500),
                      const SizedBox(width: 4),
                      Text('Stok: ${product.stock}',
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                      const SizedBox(width: 12),
                      Container(width: 1, height: 14, color: Colors.grey.shade300),
                      const SizedBox(width: 12),
                      Icon(Icons.straighten, size: 16, color: Colors.grey.shade500),
                      const SizedBox(width: 4),
                      Text(product.unit,
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Price
                  Text(
                    currency.format(product.price),
                    style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF2D6A4F)),
                  ),
                  Text(
                    'per ${product.unit}',
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                  ),
                  const SizedBox(height: 24),

                  // Divider
                  Divider(color: Colors.grey.shade200),
                  const SizedBox(height: 16),

                  // Description
                  const Text(
                    'Deskripsi Produk',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1B1B1B)),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    product.description,
                    style: TextStyle(
                        height: 1.6, color: Colors.grey.shade700, fontSize: 14),
                  ),
                  const SizedBox(height: 32),

                  // Add to cart button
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
                                backgroundColor: const Color(0xFF2D6A4F),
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
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF2D6A4F),
                        side: const BorderSide(color: Color(0xFF2D6A4F)),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Beli Sekarang',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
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
