import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:shop_app/provider/globalProvider.dart';
import 'package:shop_app/services/product_service.dart';   // ✅ REQUIRED

import 'bags_page.dart';
import 'shop_page.dart';
import 'favorite_page.dart';
import 'profile_page.dart';


class HomePage extends StatefulWidget {
  HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool isLoading = true;

  late List<Widget> pages;

  @override
  void initState() {
    super.initState();
    pages = [
      const ShopPage(),
      BagsPage(),
      const FavoritePage(),
      ProfilePage(),    // 🔥 FIXED
    ];
    loadProducts();
  }

  void loadProducts() async {
    final provider = Provider.of<Global_provider>(context, listen: false);
    final data = await ProductService.fetchProducts();
    provider.setProducts(data);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<Global_provider>(
      builder: (context, provider, child) {
        return Scaffold(
          body: pages[provider.currentIdx],
          bottomNavigationBar: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            currentIndex: provider.currentIdx,
            onTap: provider.changeCurrentIdx,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.shop),
                label: 'Shopping',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.shopping_basket),
                label: 'Bag',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.favorite),
                label: 'Favorite',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
        );
      },
    );
  }
}
