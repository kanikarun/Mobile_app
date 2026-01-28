import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AddressPage extends StatefulWidget {
  static const String routeName = "/address";
  const AddressPage({super.key});

  @override
  State<AddressPage> createState() => _AddressPageState();
}

class _AddressPageState extends State<AddressPage> {
  List<Map<String, dynamic>> addressList = [];
  int defaultIndex = 0;

  final TextEditingController streetController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadAddress();
  }

  @override
  void dispose() {
    streetController.dispose();
    cityController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  Future<void> loadAddress() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString("listAddress");
    defaultIndex = prefs.getInt("defaultAddress") ?? 0;

    if (data != null && data.isNotEmpty) {
      final decoded = jsonDecode(data) as List<dynamic>;
      addressList = decoded.map((e) => Map<String, dynamic>.from(e)).toList();
    } else {
      addressList = [];
    }

    setState(() {});
  }

  Future<void> saveAddressList() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("listAddress", jsonEncode(addressList));
  }

  Future<void> saveDefault(int index) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt("defaultAddress", index);

    setState(() {
      defaultIndex = index;
    });

    Navigator.pop(context, true); // ✅ tell checkout refresh
  }

  Future<void> addNewAddress() async {
    String street = streetController.text.trim();
    String city = cityController.text.trim();
    String phone = phoneController.text.trim();

    if (street.isEmpty || city.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    addressList.add({
      "street": street,
      "city": city,
      "phone": phone,
    });

    await saveAddressList();

    streetController.clear();
    cityController.clear();
    phoneController.clear();

    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Address Added ✅")),
    );
  }

  void showAddAddressDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          "Add New Address",
          style: TextStyle(color: Colors.cyan, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: streetController,
              decoration: InputDecoration(
                hintText: "Street",
                filled: true,
                fillColor: Colors.cyan.withOpacity(0.07),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: cityController,
              decoration: InputDecoration(
                hintText: "City",
                filled: true,
                fillColor: Colors.cyan.withOpacity(0.07),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                hintText: "Phone",
                filled: true,
                fillColor: Colors.cyan.withOpacity(0.07),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.cyan,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              await addNewAddress();
              Navigator.pop(context);
            },
            child: const Text(
              "Add",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> removeAddress(int index) async {
    addressList.removeAt(index);

    if (defaultIndex >= addressList.length) {
      defaultIndex = 0;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt("defaultAddress", defaultIndex);
    }

    await saveAddressList();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.cyan.shade50,
      appBar: AppBar(
        backgroundColor: Colors.cyan,
        elevation: 0,
        title: const Text(
          "Shipping Address",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_location_alt_outlined, color: Colors.white),
            onPressed: showAddAddressDialog,
          )
        ],
      ),
      body: addressList.isEmpty
          ? const Center(
        child: Text(
          "No Address Yet 🏠",
          style: TextStyle(fontSize: 16, color: Colors.black54),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: addressList.length,
        itemBuilder: (context, index) {
          final a = addressList[index];

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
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
            child: ListTile(
              title: Text(
                "${a["street"]}, ${a["city"]}",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text("Phone: ${a["phone"]}"),
              leading: Icon(
                defaultIndex == index
                    ? Icons.check_circle
                    : Icons.circle_outlined,
                color: defaultIndex == index ? Colors.green : Colors.cyan,
              ),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: () => removeAddress(index),
              ),
              onTap: () => saveDefault(index),
            ),
          );
        },
      ),
    );
  }
}
