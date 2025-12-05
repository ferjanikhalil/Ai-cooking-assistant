/// Recipe model representing a recipe from the API
/// Contains all necessary information to display and work with recipes
class Recipe {
  final int id;
  final String title;
  final String image;
  final int readyInMinutes;
  final int servings;
  final String? summary;
  final List<String>? ingredients;
  final List<String>? instructions;
  final bool? vegetarian;
  final bool? vegan;
  final bool? glutenFree;
  final String? sourceUrl;

  Recipe({
    required this.id,
    required this.title,
    required this.image,
    required this.readyInMinutes,
    required this.servings,
    this.summary,
    this.ingredients,
    this.instructions,
    this.vegetarian,
    this.vegan,
    this.glutenFree,
    this.sourceUrl,
  });

  /// Factory constructor to create Recipe from JSON
  /// Used when parsing API response
  factory Recipe.fromJson(Map<String, dynamic> json) {
    // Parse instructions - can be string or array of steps
    List<String>? instructions;
    if (json['instructions'] != null) {
      if (json['instructions'] is String) {
        // If instructions is a string, split by periods or newlines
        instructions = (json['instructions'] as String)
            .split(RegExp(r'\.|\n'))
            .where((step) => step.trim().isNotEmpty)
            .map((step) => step.trim())
            .toList();
      }
    }
    
    // Alternative: analyzedInstructions array from Spoonacular
    if (json['analyzedInstructions'] != null && 
        (json['analyzedInstructions'] as List).isNotEmpty) {
      final steps = json['analyzedInstructions'][0]['steps'] as List<dynamic>?;
      if (steps != null) {
        instructions = steps
            .map((step) => '${step['number']}. ${step['step']}')
            .toList();
      }
    }

    return Recipe(
      id: json['id'] as int,
      title: json['title'] as String,
      image: json['image'] as String? ?? '',
      readyInMinutes: json['readyInMinutes'] as int? ?? 0,
      servings: json['servings'] as int? ?? 0,
      summary: json['summary'] as String?,
      vegetarian: json['vegetarian'] as bool?,
      vegan: json['vegan'] as bool?,
      glutenFree: json['glutenFree'] as bool?,
      sourceUrl: json['sourceUrl'] as String?,
      // Extract ingredients if available
      ingredients: (json['extendedIngredients'] as List<dynamic>?)
          ?.map((ingredient) => ingredient['original'] as String)
          .toList(),
      instructions: instructions,
    );
  }

  /// Convert Recipe to JSON
  /// Useful for caching or storing favorites
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'image': image,
      'readyInMinutes': readyInMinutes,
      'servings': servings,
      'summary': summary,
      'vegetarian': vegetarian,
      'vegan': vegan,
      'glutenFree': glutenFree,
      'ingredients': ingredients,
      'instructions': instructions,
      'sourceUrl': sourceUrl,
    };
  }
}
