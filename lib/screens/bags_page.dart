import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shop_app/provider/globalProvider.dart';
import 'login_page.dart';   // ✅ ADDED

class BagsPage extends StatelessWidget {
  const BagsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<Global_provider>(
      builder: (context, provider, child) {
        final lang = provider.languageCode;

        // Helper function: хэлээр текст буцаах
        String t(String en, String mn) => lang == 'mn' ? mn : en;
        final items = provider.cartItems;

        return Scaffold(
          appBar: AppBar(
            title:  Text( t("Bag", "Сагс")),
          ),
          body: items.isEmpty
              ?  Center(child: Text(t("Your cart is empty", "Таны сагс хоосон байна")))
              : ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (ctx, index) {
                    final item = items[index];

                    return Card(
                      margin: const EdgeInsets.all(10),
                      child: ListTile(
                        leading: Image.network(
                          item.image ?? "",
                          width: 50,
                          height: 50,
                          errorBuilder: (c, e, s) =>
                              const Icon(Icons.image_not_supported),
                        ),
                        title: Text(item.title ?? ""),
                        subtitle: Text("${t("Quantity", "Тоо")}: ${item.count}"),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () => provider.decreaseItem(item),
                              icon: const Icon(Icons.remove),
                            ),
                            IconButton(
                              onPressed: () => provider.increaseItem(item),
                              icon: const Icon(Icons.add),
                            ),
                            IconButton(
                              onPressed: () => provider.updateCart(item),
                              icon: const Icon(Icons.delete),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

          // -------------------------------------------
          //  BOTTOM PAY BAR
          // -------------------------------------------
          bottomNavigationBar: items.isEmpty
              ? null
              : Container(
                  height: 60,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${t("Total", "Нийт")}: \$${provider.getTotal().toStringAsFixed(2)}",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      // ------------------------------------------------------
                      //             BUY ALL BUTTON + LOGIN CHECK
                      // ------------------------------------------------------
                      ElevatedButton(
                        onPressed: () {
                          // 🔐 LOGIN CHECK ADDED
                          if (!provider.isLoggedIn) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => LoginPage(),
                              ),
                            );
                            return;
                          }

                          // Payment confirmed (fake)
                          showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: Text(t("Confirm Purchase",
                                  "Худалдан авалтыг баталгаажуулах")),
                              content: Text(
                                "${t("Buy all items for", "Бүх зүйлсийг худалдаж авах")}: \$${provider.getTotal().toStringAsFixed(2)} ?",
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: Text(t("Cancel", "Цуцлах")),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(context);

                                    provider.cartItems.clear();
                                    

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(t("Purchase successful!",
                                            "Худалдан авалт амжилттай боллоо!")),
                                      ),
                                    );
                                  },
                                  child: Text(t("Buy", "Худалдаж авах")),
                                ),
                              ],
                            ),
                          );
                        },
                        child: Text(
                          t("Buy All", "Бүгдийг худалдаж авах"),
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}
