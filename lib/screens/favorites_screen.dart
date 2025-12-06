import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/recipe_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/recipe_tile.dart';
import 'recipe_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final favProv = Provider.of<FavoritesProvider>(context);
    final recipeProv = Provider.of<RecipeProvider>(context);

    if (!auth.isAuthenticated) {
      return Scaffold(
        appBar: AppBar(title: const Text('Favoritos')),
        body: const Center(child: Text('Faça login para ver seus favoritos')),
      );
    }

    favProv.loadForUser(auth.currentEmail!);
    final favs = favProv.favIds.map((id) => recipeProv.getById(id)).where((r) => r.id != -1).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Favoritos')),
      body: favs.isEmpty
          ? const Center(child: Text('Nenhuma receita favoritada'))
          : ListView.builder(
              itemCount: favs.length,
              itemBuilder: (_, i) {
                final r = favs[i];
                return RecipeTile(
                  recipe: r,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RecipeDetailScreen(recipeId: r.id))),
                  trailing: IconButton(icon: const Icon(Icons.remove_circle_outline), onPressed: () {
                    favProv.toggleFavorite(auth.currentEmail!, r.id);
                  }),
                );
              },
            ),
    );
  }
}
