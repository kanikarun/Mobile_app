import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PaymentMethodsPage extends StatefulWidget {
  static const String routeName = "/payment";
  const PaymentMethodsPage({super.key});

  @override
  State<PaymentMethodsPage> createState() => _PaymentMethodsPageState();
}

class _PaymentMethodsPageState extends State<PaymentMethodsPage> {
  final List<String> paymentList = const [
    "Cash on Delivery",
    "ABA",
    "ACLEDA",
    "BAKONG",
    "KB Prasac",
    "Visa",
  ];

  int defaultIndex = 0;

  @override
  void initState() {
    super.initState();
    loadDefault();
  }

  Future<void> loadDefault() async {
    final prefs = await SharedPreferences.getInstance();
    defaultIndex = prefs.getInt("defaultPayment") ?? 0;

    // ✅ safety (if stored index bigger than list length)
    if (defaultIndex >= paymentList.length) defaultIndex = 0;

    setState(() {});
  }

  Future<void> setDefault(int index) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt("defaultPayment", index);

    setState(() => defaultIndex = index);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("${paymentList[index]} selected ✅")),
    );

    Navigator.pop(context, true); // ✅ refresh checkout page
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.cyan.shade50,
      appBar: AppBar(
        backgroundColor: Colors.cyan,
        elevation: 0,
        title: const Text(
          "Payment Methods",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: paymentList.length,
        itemBuilder: (context, index) {
          final method = paymentList[index];
          final isSelected = defaultIndex == index;

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isSelected ? Colors.cyan : Colors.transparent,
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.cyan.withOpacity(0.12),
                  blurRadius: 8,
                  spreadRadius: 2,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: ListTile(
              leading: Icon(
                method == "Visa"
                    ? Icons.credit_card
                    : Icons.account_balance_wallet_outlined,
                color: Colors.cyan,
              ),
              title: Text(
                method,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              trailing: isSelected
                  ? const Icon(Icons.check_circle, color: Colors.green)
                  : const Icon(Icons.circle_outlined, color: Colors.cyan),
              onTap: () => setDefault(index),
            ),
          );
        },
      ),
    );
  }
}
