import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/cart_item_model.dart';
import '../checkout_page.dart';

class CartPage extends StatefulWidget {
  static const String routeName = "/cart";

  const CartPage({super.key});
  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  List<CartItem> cartList = [];

  @override
  void initState() {
    super.initState();
    getCart();
  }

  Future<void> getCart() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? cartData = prefs.getString("listCart");

    if (cartData != null && cartData.isNotEmpty) {
      cartList = cartItemFromJson(cartData);
    } else {
      cartList = [];
    }

    setState(() {});
  }

  Future<void> saveCart() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString("listCart", cartItemToJson(cartList));
  }

  void increaseQty(int index) async {
    cartList[index].qty++;
    await saveCart();
    setState(() {});
  }

  void decreaseQty(int index) async {
    if (cartList[index].qty > 1) {
      cartList[index].qty--;
    } else {
      cartList.removeAt(index);
    }
    await saveCart();
    setState(() {});
  }

  double getTotal() {
    double total = 0;
    for (var item in cartList) {
      total += item.product.price * item.qty;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.cyan.shade50,
      appBar: AppBar(
        backgroundColor: Colors.cyan,
        elevation: 0,
        title: const Text(
          "My Cart",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: cartList.isEmpty
          ? Center(
        child: Text(
          "Cart is Empty 🛒",
          style: TextStyle(fontSize: 18, color: Colors.black54),
        ),
      )
          : Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(15),
              itemCount: cartList.length,
              itemBuilder: (context, index) {
                final item = cartList[index];
                return _cartItem(item, index);
              },
            ),
          ),

          // ✅ TOTAL BAR + CHECKOUT
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.cyan.withOpacity(0.15),
                  blurRadius: 10,
                  spreadRadius: 2,
                  offset: const Offset(0, -4),
                )
              ],
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Total:",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      "\$${getTotal().toStringAsFixed(2)}",
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.cyan,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),

                // ✅ CHECKOUT BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.cyan,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              CheckoutPage(
                                total: getTotal(),
                                cartList: cartList,
                              )

                        ),
                      );

                      // ✅ After payment → clear cart
                      if (result == true) {
                        cartList.clear();
                        await saveCart();
                        setState(() {});
                      }
                    },
                    child: const Text(
                      "Checkout",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cartItem(CartItem item, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.cyan.withOpacity(0.12),
            blurRadius: 10,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Image
          Container(
            height: 80,
            width: 80,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.cyan.withOpacity(0.08),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Image.network(item.product.image, fit: BoxFit.contain),
          ),
          const SizedBox(width: 12),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "\$${item.product.price}",
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.cyan,
                  ),
                ),
              ],
            ),
          ),

          // Qty Buttons
          Row(
            children: [
              IconButton(
                onPressed: () => decreaseQty(index),
                icon: const Icon(Icons.remove_circle_outline),
                color: Colors.red,
              ),
              Text(
                "${item.qty}",
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: () => increaseQty(index),
                icon: const Icon(Icons.add_circle_outline),
                color: Colors.green,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
