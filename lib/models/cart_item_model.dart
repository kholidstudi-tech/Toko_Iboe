import 'product_model.dart';

class CartItemModel {
  final String id;
  final ProductModel product;
  int quantity;

  CartItemModel({
    required this.id,
    required this.product,
    required this.quantity,
  });

  double get subtotal => product.price * quantity;

  Map<String, dynamic> toMap() => {
        'productId': product.id,
        'productName': product.name,
        'productImage': product.imageUrl,
        'price': product.price,
        'unit': product.unit,
        'quantity': quantity,
      };

  factory CartItemModel.fromMap(Map<String, dynamic> map, String id, ProductModel product) {
    return CartItemModel(
      id: id,
      product: product,
      quantity: map['quantity'] ?? 1,
    );
  }
}
