import 'package:flutter/material.dart';
import 'package:product_app/services/product_service.dart';
import 'package:product_app/services/category_product_page.dart';

class CategoryPage extends StatefulWidget {
  static const String routeName = "/category";

  const CategoryPage({super.key});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  final _productService = ProductService();
  List<String> categories = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  Future<void> loadCategories() async {
    try {
      categories = await _productService.getCategories();
    } catch (e) {
      categories = [];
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

  IconData categoryIcon(String cat) {
    if (cat == "electronics") return Icons.devices;
    if (cat == "jewelery") return Icons.diamond_outlined;
    if (cat == "men's clothing") return Icons.man;
    if (cat == "women's clothing") return Icons.woman;
    return Icons.category;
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
          "Categories",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator(color: Colors.cyan))
          : categories.isEmpty
          ? const Center(child: Text("No Categories Found 😢"))
          : GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: categories.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: 1,
        ),
        itemBuilder: (context, index) {
          final cat = categories[index];

          return InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CategoryProductPage(category: cat),
                ),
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
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    height: 70,
                    width: 70,
                    decoration: BoxDecoration(
                      color: Colors.cyan.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(
                      categoryIcon(cat),
                      size: 36,
                      color: Colors.cyan,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    prettyTitle(cat),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
