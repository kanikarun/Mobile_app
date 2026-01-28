import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:product_app/services/cart_page.dart';
import 'package:product_app/category_page.dart';
import 'package:product_app/favorite_page.dart';
import 'package:product_app/login_page.dart';
import 'package:product_app/product.dart';
import 'package:product_app/profile_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MainPage extends StatefulWidget{
  String routeName = '/main';

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int page_index =0 ;
  var listPages =[
    ProductPage(),
    CategoryPage(),
    CartPage(),
    FavoritePage(),
    ProfilePage(),

  ];

  _getToken() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('token');
    print("Your Token: ${token}");

    if(token==null){
      Navigator.pushNamed(context, LoginPage().routeName);
    }
  }

  _removeToken() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove('token');
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      drawer: Drawer(),
      appBar: page_index == 0
          ? AppBar(
        backgroundColor: Colors.cyan,
        foregroundColor: Colors.white,
        title: Text(
          "KPOP STORE",
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        centerTitle: true,
        leading: Builder(
          builder: (context) => IconButton(
            icon: Icon(Icons.menu),
            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () async {
              await _removeToken();

              // Show logout message
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  backgroundColor: Colors.green,
                  content: Text('Logged out successfully'),
                  duration: Duration(seconds: 2),
                ),
              );

              // Navigate to login page
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => LoginPage()),
                    (route) => false,
              );
            },
          ),

          IconButton(
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () async {
              final SharedPreferences prefs = await SharedPreferences.getInstance();
              final String? token = prefs.getString('token');
              print("Your Token: $token");

              if (token != null && token.isNotEmpty) {
                // Token exists → user is logged in
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: Colors.red,
                    content: Text('You are already logged in'),
                    duration: Duration(seconds: 2),
                  ),
                );
              } else {
                // Token missing → navigate to LoginPage
                Navigator.pushNamed(context, LoginPage().routeName);
              }
            },
          ),

        ],
      )
      : null,
      body:listPages [page_index],
      bottomNavigationBar:
      BottomNavigationBar(
          unselectedItemColor: Colors.white60,
          selectedItemColor: Colors.white,
          showUnselectedLabels: true,
          currentIndex: page_index,
          onTap: (index){
            page_index=index;
            setState(() {

            });
          },
          items: [
        BottomNavigationBarItem(backgroundColor:Colors.cyan,icon: Icon(Icons.home_outlined), label: "Home"),
        BottomNavigationBarItem(backgroundColor:Colors.cyan,icon: Icon(Icons.category_outlined), label: "Category"),
        BottomNavigationBarItem(backgroundColor:Colors.cyan,icon: Icon(Icons.shopping_cart_outlined), label: "Cart"),
        BottomNavigationBarItem(backgroundColor:Colors.cyan,icon: Icon(Icons.favorite_outline), label: "Favorite"),
        BottomNavigationBarItem(backgroundColor:Colors.cyan,icon: Icon(Icons.person_3_outlined),label:"Profile"),

      ]
      ),
    );

  }
}