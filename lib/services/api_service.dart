import 'package:http/http.dart' as http;
import 'dart:convert';

// api_service.dart
class ApiService {
  static const String baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  /// Busca receitas da API TheMealDB 
  /// Retorna até 20 receitas de diferentes categorias (dados originais da API)
  Future<List<Map<String, dynamic>>> fetchAllRecipes() async {
    try {
      final List<Map<String, dynamic>> allRecipes = [];
      
      // Categorias para diversificar receitas
      final categories = ['Seafood', 'Pasta', 'Breakfast', 'Dessert', 'Chicken'];
      
      for (var category in categories) {
        try {
          final url = Uri.parse('$baseUrl/filter.php?c=$category');
          final response = await http.get(url).timeout(const Duration(seconds: 10));
          
          if (response.statusCode == 200) {
            final data = jsonDecode(response.body);
            final meals = data['meals'] as List?;
            
            if (meals != null) {
              for (var meal in meals.take(4)) { // 4 por categoria = 20 receitas
                final detailUrl = Uri.parse('$baseUrl/lookup.php?i=${meal['idMeal']}');
                final detailResponse = await http.get(detailUrl).timeout(const Duration(seconds: 10));
                
                if (detailResponse.statusCode == 200) {
                  final detailData = jsonDecode(detailResponse.body);
                  final mealDetails = detailData['meals'][0];
                  
                  // Extrai ingredientes
                  final ingredients = <String>[];
                  for (int i = 1; i <= 20; i++) {
                    final ingredient = mealDetails['strIngredient$i'];
                    if (ingredient != null && ingredient.toString().isNotEmpty) {
                      final measure = mealDetails['strMeasure$i'] ?? '';
                      ingredients.add('$measure $ingredient'.trim());
                    }
                  }
                  // Mantém os dados originais (sem tradução)
                  final rawTitle = mealDetails['strMeal'] ?? '';
                  final rawInstructions = mealDetails['strInstructions'] ?? '';

                  allRecipes.add({
                    'id': mealDetails['idMeal'],
                    'title': rawTitle,
                    'ingredients': ingredients,
                    'instructions': rawInstructions,
                    'imageUrl': mealDetails['strMealThumb'] ?? '',
                    'localPath': '',
                    'category': category, // categoria original em inglês
                  });
                }
              }
            }
          }
        } catch (e) {
          // Log erro silenciosamente (em produção)
        }
      }
      
      // Se conseguiu receitas, retorna
      if (allRecipes.isNotEmpty) {
        return allRecipes;
      }
      
      // Fallback: retorna receitas padrão se API falhar
      return _getDefaultRecipesPT();
    } catch (e) {
      // Log erro silenciosamente (em produção)
      return _getDefaultRecipesPT();
    }
  }
  // Nota: funções de tradução foram removidas para manter os dados puros da API.

  /// Receitas padrão em português como fallback
  /// Fallback: receitas em inglês caso a API falhe
  List<Map<String, dynamic>> _getDefaultRecipesPT() {
    return [
      {
        'id': 1,
        'title': 'Carrot Cake',
        'ingredients': [
          '3 medium carrots',
          '4 eggs',
          '1 cup vegetable oil',
          '2 cups sugar',
          '3 cups flour',
          '1 tbsp baking powder'
        ],
        'instructions': 'Blend carrots, eggs and oil. Mix with sugar, flour and baking powder. Bake at 180°C for ~40 minutes.',
        'imageUrl': '',
        'localPath': '',
        'category': 'Dessert',
      },
      {
        'id': 2,
        'title': 'Chicken Stroganoff',
        'ingredients': [
          '500g chicken breast strips',
          '1 chopped onion',
          '2 cloves garlic',
          '200g mushrooms (optional)',
          '2 tbsp ketchup',
          '1 tbsp mustard',
          '1 can heavy cream',
          'salt and pepper'
        ],
        'instructions': 'Sauté onion and garlic, add chicken until browned. Add mushrooms, ketchup and mustard. Mix cream off heat. Serve with rice.',
        'imageUrl': '',
        'localPath': '',
        'category': 'Chicken',
      },
      {
        'id': 3,
        'title': 'Caesar Salad',
        'ingredients': [
          '1 romaine lettuce',
          '50g grated parmesan',
          'croutons',
          '1 grilled chicken breast (optional)',
          'Caesar dressing'
        ],
        'instructions': 'Assemble lettuce, add sliced chicken, cheese and croutons. Dress and serve.',
        'imageUrl': '',
        'localPath': '',
        'category': 'Vegetarian',
      },
      {
        'id': 4,
        'title': 'Peruvian Ceviche',
        'ingredients': [
          '400g white fish (cubed)',
          'juice of 6 limes',
          '1 red onion sliced',
          'chili to taste',
          'cilantro',
          'salt to taste'
        ],
        'instructions': 'Marinate fish in lime juice for 10–15 minutes. Mix onion, chili and cilantro. Serve cold.',
        'imageUrl': '',
        'localPath': '',
        'category': 'Seafood',
      },
      {
        'id': 5,
        'title': 'Fresh Guacamole',
        'ingredients': [
          '3 ripe avocados',
          '1 chopped tomato',
          '1/2 chopped onion',
          'juice of 1 lime',
          'cilantro',
          'salt and pepper'
        ],
        'instructions': 'Mash avocado, mix tomato, onion, lime and cilantro. Season to taste. Serve with chips.',
        'imageUrl': '',
        'localPath': '',
        'category': 'Vegetarian',
      },
      {
        'id': 6,
        'title': 'Chili con Carne',
        'ingredients': [
          '500g ground beef',
          '1 chopped onion',
          '2 cloves garlic',
          '1 chopped bell pepper',
          '2 chopped tomatoes',
          'red beans (optional)',
          'chili powder, cumin, salt'
        ],
        'instructions': 'Sauté onion and garlic, brown the meat. Add pepper and tomato, season with chili and cumin. Cook until done; add beans if using.',
        'imageUrl': '',
        'localPath': '',
        'category': 'Beef',
      },
    ];
  }
}
