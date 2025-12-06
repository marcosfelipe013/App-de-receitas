import 'package:flutter/material.dart';
import '../models/recipe.dart';

class RecipeTile extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback? onTap;
  final Widget? trailing;

  const RecipeTile({required this.recipe, this.onTap, this.trailing, super.key});

  @override
  Widget build(BuildContext context) {
    final imageWidget = (recipe.localPath.isNotEmpty)
        ? Image.network(recipe.localPath, width: 80, height: 80, fit: BoxFit.cover, errorBuilder: (_,__,___) => const Icon(Icons.broken_image))
        : (recipe.imageUrl.isNotEmpty
            ? Image.network(recipe.imageUrl, width: 80, height: 80, fit: BoxFit.cover, errorBuilder: (_,__,___) => const Icon(Icons.broken_image))
            : Container(width: 80, height: 80, color: Colors.grey[200], child: const Icon(Icons.photo, size: 36)));

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      child: ListTile(
        leading: imageWidget,
        title: Text(recipe.title),
        subtitle: Text(recipe.ingredients.take(3).join(', '), maxLines: 2, overflow: TextOverflow.ellipsis),
        trailing: trailing,
        onTap: onTap,
      ),
    );
  }
}


