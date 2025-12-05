# API Integration Quick Reference

## Getting Started

### 1. Install HTTP Package
Already added in pubspec.yaml:
```yaml
dependencies:
  http: ^1.2.2
```

### 2. Import Required Packages
```dart
import 'dart:convert';
import 'package:http/http.dart' as http;
```

---

## Making API Requests

### Basic GET Request
```dart
final url = Uri.parse('https://api.example.com/data');
final response = await http.get(url);

if (response.statusCode == 200) {
  final data = json.decode(response.body);
  // Process data
} else {
  throw Exception('Failed: ${response.statusCode}');
}
```

### GET with Query Parameters
```dart
final url = Uri.parse(
  'https://api.example.com/search?'
  'q=flutter&'
  'limit=10&'
  'apiKey=YOUR_KEY'
);
```

### POST Request with Body
```dart
final response = await http.post(
  Uri.parse('https://api.example.com/data'),
  headers: {'Content-Type': 'application/json'},
  body: json.encode({'name': 'value'}),
);
```

---

## JSON Parsing

### Parse JSON to Object
```dart
// JSON: {"id": 1, "name": "Item"}
final data = json.decode(response.body);
final id = data['id'];
final name = data['name'];
```

### Parse JSON Array
```dart
// JSON: [{"id": 1}, {"id": 2}]
final List<dynamic> data = json.decode(response.body);
final items = data.map((json) => Item.fromJson(json)).toList();
```

### Model fromJson
```dart
factory Recipe.fromJson(Map<String, dynamic> json) {
  return Recipe(
    id: json['id'] as int,
    title: json['title'] as String,
    image: json['image'] as String? ?? '',  // Default if null
  );
}
```

---

## Error Handling

### Try-Catch Pattern
```dart
try {
  final response = await http.get(url);
  if (response.statusCode == 200) {
    return parseData(response.body);
  } else {
    throw Exception('API Error: ${response.statusCode}');
  }
} catch (e) {
  throw Exception('Network error: $e');
}
```

### With Loading State
```dart
setState(() { _isLoading = true; });
try {
  final data = await apiCall();
  if (mounted) {
    setState(() {
      _data = data;
      _isLoading = false;
    });
  }
} catch (e) {
  if (mounted) {
    setState(() {
      _error = e.toString();
      _isLoading = false;
    });
  }
}
```

---

## Common Patterns

### Debounced Search
```dart
Timer? _debounce;

void _onSearchChanged(String query) {
  _debounce?.cancel();
  _debounce = Timer(Duration(milliseconds: 500), () {
    _performSearch(query);
  });
}
```

### Pagination
```dart
Future<void> _loadMore() async {
  if (_isLoadingMore) return;
  setState(() { _isLoadingMore = true; });
  
  final moreData = await api.get(page: _currentPage + 1);
  setState(() {
    _items.addAll(moreData);
    _currentPage++;
    _isLoadingMore = false;
  });
}
```

### Caching Results
```dart
Map<String, List<Recipe>> _cache = {};

Future<List<Recipe>> search(String query) async {
  if (_cache.containsKey(query)) {
    return _cache[query]!;
  }
  
  final results = await api.search(query);
  _cache[query] = results;
  return results;
}
```

---

## Spoonacular API Examples

### Search Recipes
```
GET /recipes/complexSearch
?query=pasta
&number=10
&addRecipeInformation=true
&apiKey=YOUR_KEY
```

### Random Recipes
```
GET /recipes/random
?number=10
&apiKey=YOUR_KEY
```

### By Ingredients
```
GET /recipes/findByIngredients
?ingredients=chicken,rice
&number=10
&apiKey=YOUR_KEY
```

### Recipe Details
```
GET /recipes/{id}/information
?apiKey=YOUR_KEY
```

---

## Alternative Free Recipe APIs

### TheMealDB (No Key Required)
```
https://www.themealdb.com/api/json/v1/1/search.php?s=pasta
```

### Edamam (Free Tier)
```
https://api.edamam.com/search?q=pasta&app_id=YOUR_ID&app_key=YOUR_KEY
```

### Recipe Puppy (No Key)
```
http://www.recipepuppy.com/api/?q=pasta
```

---

## Testing Without API

### Mock Service
```dart
class MockRecipeService {
  Future<List<Recipe>> search(String query) async {
    await Future.delayed(Duration(seconds: 1));
    return List.generate(10, (i) => Recipe(
      id: i,
      title: 'Recipe $i',
      image: 'https://via.placeholder.com/300',
    ));
  }
}
```

### Using JSON Files
```dart
// assets/mock_recipes.json
final jsonString = await rootBundle.loadString('assets/mock_recipes.json');
final data = json.decode(jsonString);
```

---

## Best Practices

✅ Always check `response.statusCode` before parsing  
✅ Use `mounted` check before `setState()` in async  
✅ Handle network errors gracefully with try-catch  
✅ Show loading indicators during API calls  
✅ Implement pull-to-refresh for better UX  
✅ Cache results to reduce API calls  
✅ Add timeout to prevent hanging requests  
✅ Use environment variables for API keys  

---

## Common HTTP Status Codes

- `200 OK` - Success
- `400 Bad Request` - Invalid parameters
- `401 Unauthorized` - Invalid API key
- `403 Forbidden` - Access denied
- `404 Not Found` - Resource not found
- `429 Too Many Requests` - Rate limit exceeded
- `500 Internal Server Error` - Server error
