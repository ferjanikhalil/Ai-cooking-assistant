import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/recipe.dart';
import '../services/recipe_service.dart';
import '../services/voice_assistant_service.dart';
import '../widgets/recipe_card.dart';

/// HomeScreen - Main screen for recipe search and discovery
/// Features:
/// - Search bar for recipe/ingredient search
/// - Random recipes on initial load
/// - Search results in scrollable grid
/// - Pull-to-refresh functionality
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Service instance for API calls
  final _recipeService = RecipeService();
  
  // Voice assistant service for speech recognition
  final _voiceAssistant = VoiceAssistantService();
  
  // Controller for search input field
  final _searchController = TextEditingController();
  
  // State variables
  List<Recipe> _recipes = [];        // List of recipes to display
  bool _isLoading = false;           // Loading state for API calls
  bool _isSearching = false;         // Whether user is currently searching
  String _errorMessage = '';         // Error message to display
  bool _isListening = false;         // Voice listening state
  
  @override
  void initState() {
    super.initState();
    // Initialize voice assistant
    _initVoiceAssistant();
    // Load random recipes when screen first loads
    _loadRandomRecipes();
  }
  
  /// Initialize voice assistant service
  Future<void> _initVoiceAssistant() async {
    await _voiceAssistant.initialize();
  }
  
  @override
  void dispose() {
    // Clean up controller
    _searchController.dispose();
    // Clean up voice assistant
    _voiceAssistant.dispose();
    super.dispose();
  }
  
  /// Load random recipes for initial display
  /// Called when screen loads and on pull-to-refresh
  Future<void> _loadRandomRecipes() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });
    
    try {
      // Call API to get random recipes
      final recipes = await _recipeService.getRandomRecipes(number: 10);
      
      if (mounted) {
        setState(() {
          _recipes = recipes;
          _isLoading = false;
          _isSearching = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Failed to load recipes: ${e.toString()}';
        });
      }
    }
  }
  
  /// Search recipes based on user query
  /// Triggered when user presses search or submits form
  Future<void> _searchRecipes() async {
    final query = _searchController.text.trim();
    
    // Don't search if query is empty
    if (query.isEmpty) {
      _loadRandomRecipes();
      return;
    }
    
    setState(() {
      _isLoading = true;
      _isSearching = true;
      _errorMessage = '';
    });
    
    try {
      // Call API with search query
      final recipes = await _recipeService.searchRecipes(query, number: 20);
      
      if (mounted) {
        setState(() {
          _recipes = recipes;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Search failed: ${e.toString()}';
        });
      }
    }
  }
  
  /// Handle voice search
  /// 
  /// Voice Search Flow:
  /// 1. Request microphone permission
  /// 2. Start listening to user's voice
  /// 3. Convert speech to text in real-time
  /// 4. Update search field with recognized text
  /// 5. Automatically search when user stops speaking
  Future<void> _startVoiceSearch() async {
    // Check if speech recognition is available
    final available = await _voiceAssistant.isAvailable();
    if (!available) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Speech recognition not available on this device'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    // Request microphone permission
    final hasPermission = await _voiceAssistant.hasPermission();
    if (!hasPermission) {
      final status = await _voiceAssistant.requestPermission();
      if (status != PermissionStatus.granted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Microphone permission required for voice search'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }
    }

    // Start listening
    setState(() {
      _isListening = true;
    });

    final success = await _voiceAssistant.startListening(
      onResult: (text) {
        // Update UI with recognized text in real-time
        if (mounted) {
          setState(() {
            _searchController.text = text;
          });
        }
      },
      onComplete: (text) {
        // When user stops speaking, perform search
        if (mounted) {
          setState(() {
            _isListening = false;
            _searchController.text = text;
          });
          
          // Automatically search with voice query
          if (text.isNotEmpty) {
            _searchRecipes();
          }
        }
      },
    );

    if (!success) {
      if (mounted) {
        setState(() {
          _isListening = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to start voice recognition'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
  
  /// Stop voice listening
  Future<void> _stopVoiceSearch() async {
    await _voiceAssistant.stopListening();
    setState(() {
      _isListening = false;
    });
  }
  
  /// Clear search and return to random recipes
  void _clearSearch() {
    _searchController.clear();
    _loadRandomRecipes();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // AppBar with title
      appBar: AppBar(
        title: const Text('AI Cooking Assistant'),
        centerTitle: true,
        elevation: 0,
      ),
      
      body: Column(
        children: [
          // Search bar section
          _buildSearchBar(),
          
          // Content area (recipes or loading/error states)
          Expanded(
            child: _buildContent(),
          ),
        ],
      ),
    );
  }
  
  /// Build search bar widget
  /// Contains text field, search button, and clear button
  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
      child: Row(
        children: [
          // Search input field
          Expanded(
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search recipes or ingredients...',
                prefixIcon: const Icon(Icons.search),
                // Show clear button when text is entered
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: _clearSearch,
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
              // Trigger search when user presses enter/done
              onSubmitted: (_) => _searchRecipes(),
              // Update UI when text changes (for clear button visibility)
              onChanged: (_) => setState(() {}),
            ),
          ),
          
          const SizedBox(width: 8),
          
          // Voice search button
          ElevatedButton(
            onPressed: _isLoading
                ? null
                : (_isListening ? _stopVoiceSearch : _startVoiceSearch),
            style: ElevatedButton.styleFrom(
              shape: const CircleBorder(),
              padding: const EdgeInsets.all(12),
              backgroundColor: _isListening ? Colors.red : null,
            ),
            child: Icon(
              _isListening ? Icons.mic : Icons.mic_none,
              color: _isListening ? Colors.white : null,
            ),
          ),
          
          const SizedBox(width: 8),
          
          // Search button
          ElevatedButton(
            onPressed: _isLoading ? null : _searchRecipes,
            style: ElevatedButton.styleFrom(
              shape: const CircleBorder(),
              padding: const EdgeInsets.all(12),
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.search),
          ),
        ],
      ),
    );
  }
  
  /// Build main content area
  /// Shows loading indicator, error message, or recipe grid
  Widget _buildContent() {
    // Show error message if API call failed
    if (_errorMessage.isNotEmpty) {
      return _buildErrorState();
    }
    
    // Show loading indicator during API call
    if (_isLoading && _recipes.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }
    
    // Show empty state if no recipes found
    if (_recipes.isEmpty) {
      return _buildEmptyState();
    }
    
    // Show recipes in scrollable grid
    return _buildRecipeGrid();
  }
  
  /// Build error state UI
  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red[300],
            ),
            const SizedBox(height: 16),
            Text(
              'Oops! Something went wrong',
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _isSearching ? _searchRecipes : _loadRandomRecipes,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
  
  /// Build empty state UI
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.restaurant_menu,
              size: 64,
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No recipes found',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Try a different search term',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  /// Build recipe grid with pull-to-refresh
  Widget _buildRecipeGrid() {
    return RefreshIndicator(
      // Pull down to refresh recipes
      onRefresh: _isSearching ? _searchRecipes : _loadRandomRecipes,
      child: GridView.builder(
        // Grid configuration: 2 columns on mobile
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,              // 2 columns
          childAspectRatio: 0.75,         // Card height/width ratio
          crossAxisSpacing: 16,           // Horizontal space between cards
          mainAxisSpacing: 16,            // Vertical space between cards
        ),
        itemCount: _recipes.length,
        itemBuilder: (context, index) {
          final recipe = _recipes[index];
          // Use custom RecipeCard widget to display each recipe
          return RecipeCard(recipe: recipe);
        },
      ),
    );
  }
}
