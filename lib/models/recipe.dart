class Recipe {
  int id;
  String title;
  List<String> ingredients;
  String instructions;
  String imageUrl; 
  String localPath; 

  Recipe({
    required this.id,
    required this.title,
    required this.ingredients,
    required this.instructions,
    this.imageUrl = '',
    this.localPath = '',
  });

  factory Recipe.fromMap(Map<String, dynamic> m) => Recipe(
        id: m['id'] is int ? m['id'] : int.parse(m['id'].toString()),
        title: m['title'] ?? '',
        ingredients: (m['ingredients'] as List?)?.map((e) => e.toString()).toList() ?? [],
        instructions: m['instructions'] ?? '',
        imageUrl: m['imageUrl'] ?? '',
        localPath: m['localPath'] ?? '',
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'ingredients': ingredients,
        'instructions': instructions,
        'imageUrl': imageUrl,
        'localPath': localPath,
      };
}
