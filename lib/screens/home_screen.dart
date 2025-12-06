import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/recipe_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/favorites_provider.dart';
import '../widgets/recipe_tile.dart';
import 'recipe_detail_screen.dart';
import 'favorites_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final favProv = Provider.of<FavoritesProvider>(context, listen: false);
    if (auth.isAuthenticated) favProv.loadForUser(auth.currentEmail!);
  }

  @override
  Widget build(BuildContext context) {
    final recipeProv = Provider.of<RecipeProvider>(context);
    final favProv = Provider.of<FavoritesProvider>(context);
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Receitas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Sincronizar receitas',
            onPressed: () async {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Sincronizando receitas...')),
              );
              await recipeProv.forceRefresh();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Receitas atualizadas!')),
              );
            },
          ),
          IconButton(icon: const Icon(Icons.favorite), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FavoritesScreen()))),
          IconButton(icon: const Icon(Icons.logout), onPressed: () {
            auth.logout();
            Navigator.popUntil(context, (route) => route.isFirst);
          }),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => await recipeProv.initAndLoad(),
        child: ListView.builder(
          itemCount: recipeProv.recipes.length,
          itemBuilder: (_, i) {
            final r = recipeProv.recipes[i];
            final isFav = favProv.favIds.contains(r.id);
            return RecipeTile(
              recipe: r,
              trailing: IconButton(
                icon: Icon(isFav ? Icons.favorite : Icons.favorite_border, color: isFav ? Colors.red : null),
                onPressed: () {
                  if (!auth.isAuthenticated) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Faça login para favoritar')));
                    return;
                  }
                  favProv.toggleFavorite(auth.currentEmail!, r.id);
                },
              ),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RecipeDetailScreen(recipeId: r.id))),
            );
          },
        ),
      ),
    );
  }
}
