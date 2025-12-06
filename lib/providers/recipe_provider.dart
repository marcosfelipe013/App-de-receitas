import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../services/api_service.dart';
import '../services/hive_service.dart';

class RecipeProvider extends ChangeNotifier {
  final ApiService api = ApiService();

  List<Recipe> _recipes = [];
  List<Recipe> get recipes => _recipes;

  Future<void> initAndLoad() async {
    final hiveList = HiveService.getAllRecipes();

    if (hiveList.isEmpty) {
      final raw = await api.fetchAllRecipes();
      for (final r in raw) {
        HiveService.saveRecipe(r);
      }
    }

    final loaded = HiveService.getAllRecipes();
    final List<Recipe> temp = [];
    for (final m in loaded) {
      try {
        temp.add(Recipe.fromMap(m));
      } catch (_) {
      }
    }
    _recipes = temp;
    notifyListeners();
  }

  Future<void> forceRefresh() async {
    HiveService.clearRecipes();

    final raw = await api.fetchAllRecipes();
    for (final r in raw) {
      HiveService.saveRecipe(r);
    }

    final loaded = HiveService.getAllRecipes();
    final List<Recipe> temp = [];
    for (final m in loaded) {
      try {
        temp.add(Recipe.fromMap(m));
      } catch (_) {
      }
    }
    _recipes = temp;
    notifyListeners();
  }

  Recipe getById(int id) {
    for (final r in _recipes) {
      if (r.id == id) return r;
    }
    return Recipe(
      id: -1,
      title: 'Receita não encontrada',
      ingredients: [],
      instructions: '',
      imageUrl: '',
      localPath: '',
    );
  }

  void updateImageUrl(int id, String imageUrl) {
    final r = getById(id);
    if (r.id == -1) return;
    r.imageUrl = imageUrl;
    HiveService.saveRecipe(r.toMap());
    notifyListeners();
  }

  void updateLocalPath(int id, String localPath) {
    final r = getById(id);
    if (r.id == -1) return;
    r.localPath = localPath;
    HiveService.saveRecipe(r.toMap());
    notifyListeners();
  }
}
