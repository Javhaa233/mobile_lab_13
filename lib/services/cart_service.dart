import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shop_app/models/product_model.dart';
import 'package:shop_app/services/api_constants.dart';

class CartService {
  /// Серверээс нэг хэрэглэгчийн бүх cart авах, product detail fill хийх
  static Future<List<ProductModel>> fetchCart(
      int userId, List<ProductModel> allProducts) async {
    final url = Uri.parse("${ApiConst.baseUrl}/carts");
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      List<ProductModel> cartItems = [];

      // userId-д тохирсон cart-ийг filter хийнэ
      final userCarts = data.where((c) => c['userId'] == userId);

      for (var cart in userCarts) {
        for (var prod in cart['products']) {
          final productDetails = allProducts.firstWhere(
            (p) => p.id == prod['productId'],
            orElse: () => ProductModel(
              id: prod['productId'],
              title: "Unknown",
              price: 0.0,
              description: "No description",
              category: "Unknown",
              image: "http://example.com",
            ),
          );

          cartItems.add(ProductModel(
            id: productDetails.id,
            title: productDetails.title,
            price: productDetails.price,
            description: productDetails.description,
            category: productDetails.category,
            image: productDetails.image,
            count: prod['quantity'],
          ));
        }
      }

      return cartItems;
    } else {
      throw Exception("Failed to load cart");
    }
  }

  /// Cart-д item нэмэх (userId ашиглаж, POST request)
  static Future<bool> addToCart(int userId, ProductModel item) async {
    final url = Uri.parse("${ApiConst.baseUrl}/carts");

    final body = jsonEncode({
      "userId": userId,
      "date": DateTime.now().toIso8601String(),
      "products": [
        {"productId": item.id, "quantity": item.count}
      ]
    });

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: body,
    );

    print("Add to cart status: ${response.statusCode}");
    return response.statusCode == 200 || response.statusCode == 201;
  }

  /// Cart-с item устгах (userId + productId ашиглан, cart record-ийг олж DELETE request)
 

  static Future<bool> updateCart(int userId, List<ProductModel> updatedCartItems) async {
    final url = Uri.parse("${ApiConst.baseUrl}/carts/$userId");  // Use the userId in the URL

    // Create a list of products in the format that the server expects
    List<Map<String, dynamic>> products = updatedCartItems.map((item) {
      return {
        "productId": item.id,
        "quantity": item.count,
      };
    }).toList();

    final body = jsonEncode({
      "userId": userId,  // Use userId here
      "products": products,
    });

    final response = await http.put(
      url,
      headers: {"Content-Type": "application/json"},
      body: body,
    );

    print("Update cart status: ${response.statusCode}");
    return response.statusCode == 200 || response.statusCode == 201;
  }

}





