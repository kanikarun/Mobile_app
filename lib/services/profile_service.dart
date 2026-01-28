import 'dart:convert';
import 'package:http/http.dart' as http;
import '../configs/app_config.dart';
import '../models/user_model.dart';

class ProfileService {
  Future<List<UserModel>> getUsers() async {
    var url = Uri.https(AppConfig.baseUrl, "/users");
    var response = await http.get(url);

    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map((e) => UserModel.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load users");
    }
  }
}
