import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';

class ProductService {

  Future<List<Product>> getAllProducts() async {
    var url = Uri.https("fakestoreapi.com", "/products");
    var response = await http.get(url);

    if (response.statusCode == 200) {
      return productFromJson(response.body);
    } else {
      throw Exception("Failed to load products");
    }
  }

  Future<List<String>> getCategories() async {
    var url = Uri.https("fakestoreapi.com", "/products/categories");
    var response = await http.get(url);

    if (response.statusCode == 200) {
      return List<String>.from(jsonDecode(response.body));
    } else {
      throw Exception("Failed to load categories");
    }
  }

  Future<List<Product>> getProductsByCategory(String category) async {
    var url = Uri.https("fakestoreapi.com", "/products/category/$category");
    var response = await http.get(url);

    if (response.statusCode == 200) {
      return productFromJson(response.body);
    } else {
      throw Exception("Failed to load products by category");
    }
  }
}
