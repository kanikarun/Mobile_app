import 'package:product_app/login_page.dart';
import 'package:product_app/main_page.dart';
import 'package:product_app/product_detail.dart';
import 'package:product_app/splash_page.dart';
import 'package:product_app/services/cart_page.dart';
import 'package:product_app/services/orders_page.dart';
import 'package:product_app/services/address_page.dart';
import 'package:product_app/services/payment_methods_page.dart';
import 'package:product_app/services/settings_page.dart';
import 'package:product_app/services/help_center_page.dart';
import 'package:product_app/category_page.dart';
import 'package:product_app/all_products_page.dart';



var appRoute = {
  SplashPage().routeName: (context) => SplashPage(),
  MainPage().routeName: (context) => MainPage(),
  ProductDetail.routeName: (context) => ProductDetail(),
  LoginPage().routeName: (context) => LoginPage(),
  CartPage.routeName: (context) => const CartPage(),
  OrdersPage.routeName: (context) => const OrdersPage(),
  AddressPage.routeName: (context) => const AddressPage(),
  PaymentMethodsPage.routeName: (context) => const PaymentMethodsPage(),
  SettingsPage.routeName: (context) => const SettingsPage(),
  HelpCenterPage.routeName: (context) => const HelpCenterPage(),
  CategoryPage.routeName: (context) => const CategoryPage(),
  AllProductsPage.routeName: (context) => const AllProductsPage(),



};
