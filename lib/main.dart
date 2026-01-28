import 'package:flutter/material.dart';
import 'package:product_app/main_page.dart';
import 'package:product_app/route/routes.dart';
import 'package:product_app/splash_page.dart';
import 'product.dart'; // Your Product page
import 'data.dart';    // Import the data

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'K-Pop Shop',
      theme: ThemeData(primarySwatch: Colors.cyan),
      initialRoute:SplashPage().routeName,
      routes: appRoute,
    );
  }
}
