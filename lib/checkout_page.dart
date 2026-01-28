import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/cart_item_model.dart';

import '../services/address_page.dart';
import '../services/payment_methods_page.dart';

class CheckoutPage extends StatefulWidget {
  static const String routeName = "/checkout";

  final double total;
  final List<CartItem> cartList;

  const CheckoutPage({
    super.key,
    required this.total,
    required this.cartList,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  // ✅ Visa Controllers
  final TextEditingController cardNumberController = TextEditingController();
  final TextEditingController cardNameController = TextEditingController();
  final TextEditingController expiryController = TextEditingController();
  final TextEditingController cvvController = TextEditingController();

  late String orderId;

  // ✅ payment methods
  List<String> paymentList = [];
  int selectedPaymentIndex = 0;

  // ✅ shipping address preview
  String shippingAddress = "No Address";

  bool loading = true;

  @override
  void initState() {
    super.initState();
    orderId = generateOrderId();
    initCheckout();
  }

  @override
  void dispose() {
    cardNumberController.dispose();
    cardNameController.dispose();
    expiryController.dispose();
    cvvController.dispose();
    super.dispose();
  }

  Future<void> initCheckout() async {
    await loadPaymentMethods();
    await loadDefaultAddress();
    setState(() => loading = false);
  }

  String generateOrderId() {
    final rand = Random();
    return "ORD-${100000 + rand.nextInt(900000)}";
  }

  bool isVisaSelected() {
    if (paymentList.isEmpty) return false;
    return paymentList[selectedPaymentIndex].toLowerCase().contains("visa");
  }

  bool shouldShowQr() {
    if (paymentList.isEmpty) return false;

    String method = paymentList[selectedPaymentIndex].toLowerCase();

    return method.contains("aba") ||
        method.contains("acleda") ||
        method.contains("bakong") ||
        method.contains("kb") ||
        method.contains("prasac");
  }

  // ✅ load payment list
  Future<void> loadPaymentMethods() async {
    final prefs = await SharedPreferences.getInstance();
    final defaultIndex = prefs.getInt("defaultPayment") ?? 0;

    // ✅ STATIC payment list (no listPayment)
    paymentList = [
      "Cash on Delivery",
      "ABA",
      "ACLEDA",
      "BAKONG",
      "KB Prasac",
      "Visa",
    ];

    selectedPaymentIndex =
    (defaultIndex < paymentList.length) ? defaultIndex : 0;

    setState(() {});
  }


  // ✅ load address preview
  Future<void> loadDefaultAddress() async {
    final prefs = await SharedPreferences.getInstance();
    final addressData = prefs.getString("listAddress");
    final defaultAddressIndex = prefs.getInt("defaultAddress") ?? 0;

    if (addressData != null && addressData.isNotEmpty) {
      final decoded = jsonDecode(addressData) as List<dynamic>;
      final addresses =
      decoded.map((e) => Map<String, dynamic>.from(e)).toList();

      if (addresses.isNotEmpty && defaultAddressIndex < addresses.length) {
        final a = addresses[defaultAddressIndex];
        shippingAddress = "${a["street"]}, ${a["city"]} (${a["phone"]})";
      }
    }

    setState(() {});
  }

  String buildQrData() {
    if (paymentList.isEmpty) return "";

    String paymentMethod = paymentList[selectedPaymentIndex];
    return "ORDER=$orderId|TOTAL=${widget.total.toStringAsFixed(2)}|PAY=$paymentMethod|CUR=USD";
  }

  Future<void> completePayment() async {
    if (paymentList.isEmpty) return;

    // ✅ Visa validation
    if (isVisaSelected()) {
      if (cardNumberController.text.trim().isEmpty ||
          cardNameController.text.trim().isEmpty ||
          expiryController.text.trim().isEmpty ||
          cvvController.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Please fill Visa card information")),
        );
        return;
      }
    }

    final prefs = await SharedPreferences.getInstance();
    final paymentMethod = paymentList[selectedPaymentIndex];

    // ✅ load old orders
    final old = prefs.getString("listOrders");
    List<Map<String, dynamic>> orders = [];

    if (old != null && old.isNotEmpty) {
      final decoded = jsonDecode(old) as List<dynamic>;
      orders = decoded.map((e) => Map<String, dynamic>.from(e)).toList();
    }

    final items = widget.cartList.map((c) {
      return {
        "id": c.product.id,
        "title": c.product.title,
        "price": c.product.price,
        "qty": c.qty,
        "image": c.product.image,
      };
    }).toList();

    orders.insert(0, {
      "orderId": orderId,
      "total": widget.total.toStringAsFixed(2),
      "date": DateTime.now().toString().substring(0, 16),
      "status": "Paid",
      "payment": paymentMethod,
      "address": shippingAddress,
      "items": items,
    });

    await prefs.setString("listOrders", jsonEncode(orders));

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final qrData = buildQrData();

    return Scaffold(
      backgroundColor: Colors.cyan.shade50,
      appBar: AppBar(
        backgroundColor: Colors.cyan,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Checkout",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),

      // ✅ FIXED BUTTON BOTTOM
      bottomNavigationBar: loading
          ? null
          : Padding(
        padding: const EdgeInsets.all(18),
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.cyan,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: completePayment,
            child: const Text(
              "Payment Completed",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator(color: Colors.cyan))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            // ✅ Summary Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.cyan.withOpacity(0.15),
                    blurRadius: 10,
                    spreadRadius: 2,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Order ID",
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 5),
                  Text(
                    orderId,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.cyan,
                    ),
                  ),
                  const Divider(height: 30),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Total Amount:",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        "\$${widget.total.toStringAsFixed(2)}",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.cyan,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          "Ship To: $shippingAddress",
                          style: TextStyle(
                            color: Colors.black.withOpacity(0.6),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          final result = await Navigator.pushNamed(
                              context, AddressPage.routeName);
                          if (result == true) {
                            loadDefaultAddress();
                          }
                        },
                        child: const Text("Change",
                            style: TextStyle(color: Colors.cyan)),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // ✅ Payment Choose
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.cyan.withOpacity(0.12),
                    blurRadius: 10,
                    spreadRadius: 2,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Choose Payment Method",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.cyan,
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () async {
                        final result = await Navigator.pushNamed(
                            context, PaymentMethodsPage.routeName);
                        if (result == true) {
                          loadPaymentMethods();
                        }
                      },
                      child: const Text("Manage",
                          style: TextStyle(color: Colors.cyan)),
                    ),
                  ),
                  ...List.generate(paymentList.length, (index) {
                    return RadioListTile<int>(
                      activeColor: Colors.cyan,
                      value: index,
                      groupValue: selectedPaymentIndex,
                      onChanged: (v) {
                        setState(() {
                          selectedPaymentIndex = v!;
                        });
                      },
                      title: Text(paymentList[index]),
                    );
                  }),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // ✅ QR Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.cyan.withOpacity(0.12),
                    blurRadius: 10,
                    spreadRadius: 2,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: Column(
                children: [
                  const Text(
                    "Scan to Pay",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.cyan,
                    ),
                  ),
                  const SizedBox(height: 15),

                  if (!shouldShowQr())
                    Text(
                      "QR Available only for ABA / ACLEDA / BAKONG / KB PRASAC",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.black.withOpacity(0.6)),
                    ),

                  if (shouldShowQr())
                    QrImageView(
                      data: qrData,
                      size: 220,
                      backgroundColor: Colors.white,
                    ),

                  const SizedBox(height: 10),
                  Text(
                    "Selected: ${paymentList[selectedPaymentIndex]}",
                    style: TextStyle(color: Colors.black.withOpacity(0.6)),
                  ),
                ],
              ),
            ),

            // ✅ VISA FORM
            if (isVisaSelected())
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                margin: const EdgeInsets.only(top: 18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.cyan.withOpacity(0.12),
                      blurRadius: 8,
                      spreadRadius: 2,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Visa Payment Information",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.cyan,
                      ),
                    ),
                    const SizedBox(height: 14),

                    TextField(
                      controller: cardNumberController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: "Card Number",
                        filled: true,
                        fillColor: Colors.cyan.withOpacity(0.07),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    TextField(
                      controller: cardNameController,
                      decoration: InputDecoration(
                        hintText: "Cardholder Name",
                        filled: true,
                        fillColor: Colors.cyan.withOpacity(0.07),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: expiryController,
                            keyboardType: TextInputType.datetime,
                            decoration: InputDecoration(
                              hintText: "MM/YY",
                              filled: true,
                              fillColor: Colors.cyan.withOpacity(0.07),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: cvvController,
                            keyboardType: TextInputType.number,
                            obscureText: true,
                            decoration: InputDecoration(
                              hintText: "CVV",
                              filled: true,
                              fillColor: Colors.cyan.withOpacity(0.07),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}
