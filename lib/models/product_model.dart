class ProductModel {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final List<String> imageUrls; // Multiple images
  final String category;
  final double rating;
  final int stock;
  final String unit; // kg, liter, pcs, dll

  ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    this.imageUrls = const [],
    required this.category,
    required this.rating,
    required this.stock,
    required this.unit,
  });

  String get localImageUrl {
    if (!imageUrl.startsWith('http')) return imageUrl;

    final map = {
      'Beras Premium': 'assets/images/products/beras_premium.jpg',
      'Tepung Terigu Segitiga': 'assets/images/products/tepung_terigu_segitiga.jpg',
      'Minyak Goreng Tropical': 'assets/images/products/minyak_goreng_tropical.jpg',
      'Gula Pasir Gulaku': 'assets/images/products/gula_pasir_gulaku.png',
      'Garam Dapur Cap Kapal': 'assets/images/products/garam_dapur_cap_kapal.jpg',
      'Kecap Manis Bango': 'assets/images/products/kecap_manis_bango.jpg',
      'Mie Instan Indomie Goreng': 'assets/images/products/mie_instan_indomie_goreng.png',
      'Mie Instan Sedap Kuah Kare': 'assets/images/products/mie_instan_sedap_kuah_kare.jpg',
      'Minyak Rambut': 'assets/images/products/minyak_rambut.jpg',
      'Susu UHT Ultra Milk': 'assets/images/products/susu_uht_ultra_milk.jpg',
      'Biskuit Roma Kelapa': 'assets/images/products/biskuit_roma_kelapa.jpg',
      'Teh Kotak': 'assets/images/products/teh_kotak.jpg',
      'Air Mineral': 'assets/images/products/air_mineral.jpg',
      'Coca Cola': 'assets/images/products/coca_cola.jpg',
      'Sprite': 'assets/images/products/sprite.jpg',
      'Royco': 'assets/images/products/royco.jpg',
      'Ketumbar Bubuk': 'assets/images/products/ketumbar.jpg',
      'Bawang Putih Bubuk': 'assets/images/products/bawang_putih_bubuk.jpg',
      'Bumbu Marinasi Ikan': 'assets/images/products/marinasi_ikan.jpg',
      'Bumbu Marinasi Ayam': 'assets/images/products/marinasi_ayam.jpg',
      'Bumbu Instan Nasi Goreng': 'assets/images/products/bumbu_nasi_goreng.jpg',
      'Saos Tiram': 'assets/images/products/saos_tiram.jpg',
      'Gula': 'assets/images/products/gula.jpg',
      'Kecap Asin': 'assets/images/products/kecap_asin.jpg',
      'Saos Pedas': 'assets/images/products/saos_pedas.jpg',
      'Saos Tomat': 'assets/images/products/saos_tomat.jpg',
    };

    return map[name] ?? imageUrl;
  }

  factory ProductModel.fromMap(Map<String, dynamic> map, String id) {
    final imageUrl = map['imageUrl'] ?? '';
    final imageUrlsList = List<String>.from(map['imageUrls'] ?? []);
    
    // Jika imageUrls kosong tapi imageUrl ada, gunakan imageUrl
    if (imageUrlsList.isEmpty && imageUrl.isNotEmpty) {
      imageUrlsList.add(imageUrl);
    }

    return ProductModel(
      id: id,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] as num).toDouble(),
      imageUrl: imageUrl,
      imageUrls: imageUrlsList,
      category: map['category'] ?? '',
      rating: (map['rating'] as num).toDouble(),
      stock: map['stock'] ?? 0,
      unit: map['unit'] ?? 'pcs',
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'description': description,
        'price': price,
        'imageUrl': imageUrl,
        'imageUrls': imageUrls,
        'category': category,
        'rating': rating,
        'stock': stock,
        'unit': unit,
      };
}
