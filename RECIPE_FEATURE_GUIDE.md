# Recipe Search & Navigation Documentation

## Overview
Complete implementation of HomeScreen with recipe search, API integration, and bottom navigation bar.

---

## 📁 File Structure

```
lib/
├── models/
│   └── recipe.dart                    # Recipe data model
├── services/
│   ├── auth_service.dart             # Firebase auth (existing)
│   └── recipe_service.dart           # Recipe API service
├── screens/
│   ├── main_screen.dart              # Bottom navigation wrapper
│   ├── recipe_home_screen.dart       # Recipe search screen
│   ├── favorites_screen.dart         # Saved recipes
│   ├── profile_screen.dart           # User profile
│   └── home_screen.dart              # Entry point (redirects to MainScreen)
└── widgets/
    └── recipe_card.dart              # Reusable recipe card widget
```

---

## 🎯 Features Implemented

### 1. **Recipe Search**
- ✅ Search bar with text input
- ✅ Search by recipe name or ingredients
- ✅ Real-time search on submit
- ✅ Clear button to reset search
- ✅ Loading states during API calls

### 2. **Recipe Display**
- ✅ Grid layout (2 columns)
- ✅ Recipe cards with images
- ✅ Cooking time and servings info
- ✅ Pull-to-refresh functionality
- ✅ Empty and error states

### 3. **Bottom Navigation**
- ✅ Home (Recipe Search)
- ✅ Favorites (Placeholder)
- ✅ Profile (User info + logout)
- ✅ State preservation when switching tabs

---

## 🔧 Components Explained

### **1. Recipe Model** (`models/recipe.dart`)

```dart
class Recipe {
  final int id;
  final String title;
  final String image;
  final int readyInMinutes;
  final int servings;
  // ... more fields
}
```

**Purpose**: Represents recipe data structure
- Matches API response format
- `fromJson()`: Converts API JSON to Recipe object
- `toJson()`: Converts Recipe to JSON (for caching/favorites)

**Key Methods**:
- `factory Recipe.fromJson(Map<String, dynamic> json)` - Creates Recipe from API response
- `Map<String, dynamic> toJson()` - Converts to JSON for storage

---

### **2. RecipeService** (`services/recipe_service.dart`)

**Purpose**: Handles all recipe API operations

#### **API Integration**: Spoonacular API
- Base URL: `https://api.spoonacular.com`
- Free tier: 150 requests/day
- Get API key: https://spoonacular.com/food-api

#### **Methods**:

**`searchRecipes(String query, {int number = 10})`**
```dart
final recipes = await recipeService.searchRecipes('pasta', number: 20);
```
- Searches recipes by name or general query
- Parameters:
  - `query`: Search term
  - `number`: Results count (default: 10)
- Returns: `List<Recipe>`
- Endpoint: `/recipes/complexSearch`

**`getRandomRecipes({int number = 10})`**
```dart
final recipes = await recipeService.getRandomRecipes(number: 10);
```
- Gets random recipes for homepage
- Used on initial load
- Endpoint: `/recipes/random`

**`searchByIngredients(String ingredients, {int number = 10})`**
```dart
final recipes = await recipeService.searchByIngredients('chicken,rice');
```
- Searches by specific ingredients
- Comma-separated ingredient list
- Endpoint: `/recipes/findByIngredients`

**`getRecipeDetails(int recipeId)`**
```dart
final recipe = await recipeService.getRecipeDetails(123);
```
- Gets full recipe information by ID
- Endpoint: `/recipes/{id}/information`

#### **HTTP Request Flow**:
1. Build URL with query parameters
2. Make `http.get()` request
3. Check `response.statusCode`
4. Parse JSON with `json.decode()`
5. Convert to Recipe objects
6. Return list or throw exception

#### **Error Handling**:
- Network errors: Caught and re-thrown with context
- API errors: Status code checked, exception thrown
- Parsing errors: JSON decode failures handled

---

### **3. HomeScreen** (`screens/recipe_home_screen.dart`)

**Purpose**: Main recipe search interface

#### **State Variables**:
```dart
List<Recipe> _recipes = [];           // Current recipes to display
bool _isLoading = false;              // Loading state
bool _isSearching = false;            // Whether actively searching
String _errorMessage = '';            // Error to display
TextEditingController _searchController;  // Search input
```

#### **Lifecycle**:
1. `initState()` - Loads random recipes on screen load
2. User enters search → `_searchRecipes()` called
3. API response → `setState()` updates UI
4. User pulls down → `RefreshIndicator` triggers reload

#### **Key Methods**:

**`_loadRandomRecipes()`**
- Called on initial load and refresh
- Sets `_isLoading = true`
- Calls `recipeService.getRandomRecipes()`
- Updates `_recipes` with results
- Handles errors with `_errorMessage`

**`_searchRecipes()`**
- Gets query from `_searchController.text`
- Validates query (not empty)
- Calls `recipeService.searchRecipes(query)`
- Updates UI with results
- Shows error if API fails

**`_clearSearch()`**
- Clears search controller
- Reloads random recipes
- Resets to initial state

#### **UI Components**:

**Search Bar** (`_buildSearchBar()`):
```dart
TextField(
  controller: _searchController,
  decoration: InputDecoration(
    hintText: 'Search recipes...',
    prefixIcon: Icon(Icons.search),
    suffixIcon: IconButton(icon: Icon(Icons.clear)),
  ),
  onSubmitted: (_) => _searchRecipes(),
)
```
- Rounded borders for modern look
- Clear button appears when text entered
- Submit on "Enter" key press

**Content Area** (`_buildContent()`):
- Error state: Shows error message + retry button
- Loading state: Shows `CircularProgressIndicator`
- Empty state: Shows "No recipes found" message
- Success state: Shows recipe grid

**Recipe Grid** (`_buildRecipeGrid()`):
```dart
GridView.builder(
  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 2,              // 2 columns
    childAspectRatio: 0.75,         // Card height/width
    crossAxisSpacing: 16,           // Horizontal space
    mainAxisSpacing: 16,            // Vertical space
  ),
  itemBuilder: (context, index) => RecipeCard(recipe: _recipes[index]),
)
```
- 2-column grid layout
- Wrapped in `RefreshIndicator` for pull-to-refresh
- Responsive spacing

---

### **4. RecipeCard Widget** (`widgets/recipe_card.dart`)

**Purpose**: Reusable card to display recipe

#### **Structure**:
```
Card
  └─ InkWell (tap handling)
      └─ Column
          ├─ Image (recipe photo)
          └─ Padding
              ├─ Title (recipe name)
              └─ Metadata (time + servings)
```

#### **Image Handling**:
```dart
Image.network(
  recipe.image,
  fit: BoxFit.cover,
  loadingBuilder: (context, child, loadingProgress) {
    // Show progress indicator while loading
  },
  errorBuilder: (context, error, stackTrace) {
    // Show placeholder if image fails
  },
)
```
- `loadingBuilder`: Shows spinner during load
- `errorBuilder`: Shows placeholder icon on error
- `fit: BoxFit.cover`: Fills card area, crops if needed

#### **Metadata Display**:
```dart
Row(
  children: [
    Icon(Icons.access_time),
    Text('${recipe.readyInMinutes} min'),
    Icon(Icons.people),
    Text('${recipe.servings} servings'),
  ],
)
```
- Shows cooking time with clock icon
- Shows servings with people icon
- Uses grey color for subtle look

---

### **5. MainScreen** (`screens/main_screen.dart`)

**Purpose**: Bottom navigation wrapper

#### **IndexedStack Approach**:
```dart
IndexedStack(
  index: _selectedIndex,
  children: [
    HomeScreen(),
    FavoritesScreen(),
    ProfileScreen(),
  ],
)
```

**Why IndexedStack?**
- Preserves state of all screens
- Maintains scroll position when switching tabs
- Keeps search results when navigating away and back
- All screens stay in memory

**Alternative**: Using screens directly would recreate them each time, losing state.

#### **Bottom Navigation**:
```dart
BottomNavigationBar(
  currentIndex: _selectedIndex,
  onTap: (index) => setState(() { _selectedIndex = index; }),
  items: [
    BottomNavigationBarItem(
      icon: Icon(Icons.home_outlined),
      activeIcon: Icon(Icons.home),  // Filled when selected
      label: 'Home',
    ),
    // ... more items
  ],
)
```

**Item States**:
- Unselected: Outlined icon, grey color
- Selected: Filled icon, primary color
- Labels always visible (type: `BottomNavigationBarType.fixed`)

---

## 🌐 API Integration Details

### **HTTP Package Usage**:

```dart
import 'package:http/http.dart' as http;
```

**Making Requests**:
```dart
final url = Uri.parse('$baseUrl/recipes/search?query=pasta&apiKey=$apiKey');
final response = await http.get(url);

if (response.statusCode == 200) {
  final data = json.decode(response.body);
  // Process data
} else {
  throw Exception('API Error: ${response.statusCode}');
}
```

### **JSON Parsing**:

```dart
// API Response:
{
  "results": [
    {
      "id": 123,
      "title": "Pasta Carbonara",
      "image": "https://...",
      "readyInMinutes": 30
    }
  ]
}

// Parsing:
final data = json.decode(response.body);
final List<dynamic> results = data['results'];
final recipes = results.map((json) => Recipe.fromJson(json)).toList();
```

### **Query Parameters**:
```dart
final url = Uri.parse(
  '$baseUrl/recipes/search?'
  'query=$query&'                // Search term
  'number=10&'                   // Results count
  'addRecipeInformation=true&'   // Include details
  'apiKey=$apiKey'               // Authentication
);
```

---

## 🎨 UI/UX Features

### **Loading States**:
- **During API call**: Spinner in search button
- **Initial load**: Center spinner in content area
- **Pull-to-refresh**: Material refresh indicator

### **Error Handling**:
- Network errors → "Oops! Something went wrong"
- Empty results → "No recipes found"
- Includes "Try Again" button

### **Pull-to-Refresh**:
```dart
RefreshIndicator(
  onRefresh: _isSearching ? _searchRecipes : _loadRandomRecipes,
  child: GridView.builder(...),
)
```
- Pull down to refresh current view
- Refreshes search results if searching
- Loads new random recipes if on home

### **Search UX**:
- Clear button appears when typing
- Submit on keyboard "Enter" press
- Search button disabled during loading
- Maintains scroll position on return

---

## 🔄 State Management

### **setState() Pattern**:
```dart
Future<void> _searchRecipes() async {
  setState(() {
    _isLoading = true;  // Update UI immediately
  });
  
  try {
    final recipes = await apiCall();
    if (mounted) {  // Check widget still exists
      setState(() {
        _recipes = recipes;  // Update with results
        _isLoading = false;
      });
    }
  } catch (e) {
    if (mounted) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }
}
```

**Key Points**:
- Always check `mounted` before `setState()` in async operations
- Update loading state at start and end
- Handle errors gracefully

---

## 🚀 Setup & Configuration

### **1. Get Spoonacular API Key**:
1. Go to https://spoonacular.com/food-api
2. Sign up for free account
3. Get API key from dashboard (150 requests/day free)

### **2. Update recipe_service.dart**:
```dart
static const String _apiKey = 'YOUR_ACTUAL_API_KEY_HERE';
```

### **3. Alternative: Use Mock Service**:
Uncomment the mock implementation at the bottom of `recipe_service.dart` to test UI without API calls.

---

## 📱 Testing the App

### **Without API Key** (Mock Data):
1. Uncomment mock `RecipeService` class
2. Comment out real implementation
3. Run app - shows placeholder recipes

### **With API Key**:
1. Add your API key to `_apiKey` constant
2. Run app
3. Test search functionality
4. Monitor API usage in Spoonacular dashboard

### **Test Scenarios**:
- ✅ Search for "pasta" - should return pasta recipes
- ✅ Search for "chicken,rice" - ingredients search
- ✅ Pull down to refresh - loads new random recipes
- ✅ Switch tabs - preserves search results
- ✅ Clear search - returns to random recipes

---

## 🎯 Next Steps (Future Enhancements)

1. **Recipe Details Screen**: Tap card to see full recipe
2. **Favorites Functionality**: Save recipes locally
3. **Voice Search**: Use speech_to_text for voice input
4. **Filters**: Vegetarian, vegan, gluten-free filters
5. **Caching**: Save recipes locally to reduce API calls
6. **Offline Mode**: Show cached recipes when offline

---

## 📊 Summary

✅ **Recipe Search**: Full-text search with real API
✅ **Grid Display**: 2-column responsive layout
✅ **Loading States**: Spinners, error messages, empty states
✅ **Pull-to-Refresh**: Reload recipes with swipe down
✅ **Bottom Navigation**: 3 tabs with state preservation
✅ **Error Handling**: Graceful API error management
✅ **Clean Architecture**: Separated models, services, UI

The app is ready to search and display recipes with a professional UI! 🎉
