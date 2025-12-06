import 'package:flutter/material.dart';
import '../services/hive_service.dart';

class FavoritesProvider extends ChangeNotifier {
  List<int> _favIds = [];
  List<int> get favIds => _favIds;

  void loadForUser(String email) {
    // Carrega favoritos do Hive para memória
    _favIds = HiveService.getFavoritesForUser(email);
    notifyListeners();
  }

  bool isFavorite(String email, int recipeId) {
    // Verifica se está favoritado consultando diretamente o Hive
    final list = HiveService.getFavoritesForUser(email);
    return list.contains(recipeId);
  }

  void toggleFavorite(String email, int recipeId) {
    // Adiciona ou remove o id do array e salva no Hive
    final list = HiveService.getFavoritesForUser(email);
    if (list.contains(recipeId)) {
      list.remove(recipeId);
    } else {
      list.add(recipeId);
    }
    HiveService.saveFavoritesForUser(email, list);
    _favIds = list;
    notifyListeners();
  }
}
