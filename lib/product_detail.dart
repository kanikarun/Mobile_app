import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:product_app/models/product_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/cart_item_model.dart';
import 'services/cart_page.dart';

class ProductDetail extends StatefulWidget {
  static const String routeName = '/detail';

  const ProductDetail({super.key});

  @override
  State<ProductDetail> createState() => _ProductDetailState();
}

class _ProductDetailState extends State<ProductDetail> {
  late Product product;
  late List<Product> products;

  bool isFavorite = false;
  bool isInCart = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final args =
    ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;

    product = args['product'];
    products = args['products'];

    _loadStatus(); //  check favorite + cart status
  }

  Future<void> _loadStatus() async {
    final prefs = await SharedPreferences.getInstance();

    //  load favorite
    final favData = prefs.getString("listFavorite");
    if (favData != null && favData.isNotEmpty) {
      List<Product> favList = productFromJson(favData);
      isFavorite = favList.any((p) => p.id == product.id);
    } else {
      isFavorite = false;
    }

    //  load cart
    final cartData = prefs.getString("listCart");
    if (cartData != null && cartData.isNotEmpty) {
      List<CartItem> cartList = cartItemFromJson(cartData);
      isInCart = cartList.any((c) => c.product.id == product.id);
    } else {
      isInCart = false;
    }

    if (!mounted) return;
    setState(() {});
  }

  //  Toggle Favorite (Save to SharedPreferences)
  Future<void> _toggleFavorite() async {
    final prefs = await SharedPreferences.getInstance();

    List<Product> favList = [];
    final favData = prefs.getString("listFavorite");

    if (favData != null && favData.isNotEmpty) {
      favList = productFromJson(favData);
    }

    final index = favList.indexWhere((p) => p.id == product.id);

    if (index >= 0) {
      favList.removeAt(index);
      isFavorite = false;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Removed from Favorite")),
      );
    } else {
      favList.add(product);
      isFavorite = true;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Added to Favorite")),
      );
    }

    await prefs.setString("listFavorite", jsonEncode(favList));
    setState(() {});
  }

  //  Toggle Cart (Add/Remove)
  Future<void> _toggleCart() async {
    final prefs = await SharedPreferences.getInstance();

    List<CartItem> cartList = [];
    final cartData = prefs.getString("listCart");

    if (cartData != null && cartData.isNotEmpty) {
      cartList = cartItemFromJson(cartData);
    }

    final index = cartList.indexWhere((c) => c.product.id == product.id);

    if (index >= 0) {
      cartList.removeAt(index);
      isInCart = false;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Removed from Cart")),
      );
    } else {
      cartList.add(CartItem(product: product, qty: 1));
      isInCart = true;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Added to Cart")),
      );
    }

    await prefs.setString("listCart", cartItemToJson(cartList));
    setState(() {});
  }

  //  Buy Now (Add to cart if not exists, then go CartPage)
  Future<void> _buyNow() async {
    final prefs = await SharedPreferences.getInstance();

    List<CartItem> cartList = [];
    final cartData = prefs.getString("listCart");

    if (cartData != null && cartData.isNotEmpty) {
      cartList = cartItemFromJson(cartData);
    }

    final index = cartList.indexWhere((c) => c.product.id == product.id);

    if (index >= 0) {
      cartList[index].qty += 1; //  increase qty
    } else {
      cartList.add(CartItem(product: product, qty: 1));
    }

    await prefs.setString("listCart", cartItemToJson(cartList));

    if (!mounted) return;

    Navigator.pushNamed(context, CartPage.routeName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.cyan.shade50,
      appBar: AppBar(
        backgroundColor: Colors.cyan,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          product.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red : Colors.white,
            ),
            onPressed: _toggleFavorite,
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// IMAGE
            Container(
              color: Colors.white,
              child: Image.network(
                product.image,
                width: double.infinity,
                height: 350,
                fit: BoxFit.contain,
              ),
            ),

            /// CONTENT
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// TITLE
                  Text(
                    product.title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.cyan,
                    ),
                  ),

                  const SizedBox(height: 10),

                  /// PRICE
                  Text(
                    "\$ ${product.price}",
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// DESCRIPTION
                  const Text(
                    "Description",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.cyan,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(product.description),

                  const SizedBox(height: 25),

                  /// BUTTONS
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _toggleCart,
                          icon: Icon(
                            isInCart
                                ? Icons.shopping_cart
                                : Icons.shopping_cart_outlined,
                          ),
                          label: Text(isInCart ? "Remove Cart" : "Add to Cart"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.cyan,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _buyNow,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            "Buy Now",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),
                  const Divider(color: Colors.cyan),

                  /// RELATED PRODUCTS
                  const Text(
                    "Related Products",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.cyan,
                    ),
                  ),
                  const SizedBox(height: 10),

                  SizedBox(
                    height: 180,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: products.length,
                      itemBuilder: (context, index) {
                        final item = products[index];

                        if (item.id == product.id) {
                          return const SizedBox.shrink();
                        }

                        return GestureDetector(
                          onTap: () {
                            Navigator.pushReplacementNamed(
                              context,
                              ProductDetail.routeName,
                              arguments: {
                                'product': item,
                                'products': products,
                              },
                            );
                          },
                          child: Container(
                            width: 130,
                            margin: const EdgeInsets.only(right: 10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.cyan.withOpacity(0.2),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Image.network(
                                  item.image,
                                  height: 100,
                                  fit: BoxFit.contain,
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                      Text(
                                        "\$ ${item.price}",
                                        style: const TextStyle(
                                          color: Colors.cyan,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
