import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:product_app/models/cart_item_model.dart';
import 'package:product_app/models/product_model.dart';
import 'package:product_app/services/product_service.dart';
import 'package:product_app/category_page.dart';
import 'package:product_app/all_products_page.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'product_detail.dart';
import 'data.dart';

class ProductPage extends StatefulWidget {
  const ProductPage({super.key});

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  // Slider Auto
  final PageController _pageController = PageController();
  Timer? _timer;
  int _currentPage = 0;

  //  favorite + cart
  Set<int> favoriteIds = {};
  Set<int> cartIds = {};

  final _productService = ProductService();
  List<Product> listData = [];

  @override
  void initState() {
    super.initState();

    _loadCartIds();
    _loadFavoriteIds();
    _getData();

    //  start slider after UI build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startAutoSlide();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  //  AUTO SLIDE
  void _startAutoSlide() {
    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (!_pageController.hasClients) return;

      _currentPage = (_currentPage + 1) % sliderImages.length;

      _pageController.animateToPage(
        _currentPage,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  //  load all products
  Future<void> _getData() async {
    listData = await _productService.getAllProducts();
    setState(() {});
  }

  //  load cart
  Future<void> _loadCartIds() async {
    final prefs = await SharedPreferences.getInstance();
    final String? cartData = prefs.getString("listCart");

    if (cartData != null && cartData.isNotEmpty) {
      List<CartItem> cartList = cartItemFromJson(cartData);
      cartIds = cartList.map((c) => c.product.id).toSet();
    } else {
      cartIds = {};
    }

    setState(() {});
  }

  //  load favorite
  Future<void> _loadFavoriteIds() async {
    final prefs = await SharedPreferences.getInstance();
    final String? favData = prefs.getString("listFavorite");

    if (favData != null && favData.isNotEmpty) {
      List<Product> favList = productFromJson(favData);
      favoriteIds = favList.map((p) => p.id).toSet();
    } else {
      favoriteIds = {};
    }

    setState(() {});
  }

  bool isFavorited(Product product) => favoriteIds.contains(product.id);
  bool isInCart(Product product) => cartIds.contains(product.id);

  //  toggle favorite
  Future<void> addToFavorite(BuildContext context, Product product) async {
    final prefs = await SharedPreferences.getInstance();

    List<Product> listProduct = [];
    final String? listData = prefs.getString("listFavorite");

    if (listData != null && listData.isNotEmpty) {
      listProduct = productFromJson(listData);
    }

    int index = listProduct.indexWhere((p) => p.id == product.id);

    if (index >= 0) {
      listProduct.removeAt(index);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Removed from Favorite")),
      );
    } else {
      listProduct.add(product);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Added to Favorite")),
      );
    }

    await prefs.setString("listFavorite", jsonEncode(listProduct));
  }

  // toggle cart
  Future<void> addToCart(BuildContext context, Product product) async {
    final prefs = await SharedPreferences.getInstance();

    List<CartItem> cartList = [];
    final String? cartData = prefs.getString("listCart");

    if (cartData != null && cartData.isNotEmpty) {
      cartList = cartItemFromJson(cartData);
    }

    int index = cartList.indexWhere((c) => c.product.id == product.id);

    if (index >= 0) {
      cartList.removeAt(index);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Removed from Cart")),
      );
    } else {
      cartList.add(CartItem(product: product, qty: 1));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Added to Cart")),
      );
    }

    await prefs.setString("listCart", cartItemToJson(cartList));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.cyan.shade50,

      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _slider()),

          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle(
                    "Shop By Categories",
                        () => Navigator.pushNamed(context, CategoryPage.routeName),
                  ),
                  const Divider(color: Colors.cyan),
                  const SizedBox(height: 10),
                  _buildCategories(),
                  const SizedBox(height: 20),

                  _buildSectionTitle(
                    "Products",
                        () => Navigator.pushNamed(context, AllProductsPage.routeName),
                  ),
                  const Divider(color: Colors.cyan),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                    (context, index) {
                  final product = listData[index];
                  return _buildProductItem(context, product);
                },
                childCount: listData.length,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 20,
                crossAxisSpacing: 20,
                childAspectRatio: 0.6,
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 30)),
        ],
      ),
    );
  }

  //  SLIDER WIDGET
  Widget _slider() {
    return SizedBox(
      height: 250,
      child: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: sliderImages.length,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemBuilder: (context, index) {
              return Image.asset(
                sliderImages[index],
                width: double.infinity,
                fit: BoxFit.cover,
              );
            },
          ),

          //  DOT INDICATOR
          Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(sliderImages.length, (index) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  height: 8,
                  width: _currentPage == index ? 18 : 8,
                  decoration: BoxDecoration(
                    color: _currentPage == index ? Colors.cyan : Colors.white70,
                    borderRadius: BorderRadius.circular(20),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, VoidCallback onSeeAll) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.cyan,
          ),
        ),
        InkWell(
          onTap: onSeeAll,
          child: const Text(
            "See All",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.cyan,
            ),
          ),
        ),
      ],
    );
  }


  Widget _buildCategories() {
    return SizedBox(
      height: 90,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];

          return Container(
            width: 80,
            margin: const EdgeInsets.symmetric(horizontal: 10),
            child: Column(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: Colors.cyan.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(category["image"]!, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  category["title"]!,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductItem(BuildContext context, Product product) {
    return InkWell(
      onTap: () {
        Navigator.pushNamed(
          context,
          ProductDetail.routeName,
          arguments: {
            "product": product,
            "products": listData,
          },
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.cyan.withOpacity(0.15),
              blurRadius: 8,
              spreadRadius: 2,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          children: [
            Column(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                  child: Image.network(
                    product.image,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.contain,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "\$ ${product.price}",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.cyan,
                            ),
                          ),
                          InkWell(
                            onTap: () async {
                              await addToCart(context, product);
                              await _loadCartIds();
                            },
                            child: Icon(
                              isInCart(product)
                                  ? Icons.shopping_cart
                                  : Icons.shopping_cart_outlined,
                              color: isInCart(product) ? Colors.green : Colors.cyan,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                )
              ],
            ),

            Positioned(
              right: 10,
              top: 10,
              child: InkWell(
                onTap: () async {
                  await addToFavorite(context, product);
                  await _loadFavoriteIds();
                },
                child: Icon(
                  isFavorited(product) ? Icons.favorite : Icons.favorite_border,
                  color: isFavorited(product) ? Colors.red : Colors.cyan,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
