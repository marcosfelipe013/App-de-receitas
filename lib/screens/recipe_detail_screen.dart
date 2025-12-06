import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';

import '../providers/recipe_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/auth_provider.dart';
import '../models/recipe.dart';

class RecipeDetailScreen extends StatefulWidget {
  final int recipeId;
  const RecipeDetailScreen({required this.recipeId, super.key});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  final imageUrlCtrl = TextEditingController();

  @override
  void dispose() {
    imageUrlCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final recipeProv = Provider.of<RecipeProvider>(context);
    final favProv = Provider.of<FavoritesProvider>(context);
    final auth = Provider.of<AuthProvider>(context, listen: false);

    final Recipe recipe = recipeProv.getById(widget.recipeId);
    if (recipe.id == -1) {
      return const Scaffold(
        body: Center(child: Text('Receita não encontrada')),
      );
    }

    final isFav = favProv.favIds.contains(recipe.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(recipe.title),
        actions: [
          IconButton(
            icon: Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              color: isFav ? Colors.red : null,
            ),
            onPressed: () {
              if (!auth.isAuthenticated) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Faça login para favoritar')),
                );
                return;
              }
              favProv.toggleFavorite(auth.currentEmail!, recipe.id);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            // ================= IMAGEM =================
            recipe.localPath.isNotEmpty
                ? Image.memory(
                    Uri.parse(recipe.localPath).data!.contentAsBytes(),
                    height: 220,
                    fit: BoxFit.cover,
                  )
                : (recipe.imageUrl.isNotEmpty
                    ? Image.network(
                        recipe.imageUrl,
                        height: 220,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            const Icon(Icons.broken_image, size: 80),
                      )
                    : Container(
                        height: 220,
                        color: Colors.grey[200],
                        child: const Icon(Icons.photo, size: 80),
                      )),

            const SizedBox(height: 12),

            const Text(
              'Ingredientes',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            ...recipe.ingredients.map((ing) => Text('• $ing')),

            const SizedBox(height: 12),

            const Text(
              'Modo de preparo',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(recipe.instructions),

            const SizedBox(height: 18),
            const Divider(),
            const SizedBox(height: 8),

            // ================= URL =================
            const Text('Colar URL da imagem (ex.: https://...):'),
            TextField(
              controller: imageUrlCtrl,
              decoration: const InputDecoration(hintText: 'https://...'),
            ),
            const SizedBox(height: 8),

            ElevatedButton(
              onPressed: () {
                final url = imageUrlCtrl.text.trim();
                if (url.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Cole uma URL válida')),
                  );
                  return;
                }
                recipeProv.updateImageUrl(recipe.id, url);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Imagem salva (URL)')),
                );
              },
              child: const Text('Salvar URL da imagem'),
            ),

            const SizedBox(height: 8),

            // ================= UPLOAD DO COMPUTADOR =================
            ElevatedButton.icon(
              icon: const Icon(Icons.upload),
              label: const Text('Salvar imagem do dispositivo'),
              onPressed: () async {
                final result =
                    await FilePicker.platform.pickFiles(type: FileType.image);

                if (result == null || result.files.single.bytes == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Nenhuma imagem selecionada')),
                  );
                  return;
                }

                final bytes = result.files.single.bytes!;
                final base64Image = base64Encode(bytes);
                final base64Final = 'data:image/png;base64,$base64Image';

                recipeProv.updateLocalPath(recipe.id, base64Final);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content:
                        Text('Imagem salva no navegador (funciona offline)'),
                  ),
                );
              },
            ),

            const SizedBox(height: 16),

            // ================= REMOVER IMAGEM =================
            if (recipe.localPath.isNotEmpty || recipe.imageUrl.isNotEmpty)
              ElevatedButton.icon(
                icon: const Icon(Icons.delete),
                label: const Text('Remover imagem'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                ),
                onPressed: () {
                  recipeProv.updateImageUrl(recipe.id, '');
                  recipeProv.updateLocalPath(recipe.id, '');
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Imagem removida')),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
