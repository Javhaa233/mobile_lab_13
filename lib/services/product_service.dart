import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shop_app/models/product_model.dart';
import 'package:shop_app/services/api_constants.dart';

class ProductService {
  static Future<List<ProductModel>> fetchProducts() async {
    final response =
        await http.get(Uri.parse("${ApiConst.baseUrl}/products"));

    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map((e) => ProductModel.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load products");
    }
  }
}
