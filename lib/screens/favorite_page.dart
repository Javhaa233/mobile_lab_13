import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shop_app/provider/globalProvider.dart';

class FavoritePage extends StatelessWidget {
  const FavoritePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<Global_provider>(
      builder: (context, provider, child) {
        
        final favorites =
            provider.products.where((e) => e.isFavorite).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text("Favorites"),
          ),
          body: favorites.isEmpty
              ? const Center(child: Text("No favorites yet"))
              : ListView.builder(
                  itemCount: favorites.length,
                  itemBuilder: (ctx, i) {
                    final item = favorites[i];

                    return ListTile(
                      leading: Image.network(item.image ?? ""),
                      title: Text(item.title ?? ""),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () {
                      provider.toggleFavorite(item);
},

                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}
