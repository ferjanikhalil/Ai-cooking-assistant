import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/recipe.dart';

/// Service class to handle all recipe API operations
/// Uses Spoonacular API (free tier: 150 requests/day)
class RecipeService {
  // Spoonacular API key - Get yours from: https://spoonacular.com/food-api
  static const String _apiKey = 'YOUR_SPOONACULAR_API_KEY_HERE';
  static const String _baseUrl = 'https://api.spoonacular.com';
  
  /// Search recipes by query (name or ingredients)
  /// 
  /// Parameters:
  /// - query: Search term (recipe name or ingredients)
  /// - number: Number of results to return (default: 10)
  /// 
  /// Returns: List of Recipe objects
  /// Throws: Exception if API call fails
  Future<List<Recipe>> searchRecipes(String query, {int number = 10}) async {
    try {
      // Build the API endpoint URL with query parameters
      final url = Uri.parse(
        '$_baseUrl/recipes/complexSearch?'
        'query=$query&'
        'number=$number&'
        'addRecipeInformation=true&'  // Get detailed info
        'fillIngredients=true&'        // Include ingredients
        'apiKey=$_apiKey'
      );

      // Make HTTP GET request
      final response = await http.get(url);

      // Check if request was successful (status code 200)
      if (response.statusCode == 200) {
        // Parse JSON response
        final data = json.decode(response.body);
        
        // Extract results array from response
        final List<dynamic> results = data['results'] as List<dynamic>;
        
        // Convert each JSON object to Recipe model
        return results.map((json) => Recipe.fromJson(json)).toList();
      } else {
        // Handle API errors
        throw Exception('Failed to load recipes: ${response.statusCode}');
      }
    } catch (e) {
      // Catch network errors or parsing errors
      throw Exception('Error searching recipes: $e');
    }
  }

  /// Get random recipes for homepage
  /// 
  /// Parameters:
  /// - number: Number of random recipes (default: 10)
  /// 
  /// Returns: List of random Recipe objects
  Future<List<Recipe>> getRandomRecipes({int number = 10}) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/recipes/random?'
        'number=$number&'
        'apiKey=$_apiKey'
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<dynamic> recipes = data['recipes'] as List<dynamic>;
        return recipes.map((json) => Recipe.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load random recipes');
      }
    } catch (e) {
      throw Exception('Error getting random recipes: $e');
    }
  }

  /// Search recipes by ingredients
  /// 
  /// Parameters:
  /// - ingredients: Comma-separated list of ingredients
  /// - number: Number of results
  /// 
  /// Example: searchByIngredients('chicken,rice,tomato')
  Future<List<Recipe>> searchByIngredients(
    String ingredients, {
    int number = 10,
  }) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/recipes/findByIngredients?'
        'ingredients=$ingredients&'
        'number=$number&'
        'ranking=1&'  // Maximize used ingredients
        'apiKey=$_apiKey'
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Recipe.fromJson(json)).toList();
      } else {
        throw Exception('Failed to search by ingredients');
      }
    } catch (e) {
      throw Exception('Error searching by ingredients: $e');
    }
  }

  /// Get recipe details by ID
  /// 
  /// Useful for viewing full recipe information
  Future<Recipe> getRecipeDetails(int recipeId) async {
    try {
      final url = Uri.parse(
        '$_baseUrl/recipes/$recipeId/information?'
        'apiKey=$_apiKey'
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Recipe.fromJson(data);
      } else {
        throw Exception('Failed to load recipe details');
      }
    } catch (e) {
      throw Exception('Error getting recipe details: $e');
    }
  }
}
