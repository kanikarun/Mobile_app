import 'package:flutter/material.dart';
import 'package:product_app/models/product_model.dart';
import 'package:product_app/services/product_service.dart';
import 'package:product_app/product_detail.dart';

class CategoryProductPage extends StatefulWidget {
  final String category;

  const CategoryProductPage({super.key, required this.category});

  @override
  State<CategoryProductPage> createState() => _CategoryProductPageState();
}

class _CategoryProductPageState extends State<CategoryProductPage> {
  final _productService = ProductService();
  List<Product> listData = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  Future<void> loadProducts() async {
    try {
      listData = await _productService.getProductsByCategory(widget.category);
    } catch (e) {
      listData = [];
    }
    setState(() => loading = false);
  }

  String prettyTitle(String cat) {
    if (cat == "men's clothing") return "Men";
    if (cat == "women's clothing") return "Women";
    if (cat == "jewelery") return "Jewelry";
    if (cat == "electronics") return "Electronics";
    return cat;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.cyan.shade50,
      appBar: AppBar(
        backgroundColor: Colors.cyan,
        elevation: 0,
        title: Text(
          prettyTitle(widget.category),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: Colors.cyan))
          : listData.isEmpty
          ? const Center(child: Text("No Products Found 😢"))
          : GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: listData.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: 0.65,
        ),
        itemBuilder: (context, index) {
          final product = listData[index];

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
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.cyan.withOpacity(0.12),
                    blurRadius: 8,
                    spreadRadius: 2,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(18),
                    ),
                    child: Image.network(
                      product.image,
                      height: 140,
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
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "\$${product.price}",
                          style: const TextStyle(
                            color: Colors.cyan,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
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
    );
  }
}
