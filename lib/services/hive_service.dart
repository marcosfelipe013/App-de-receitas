import 'package:hive/hive.dart';

class HiveService {
  static const String usersBox = 'users_box';
  static const String recipesBox = 'recipes_box';
  static const String favBox = 'favorites_box';

  static Future<void> init() async {
    await Hive.openBox(usersBox);
    await Hive.openBox(recipesBox);
    await Hive.openBox(favBox);
  }

  static bool saveUser(Map<String, dynamic> userMap) {
    try {
      final box = Hive.box(usersBox);
      final emailDynamic = userMap['email'];
      if (emailDynamic == null) return false;
      final String email = emailDynamic.toString();

      if (box.containsKey(email)) {
        return false;
      }

      box.put(email, userMap);
      return true;
    } catch (e) {
      return false;
    }
  }

  static Map<String, dynamic>? getUser(String email) {
    try {
      final box = Hive.box(usersBox);
      final dynamic value = box.get(email);
      if (value == null) return null;
      if (value is Map) {
        return Map<String, dynamic>.from(value);
      }
      return {'email': email, 'raw': value.toString()};
    } catch (e) {
      return null;
    }
  }

  static void saveRecipe(Map<String, dynamic> recipeMap) {
    try {
      final box = Hive.box(recipesBox);
      final id = recipeMap['id'];
      if (id == null) return;
      final String key = id.toString();
      box.put(key, recipeMap);
    } catch (e) {
    }
  }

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
    }
    return result;
  }

  static void clearRecipes() {
    try {
      final box = Hive.box(recipesBox);
      box.clear();
    } catch (e) {
    }
  }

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
        }
      }
      return result;
    } catch (e) {
      return [];
    }
  }

  static void saveFavoritesForUser(String email, List<int> favIds) {
    try {
      final box = Hive.box(favBox);
      box.put(email, favIds);
    } catch (e) {
      // ignore
    }
  }
}
