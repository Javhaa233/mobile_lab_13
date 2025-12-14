import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shop_app/models/users.dart';
import 'package:shop_app/models/product_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_app/services/auth_service.dart';
import 'package:shop_app/services/cart_service.dart';


class Global_provider extends ChangeNotifier {
  // ----------------- PRODUCTS -------------------
  List<ProductModel> products = [];
  List<ProductModel> cartItems = [];
  List<ProductModel> favoriteItems = [];
  String _languageCode = 'en';
  String get languageCode => _languageCode;

  Future<void> loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    _languageCode = prefs.getString('language') ?? 'en';
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    _languageCode = code;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', code);
    notifyListeners();
  }


  void setProducts(List<ProductModel> data) {
    products = data;
    notifyListeners();
  }

  Future<void> addCartItems(ProductModel item) async {
    if (loggedUser == null) return;

    // Server-д request явуулж амжилттай ирвэл cartItems-д нэмнэ
    bool success = await CartService.addToCart(loggedUser!.id ?? 0, item);
    if (success) {
      // Already cart-д байвал count нэмнэ
      final existing = cartItems.firstWhere(
        (p) => p.id == item.id,
        orElse: () => ProductModel(id: -1),
      );
      if (existing.id != -1) {
        existing.count += item.count;
      } else {
        cartItems.add(ProductModel(
          id: item.id,
          title: item.title,
          price: item.price,
          description: item.description,
          category: item.category,
          image: item.image,
          count: item.count,
        ));
      }
      notifyListeners();
    }
  }

  void increaseItem(ProductModel item) {
    item.count++;
    updateItem(item);
    notifyListeners();
  }

  void decreaseItem(ProductModel item) {
    if (item.count > 1) {
      item.count--;
      updateItem(item);
    } else {
      cartItems.remove(item);
      updateCart(item);
    }
    notifyListeners();
  }

  Future<void> updateCart(ProductModel item) async {
    if (loggedUser == null) return;

    // 1. Remove the item from the local cartItems list
    cartItems.removeWhere((p) => p.id == item.id);
    notifyListeners();  // Notify listeners to update the UI
    
    // 2. Now, update the server with the modified cart
    bool success = await CartService.updateCart(
      loggedUser!.id ?? 0, 
      cartItems, // Send the updated cartItems list
    );

    if (!success) {
      // If the server update fails, put the item back in the cart
      cartItems.add(item);
      notifyListeners();  // Notify listeners again to restore the UI
      print("Failed to update the cart on the server. Item restored.");
    }
  }

   Future<void> updateItem(ProductModel item) async {
    
    await CartService.updateCart(
      loggedUser!.id ?? 0, 
      cartItems, // Send the updated cartItems list
    );

  }

  double getTotal() {
    double total = 0;
    for (var item in cartItems) {
      total += item.price! * item.count;
    }
    return total;
  }

  // ----------------- FAVORITES -------------------
  void toggleFavorite(ProductModel item) {
    item.isFavorite = !item.isFavorite;

    if (item.isFavorite) {
      favoriteItems.add(item);
    } else {
      favoriteItems.remove(item);
    }

    notifyListeners();
  }

  // ----------------- BOTTOM NAV -------------------
  int currentIdx = 0;

  void changeCurrentIdx(int idx) {
    currentIdx = idx;
    notifyListeners();
  }

  // ----------------- USER SYSTEM -------------------
  List<User> users = [];
  User? loggedUser;
  bool isLoggedIn = false;

  Future<void> loadUsers() async {
    final String response = await rootBundle.loadString("assets/users.json");
    final List<dynamic> data = jsonDecode(response);

    users = data.map((e) => User.fromJson(e)).toList();
  }

  Future<bool> loginUser(String username, String password) async {
    String? token = await AuthService.login(username, password);

    if (token == null) return false;

    // Token авсан → loggedIn true
    isLoggedIn = true;

    // Local-аас хэрэглэгчийн object авах
    final user = users.firstWhere(
      (u) => u.username == username && u.password == password,
      orElse: () => User(username: username),
    );

    loggedUser = user;

    // Token хадгалах
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("token", token);
    cartItems = await CartService.fetchCart(user.id ?? 0, products);
    print(cartItems);
    notifyListeners();
    return true;
    
  }

    void logout() {
      loggedUser = null;
      isLoggedIn = false;

      // CLEAR USER-SPECIFIC DATA
      cartItems.clear();
      favoriteItems.clear();

      // Reset product favorites + counts
      for (var product in products) {
        product.isFavorite = false;
        product.count = 1;
      }

      notifyListeners();
    }

}
