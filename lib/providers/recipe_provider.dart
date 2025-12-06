import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../services/api_service.dart';
import '../services/hive_service.dart';

class RecipeProvider extends ChangeNotifier {
  final ApiService api = ApiService();

  List<Recipe> _recipes = [];
  List<Recipe> get recipes => _recipes;
  /// Inicializa a lista de receitas.
  /// - Se já há receitas no Hive, carrega elas.
  /// - Se não há, busca da API e salva no Hive.
  Future<void> initAndLoad() async {
    final hiveList = HiveService.getAllRecipes();

    if (hiveList.isEmpty) {
      // Não há cache: pede à API e salva cada receita
      final raw = await api.fetchAllRecipes();
      for (final r in raw) {
        HiveService.saveRecipe(r);
      }
    }

    // Carrega do Hive para a memória (sempre usando um loop simples)
    final loaded = HiveService.getAllRecipes();
    final List<Recipe> temp = [];
    for (final m in loaded) {
      try {
        temp.add(Recipe.fromMap(m));
      } catch (_) {
        // pula item inválido
      }
    }
    _recipes = temp;
    notifyListeners();
  }

  /// Força sincronização: limpa cache e re-busca da API (dados originais)
  Future<void> forceRefresh() async {
    // 1) Limpa as receitas salvas
    HiveService.clearRecipes();

    // 2) Busca na API
    final raw = await api.fetchAllRecipes();
    for (final r in raw) {
      HiveService.saveRecipe(r);
    }

    // 3) Recarrega em memória
    final loaded = HiveService.getAllRecipes();
    final List<Recipe> temp = [];
    for (final m in loaded) {
      try {
        temp.add(Recipe.fromMap(m));
      } catch (_) {
        // pula item inválido
      }
    }
    _recipes = temp;
    notifyListeners();
  }

  Recipe getById(int id) {
    for (final r in _recipes) {
      if (r.id == id) return r;
    }
    // Se não encontrar, retorna um objeto simples indicando erro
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
