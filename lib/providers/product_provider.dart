import 'package:flutter/material.dart';
import '../models/product_model.dart';
class ProductProvider extends ChangeNotifier {
  List<ProductModel> _products = [];
  List<ProductModel> get products => _products;
  List<ProductModel> _filtered = [];
  List<ProductModel> get filtered => _filtered;
  String _selectedCategory = 'Semua';
  String get selectedCategory => _selectedCategory;
  String _searchQuery = '';
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  final List<String> categories = [
    'Semua', 'Beras & Tepung', 'Minyak & Gula', 'Bumbu & Rempah',
    'Mie & Pasta', 'Minuman', 'Snack', 'Produk Susu', 'Lainnya'
  ];
  Future<void> fetchProducts() async {
    _isLoading = true;
    notifyListeners();
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      final List<Map<String, dynamic>> sembako = [
        {
          'id': 'p1',
          'name': 'Beras Premium',
          'description': 'Beras putih pulen kualitas premium.',
          'price': 65000.0,
          'imageUrl': 'assets/images/products/beras_premium.jpg',
          'category': 'Beras & Tepung',
          'rating': 4.8,
          'stock': 100,
          'unit': '5 kg',
        },
        {
          'id': 'p2',
          'name': 'Tepung Terigu Segitiga',
          'description': 'Tepung terigu protein sedang.',
          'price': 14000.0,
          'imageUrl': 'assets/images/products/tepung_terigu_segitiga.jpg',
          'category': 'Beras & Tepung',
          'rating': 4.6,
          'stock': 80,
          'unit': '1 kg',
        },
        {
          'id': 'p3',
          'name': 'Minyak Goreng Tropical',
          'description': 'Minyak goreng sawit jernih.',
          'price': 28000.0,
          'imageUrl': 'assets/images/products/minyak_goreng_tropical.jpg',
          'category': 'Minyak & Gula',
          'rating': 4.5,
          'stock': 60,
          'unit': '2 liter',
        },
        {
          'id': 'p4',
          'name': 'Gula Pasir Gulaku',
          'description': 'Gula pasir putih bersih.',
          'price': 16000.0,
          'imageUrl': 'assets/images/products/gula_pasir_gulaku.png',
          'category': 'Minyak & Gula',
          'rating': 4.7,
          'stock': 90,
          'unit': '1 kg',
        },
        {
          'id': 'p5',
          'name': 'Garam Dapur Cap Kapal',
          'description': 'Garam beryodium halus.',
          'price': 4000.0,
          'imageUrl': 'assets/images/products/garam_dapur_cap_kapal.jpg',
          'category': 'Bumbu & Rempah',
          'rating': 4.4,
          'stock': 150,
          'unit': '250 g',
        },
        {
          'id': 'p6',
          'name': 'Kecap Manis Bango',
          'description': 'Kecap manis kental gurih.',
          'price': 18500.0,
          'imageUrl': 'assets/images/products/kecap_manis_bango.jpg',
          'category': 'Bumbu & Rempah',
          'rating': 4.9,
          'stock': 70,
          'unit': '525 ml',
        },
        {
          'id': 'p7',
          'name': 'Mie Instan Indomie Goreng',
          'description': 'Mie goreng instan populer.',
          'price': 3500.0,
          'imageUrl': 'assets/images/products/mie_instan_indomie_goreng.png',
          'category': 'Mie & Pasta',
          'rating': 4.9,
          'stock': 200,
          'unit': '1 bungkus',
        },
        {
          'id': 'p8',
          'name': 'Mie Instan Sedap Kuah Kare',
          'description': 'Mie kuah instan rasa kare.',
          'price': 3000.0,
          'imageUrl': 'assets/images/products/mie_instan_sedap_kuah_kare.jpg',
          'category': 'Mie & Pasta',
          'rating': 4.5,
          'stock': 85,
          'unit': '1 bungkus',
        },
        {
          'id': 'p9',
          'name': 'Minyak Rambut',
          'description': 'Minyak rambut pria.',
          'price': 15000.0,
          'imageUrl': 'assets/images/products/minyak_rambut.jpg',
          'category': 'Lainnya',
          'rating': 4.7,
          'stock': 120,
          'unit': '100 ml',
        },
        {
          'id': 'p10',
          'name': 'Susu UHT Ultra Milk',
          'description': 'Susu UHT full cream.',
          'price': 17500.0,
          'imageUrl': 'assets/images/products/susu_uht_ultra_milk.jpg',
          'category': 'Produk Susu',
          'rating': 4.8,
          'stock': 65,
          'unit': '1 liter',
        },
        {
          'id': 'p11',
          'name': 'Biskuit Roma Kelapa',
          'description': 'Biskuit renyah kelapa.',
          'price': 8500.0,
          'imageUrl': 'assets/images/products/biskuit_roma_kelapa.jpg',
          'category': 'Snack',
          'rating': 4.5,
          'stock': 110,
          'unit': '300 g',
        },
        {
          'id': 'p12',
          'name': 'Teh Kotak',
          'description': 'Minuman teh original.',
          'price': 4500.0,
          'imageUrl': 'assets/images/products/teh_kotak.png',
          'category': 'Minuman',
          'rating': 4.8,
          'stock': 150,
          'unit': '300 ml',
        },
        {
          'id': 'p13',
          'name': 'Air Mineral',
          'description': 'Air mineral pegunungan murni.',
          'price': 3500.0,
          'imageUrl': 'assets/images/products/air_mineral.jpg',
          'category': 'Minuman',
          'rating': 4.9,
          'stock': 200,
          'unit': '600 ml',
        },
        {
          'id': 'p14',
          'name': 'Coca Cola',
          'description': 'Minuman bersoda rasa kola.',
          'price': 6000.0,
          'imageUrl': 'assets/images/products/coca_cola.jpg',
          'category': 'Minuman',
          'rating': 4.7,
          'stock': 100,
          'unit': '390 ml',
        },
        {
          'id': 'p15',
          'name': 'Sprite',
          'description': 'Minuman soda rasa lemon.',
          'price': 6000.0,
          'imageUrl': 'assets/images/products/sprite.jpg',
          'category': 'Minuman',
          'rating': 4.7,
          'stock': 100,
          'unit': '390 ml',
        },
        {
          'id': 'p16',
          'name': 'Royco Ayam',
          'description': 'Bumbu kaldu rasa masakan Nusantara.',
          'price': 5000.0,
          'imageUrl': 'assets/images/products/royco_ayam.jpg',
          'category': 'Bumbu & Rempah',
          'rating': 4.8,
          'stock': 120,
          'unit': '1 renceng',
        },
        {
          'id': 'p17',
          'name': 'Ketumbar Bubuk',
          'description': 'Ketumbar bubuk murni untuk bumbu.',
          'price': 2500.0,
          'imageUrl': 'assets/images/products/ketumbar.jpg',
          'category': 'Bumbu & Rempah',
          'rating': 4.5,
          'stock': 80,
          'unit': '1 sachet',
        },
        {
          'id': 'p18',
          'name': 'Bawang Putih Bubuk',
          'description': 'Bawang putih bubuk praktis.',
          'price': 3000.0,
          'imageUrl': 'assets/images/products/bawang_putih_bubuk.jpg',
          'category': 'Bumbu & Rempah',
          'rating': 4.7,
          'stock': 90,
          'unit': '1 sachet',
        },
        {
          'id': 'p19',
          'name': 'Bumbu Marinasi Ikan',
          'description': 'Bumbu racik ikan goreng gurih.',
          'price': 2000.0,
          'imageUrl': 'assets/images/products/marinasi_ikan.jpg',
          'category': 'Bumbu & Rempah',
          'rating': 4.6,
          'stock': 150,
          'unit': '1 sachet',
        },
        {
          'id': 'p20',
          'name': 'Bumbu Marinasi Ayam',
          'description': 'Bumbu racik ayam goreng instan.',
          'price': 2000.0,
          'imageUrl': 'assets/images/products/marinasi_ayam.jpg',
          'category': 'Bumbu & Rempah',
          'rating': 4.8,
          'stock': 140,
          'unit': '1 sachet',
        },
        {
          'id': 'p21',
          'name': 'Bumbu Instan Nasi Goreng',
          'description': 'Bumbu praktis nasi goreng lezat.',
          'price': 2500.0,
          'imageUrl': 'assets/images/products/bumbu_nasi_goreng.jpg',
          'category': 'Bumbu & Rempah',
          'rating': 4.9,
          'stock': 200,
          'unit': '1 sachet',
        },
        {
          'id': 'p22',
          'name': 'Saos Tiram',
          'description': 'Saos tiram untuk aneka tumisan.',
          'price': 15000.0,
          'imageUrl': 'assets/images/products/saos_tiram.jpg',
          'category': 'Bumbu & Rempah',
          'rating': 4.7,
          'stock': 60,
          'unit': '135 ml',
        },
        {
          'id': 'p24',
          'name': 'Kecap Asin',
          'description': 'Kecap asin gurih serbaguna.',
          'price': 8000.0,
          'imageUrl': 'assets/images/products/kecap_asin.jpg',
          'category': 'Bumbu & Rempah',
          'rating': 4.5,
          'stock': 50,
          'unit': '135 ml',
        },
        {
          'id': 'p25',
          'name': 'Saos Pedas',
          'description': 'Saus sambal pedas.',
          'price': 6500.0,
          'imageUrl': 'assets/images/products/saos_pedas.jpg',
          'category': 'Bumbu & Rempah',
          'rating': 4.8,
          'stock': 120,
          'unit': '135 ml',
        },
        {
          'id': 'p26',
          'name': 'Saos Tomat',
          'description': 'Saus tomat manis segar.',
          'price': 6500.0,
          'imageUrl': 'assets/images/products/saos_tomat.jpg',
          'category': 'Bumbu & Rempah',
          'rating': 4.7,
          'stock': 110,
          'unit': '135 ml',
        }
      ];
      _products = sembako.map((e) => ProductModel.fromMap(e, e['id'] as String)).toList();
      _applyFilter();
    } catch (e) {
      debugPrint('Error fetching local products: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  void setCategory(String category) {
    _selectedCategory = category;
    _applyFilter();
    notifyListeners();
  }
  void search(String query) {
    _searchQuery = query.toLowerCase();
    _applyFilter();
    notifyListeners();
  }
  void _applyFilter() {
    List<ProductModel> result = List.from(_products);
    if (_selectedCategory != 'Semua') {
      result = result.where((p) => p.category == _selectedCategory).toList();
    }
    if (_searchQuery.isNotEmpty) {
      result = result
          .where((p) =>
              p.name.toLowerCase().contains(_searchQuery) ||
              p.category.toLowerCase().contains(_searchQuery))
          .toList();
    }
    _filtered = result;
  }
}
