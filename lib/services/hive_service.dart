import 'package:hive/hive.dart';

/// Serviço simples para ler/gravar dados no Hive.
/// Versão didática: cada método é direto e com comentários.
class HiveService {
  // Nomes das caixas (boxes) usadas no app
  static const String usersBox = 'users_box';
  static const String recipesBox = 'recipes_box';
  static const String favBox = 'favorites_box';

  /// Abre as três caixas necessárias.
  /// Deve ser chamado no início do app (main).
  static Future<void> init() async {
    await Hive.openBox(usersBox);
    await Hive.openBox(recipesBox);
    await Hive.openBox(favBox);
  }

  // ------------------ USERS ------------------
  /// Salva um usuário. Retorna true se salvou, false se o email já existe
  static bool saveUser(Map<String, dynamic> userMap) {
    try {
      final box = Hive.box(usersBox);
      final emailDynamic = userMap['email'];
      if (emailDynamic == null) return false;
      final String email = emailDynamic.toString();

      // Se já existe, não sobrescreve
      if (box.containsKey(email)) {
        return false;
      }

      box.put(email, userMap);
      return true;
    } catch (e) {
      // Em caso de erro, retornamos false para não quebrar a chamada
      return false;
    }
  }

  /// Retorna o mapa do usuário ou null se não existir.
  static Map<String, dynamic>? getUser(String email) {
    try {
      final box = Hive.box(usersBox);
      final dynamic value = box.get(email);
      if (value == null) return null;
      if (value is Map) {
        return Map<String, dynamic>.from(value);
      }
      // Se o formato não for Map, tenta construir um Map simples
      return {'email': email, 'raw': value.toString()};
    } catch (e) {
      return null;
    }
  }

  // ------------------ RECIPES ------------------
  /// Salva uma receita no Hive. Usa o campo 'id' como chave.
  static void saveRecipe(Map<String, dynamic> recipeMap) {
    try {
      final box = Hive.box(recipesBox);
      final id = recipeMap['id'];
      if (id == null) return;
      final String key = id.toString();
      box.put(key, recipeMap);
    } catch (e) {
      // silencioso: não queremos lançar exceção para o usuário iniciante
    }
  }

  /// Retorna uma receita pelo id ou null se não existir.
  static Map<String, dynamic>? getRecipe(int id) {
    try {
      final box = Hive.box(recipesBox);
      final dynamic value = box.get(id.toString());
      if (value == null) return null;
      if (value is Map) return Map<String, dynamic>.from(value);
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Retorna todas as receitas salvas como lista de Map.
  static List<Map<String, dynamic>> getAllRecipes() {
    final List<Map<String, dynamic>> result = [];
    try {
      final box = Hive.box(recipesBox);
      for (final dynamic v in box.values) {
        if (v is Map) {
          result.add(Map<String, dynamic>.from(v));
        }
      }
    } catch (e) {
      // Em caso de erro, retornamos lista vazia
    }
    return result;
  }

  /// Limpa todas as receitas (usado para sincronização)
  static void clearRecipes() {
    try {
      final box = Hive.box(recipesBox);
      box.clear();
    } catch (e) {
      // ignore
    }
  }

  // ------------------ FAVORITES ------------------
  /// Retorna a lista de IDs favoritados para um email.
  /// Garante que sempre retorna List<int> (pode converter strings antigas).
  static List<int> getFavoritesForUser(String email) {
    try {
      final box = Hive.box(favBox);
      final dynamic value = box.get(email);
      if (value == null) return [];

      final List rawList = (value is List) ? value : [];
      final List<int> result = [];
      for (final item in rawList) {
        try {
          final parsed = int.parse(item.toString());
          result.add(parsed);
        } catch (e) {
          // pula item inválido
        }
      }
      return result;
    } catch (e) {
      return [];
    }
  }

  /// Salva a lista de favoritos do usuário. Salva como List<int> simples.
  static void saveFavoritesForUser(String email, List<int> favIds) {
    try {
      final box = Hive.box(favBox);
      box.put(email, favIds);
    } catch (e) {
      // ignore
    }
  }
}
