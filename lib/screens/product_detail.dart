import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shop_app/models/product_model.dart';
import 'package:shop_app/provider/globalProvider.dart';
import 'login_page.dart';

class Product_detail extends StatelessWidget {
  final ProductModel product;
  const Product_detail(this.product, {super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<Global_provider>(
      builder: (context, provider, child) {
        final lang = provider.languageCode;

        // Helper: хэлээр текст буцаах
        String t(String en, String mn) => lang == 'mn' ? mn : en;
        return Scaffold(
          appBar: AppBar(),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.network(product.image ?? "", height: 200),
                const SizedBox(height: 16),

                Text(
                  product.title ?? "",
                  style: const TextStyle(
                      fontSize: 25, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                Text(
                  product.description ?? "",
                  style: const TextStyle(fontSize: 16),
                ),

                const SizedBox(height: 20),

                Text(
                  "PRICE: \$${product.price}",
                  style: const TextStyle(
                      fontSize: 25, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),

          // ⭐ 2 FLOATING BUTTONS: LIKE + CART ⭐
          floatingActionButton: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              // ❤️ FAVORITE button
              FloatingActionButton(
                heroTag: "fav_btn",
                backgroundColor: Colors.white,
                onPressed: () {
                  if (!provider.isLoggedIn) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => LoginPage()),
                    );
                    return;
                  }

                  provider.toggleFavorite(product);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        product.isFavorite
                            ? t("Added to fav", "Дуртайд нэмэгдлээ")
                            : t("Removed from fav", "Дуртайгаас хасагдлаа"),
                      ),
                    ),
                  );
                },
                child: Icon(
                  product.isFavorite
                      ? Icons.favorite
                      : Icons.favorite_border,
                  color: Colors.red,
                ),
              ),

              const SizedBox(width: 16),

              // 🛒 CART button (your original)
              FloatingActionButton(
                heroTag: "cart_btn",
                onPressed: () {
                  if (!provider.isLoggedIn) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => LoginPage()),
                    );
                    return;
                  }

                  provider.addCartItems(product);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text("${product.title} added to cart"),
                    ),
                  );
                },
                child: const Icon(Icons.shopping_cart),
              ),
            ],
          ),
        );
      },
    );
  }
}
