import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:product_app/models/cart_item_model.dart';
import 'package:product_app/models/product_model.dart';
import 'package:product_app/models/user_model.dart';
import 'package:product_app/services/profile_service.dart';
import 'package:product_app/services/orders_page.dart';
import 'package:product_app/services/address_page.dart';
import 'package:product_app/services/payment_methods_page.dart';
import 'package:product_app/services/settings_page.dart';
import 'package:product_app/services/help_center_page.dart';


class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _profileService = ProfileService();

  UserModel? user;
  bool loading = true;

  int favoriteCount = 0;
  int cartProductCount = 0;
  int cartQtyCount = 0;

  @override
  void initState() {
    super.initState();
    loadAllData();
  }

  Future<void> loadAllData() async {
    setState(() => loading = true);

    final prefs = await SharedPreferences.getInstance();
    final savedUsername = prefs.getString("username") ?? "";

    //  favorites count
    final favData = prefs.getString("listFavorite");
    if (favData != null && favData.isNotEmpty) {
      favoriteCount = productFromJson(favData).length;
    } else {
      favoriteCount = 0;
    }

    //  cart count
    final cartData = prefs.getString("listCart");
    if (cartData != null && cartData.isNotEmpty) {
      final cartList = cartItemFromJson(cartData);
      cartProductCount = cartList.length;
      cartQtyCount = cartList.fold(0, (sum, item) => sum + item.qty);
    } else {
      cartProductCount = 0;
      cartQtyCount = 0;
    }

    //  get user from API
    try {
      final users = await _profileService.getUsers();
      user = users.firstWhere(
            (u) => u.username == savedUsername,
        orElse: () => users.first,
      );
    } catch (e) {
      user = null;
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.cyan.shade50,
      appBar: AppBar(
        backgroundColor: Colors.cyan,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Profile",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: loading
          ? const Center(
        child: CircularProgressIndicator(color: Colors.cyan),
      )
          : RefreshIndicator(
        color: Colors.cyan,
        onRefresh: loadAllData,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _headerCard(),
            const SizedBox(height: 16),
            _statsCard(),
            const SizedBox(height: 16),
            _infoCards(),
            const SizedBox(height: 16),
            _menuCard(),
            const SizedBox(height: 16),
            _logoutButton(),
            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }

  //  Header Card
  Widget _headerCard() {
    return Container(
      padding: const EdgeInsets.all(16),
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
      child: Row(
        children: [
          Container(
            height: 70,
            width: 70,
            decoration: BoxDecoration(
              color: Colors.cyan.withOpacity(0.15),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(Icons.person, color: Colors.cyan, size: 40),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user == null
                      ? "Unknown User"
                      : "${user!.name.firstname} ${user!.name.lastname}",
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  user?.email ?? "No Email",
                  style: TextStyle(color: Colors.black.withOpacity(0.6)),
                ),
                const SizedBox(height: 4),
                Text(
                  "@${user?.username ?? "-"}",
                  style: const TextStyle(
                      color: Colors.cyan, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Edit profile coming soon ✅")),
              );
            },
            icon: const Icon(Icons.edit, color: Colors.cyan),
          )
        ],
      ),
    );
  }

  //  Stats Card
  Widget _statsCard() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statItem(favoriteCount.toString(), "Favorites"),
          _statItem(cartProductCount.toString(), "Cart Items"),
          _statItem(cartQtyCount.toString(), "Total Qty"),
        ],
      ),
    );
  }

  Widget _statItem(String count, String label) {
    return Column(
      children: [
        Text(
          count,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.cyan,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: Colors.black.withOpacity(0.6),
            fontWeight: FontWeight.w600,
          ),
        )
      ],
    );
  }

  // ✅ Info Cards
  Widget _infoCards() {
    return Column(
      children: [
        _infoCard(Icons.phone, "Phone", user?.phone ?? "-"),
        const SizedBox(height: 12),
        _infoCard(
          Icons.location_on,
          "Address",
          user == null
              ? "-"
              : "${user!.address.street}, #${user!.address.number}, ${user!.address.city}",
        ),
      ],
    );
  }

  Widget _infoCard(IconData icon, String title, String value) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.cyan.withOpacity(0.10),
            blurRadius: 10,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.cyan.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: Colors.cyan),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.black.withOpacity(0.55),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ✅ Menu Items Card (Payment, Address, Orders...)
  Widget _menuCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.cyan.withOpacity(0.10),
            blurRadius: 10,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        children: [
          _menuItem(
            icon: Icons.shopping_bag_outlined,
            title: "My Orders",
            onTap: () {
              Navigator.pushNamed(context, OrdersPage.routeName);
            },
          ),
          _divider(),
          _menuItem(
            icon: Icons.home_outlined,
            title: "Shipping Address",
            onTap: () {
              Navigator.pushNamed(context, AddressPage.routeName);
            },
          ),
          _divider(),
          _menuItem(
            icon: Icons.credit_card_outlined,
            title: "Payment Methods",
            onTap: () {
              Navigator.pushNamed(context, PaymentMethodsPage.routeName);
            },
          ),
          _divider(),
          _menuItem(
            icon: Icons.settings_outlined,
            title: "Settings",
            onTap: () {
              Navigator.pushNamed(context, SettingsPage.routeName);
            },
          ),
          _divider(),
          _menuItem(
            icon: Icons.help_outline,
            title: "Help Center",
            onTap: () {
              Navigator.pushNamed(context, HelpCenterPage.routeName);
            },
          ),
        ],
      ),
    );
  }

  Widget _menuItem({
    required IconData icon,
    required String title,
    required Function() onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: Colors.cyan),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black45),
          ],
        ),
      ),
    );

  }

  Widget _divider() {
    return Divider(height: 1, color: Colors.black.withOpacity(0.08));
  }

  // ✅ Logout Button
  Widget _logoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.cyan,
          side: const BorderSide(color: Colors.cyan),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        onPressed: () async {
          final prefs = await SharedPreferences.getInstance();
          await prefs.remove("token");
          await prefs.remove("username");

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: Colors.cyan,
              content: Text("Logged out successfully"),
            ),
          );
        },
        icon: const Icon(Icons.logout),
        label: const Text(
          "Logout",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
