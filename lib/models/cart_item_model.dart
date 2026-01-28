import 'dart:convert';
import 'product_model.dart';
import 'package:product_app/models/cart_item_model.dart';

class CartItem {
  final Product product;
  int qty;

  CartItem({required this.product, required this.qty});

  Map<String, dynamic> toJson() => {
    "product": product.toJson(),
    "qty": qty,
  };

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      product: Product.fromJson(json["product"]),
      qty: json["qty"],
    );
  }
}

// ✅ Convert list CartItem <-> json
List<CartItem> cartItemFromJson(String str) =>
    List<CartItem>.from(json.decode(str).map((x) => CartItem.fromJson(x)));

String cartItemToJson(List<CartItem> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));
