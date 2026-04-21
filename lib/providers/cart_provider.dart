import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';

class CartProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool useFirebase;

  List<CartItemModel> _items = [];
  List<CartItemModel> get items => _items;

  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);
  double get totalPrice => _items.fold(0.0, (sum, item) => sum + item.subtotal);

  CartProvider({this.useFirebase = true});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  CollectionReference _cartRef(String uid) {
    if (!useFirebase) {
      throw StateError('Firestore disabled; gunakan mode lokal untuk cart');
    }
    if (uid.isEmpty) {
      throw ArgumentError('UID tidak boleh kosong untuk operasi keranjang.');
    }
    return _firestore.collection('users').doc(uid).collection('cart');
  }

  Future<void> fetchCart(String uid) async {
    if (!useFirebase || uid.isEmpty || uid.startsWith('mock_uid')) {
      debugPrint('fetchCart: mode lokal / tidak menggunakan Firebase');
      _items = _items; // maintain existing local cart
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await _cartRef(uid).get();
      _items = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        final product = ProductModel(
          id: data['productId'],
          name: data['productName'],
          description: '',
          price: (data['price'] as num).toDouble(),
          imageUrl: data['productImage'],
          category: '',
          rating: 0,
          stock: 0,
          unit: data['unit'] ?? 'pcs',
        );
        return CartItemModel.fromMap(data, doc.id, product);
      }).toList();
    } catch (e) {
      debugPrint('Error fetching cart: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addToCart(String uid, ProductModel product) async {
    if (!useFirebase || uid.isEmpty || uid.startsWith('mock_uid')) {
      debugPrint('addToCart: UID kosong atau mode lokal');
      final existing = _items.firstWhere(
        (i) => i.product.id == product.id,
        orElse: () => CartItemModel(id: '', product: product, quantity: 0),
      );
      if (existing.id.isEmpty) {
        _items.add(CartItemModel(id: DateTime.now().millisecondsSinceEpoch.toString(), product: product, quantity: 1));
      } else {
        existing.quantity += 1;
      }
      notifyListeners();
      return;
    }

    final existing = _items.firstWhere(
      (i) => i.product.id == product.id,
      orElse: () => CartItemModel(id: '', product: product, quantity: 0),
    );

    if (existing.id.isEmpty) {
      if (!useFirebase || uid.isEmpty || uid.startsWith('mock_uid')) {
        _items.add(CartItemModel(id: DateTime.now().millisecondsSinceEpoch.toString(), product: product, quantity: 1));
      } else {
        final ref = await _cartRef(uid).add({
          'productId': product.id,
          'productName': product.name,
          'productImage': product.imageUrl,
          'price': product.price,
          'unit': product.unit,
          'quantity': 1,
        });
        _items.add(CartItemModel(id: ref.id, product: product, quantity: 1));
      }
    } else {
      final newQty = existing.quantity + 1;
      if (!useFirebase || uid.isEmpty || uid.startsWith('mock_uid')) {
        existing.quantity = newQty;
      } else {
        await _cartRef(uid).doc(existing.id).update({'quantity': newQty});
        existing.quantity = newQty;
      }
    }
    notifyListeners();
  }

  Future<void> updateQuantity(String uid, CartItemModel item, int qty) async {
    if (qty <= 0) {
      await removeItem(uid, item);
      return;
    }

    if (!useFirebase || uid.isEmpty || uid.startsWith('mock_uid')) {
      item.quantity = qty;
      notifyListeners();
      return;
    }

    await _cartRef(uid).doc(item.id).update({'quantity': qty});
    item.quantity = qty;
    notifyListeners();
  }

  Future<void> removeItem(String uid, CartItemModel item) async {
    if (!useFirebase || uid.isEmpty || uid.startsWith('mock_uid')) {
      _items.removeWhere((i) => i.id == item.id);
      notifyListeners();
      return;
    }

    await _cartRef(uid).doc(item.id).delete();
    _items.removeWhere((i) => i.id == item.id);
    notifyListeners();
  }

  Future<void> clearCart(String uid) async {
    if (useFirebase && uid.isNotEmpty && !uid.startsWith('mock_uid')) {
      final batch = _firestore.batch();
      for (final item in _items) {
        batch.delete(_cartRef(uid).doc(item.id));
      }
      await batch.commit();
    }
    _items.clear();
    notifyListeners();
  }

  void resetCart() {
    _items = [];
    notifyListeners();
  }
}
