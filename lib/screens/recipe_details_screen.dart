import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../services/favorites_service.dart';

/// RecipeDetailsScreen displays comprehensive information about a recipe
/// 
/// Data Flow:
/// 1. Recipe object is passed via Navigator.push from RecipeCard
/// 2. Constructor receives the Recipe object as required parameter
/// 3. Build method accesses recipe properties to display UI
/// 
/// UI Structure:
/// - Hero animation for smooth image transition
/// - Scrollable content with image, details, ingredients, and instructions
/// - Floating action button for saving to favorites
class RecipeDetailsScreen extends StatefulWidget {
  /// The recipe to display details for
  /// Passed from previous screen using Navigator arguments
  final Recipe recipe;

  const RecipeDetailsScreen({
    Key? key,
    required this.recipe,
  }) : super(key: key);

  @override
  State<RecipeDetailsScreen> createState() => _RecipeDetailsScreenState();
}

class _RecipeDetailsScreenState extends State<RecipeDetailsScreen> {
  final FavoritesService _favoritesService = FavoritesService();
  bool _isFavorite = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _checkFavoriteStatus();
  }

  /// Check if recipe is already in favorites
  /// Called when screen loads
  Future<void> _checkFavoriteStatus() async {
    final isFav = await _favoritesService.isFavorite(widget.recipe.id);
    if (mounted) {
      setState(() {
        _isFavorite = isFav;
      });
    }
  }

  /// Toggle favorite status with Firestore integration
  /// 
  /// Process:
  /// 1. Show loading state
  /// 2. Add/remove from Firestore
  /// 3. Update local state
  /// 4. Show confirmation
  Future<void> _toggleFavorite() async {
    setState(() {
      _isLoading = true;
    });

    try {
      if (_isFavorite) {
        // Remove from favorites
        await _favoritesService.removeFromFavorites(widget.recipe.id);
      } else {
        // Add to favorites
        await _favoritesService.addToFavorites(widget.recipe);
      }

      if (mounted) {
        setState(() {
          _isFavorite = !_isFavorite;
          _isLoading = false;
        });

        // Show snackbar confirmation
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isFavorite
                  ? '${widget.recipe.title} added to favorites!'
                  : 'Removed from favorites',
            ),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            action: _isFavorite
                ? null
                : SnackBarAction(
                    label: 'UNDO',
                    onPressed: () {
                      _favoritesService.addToFavorites(widget.recipe);
                      setState(() => _isFavorite = true);
                    },
                  ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  /// Remove HTML tags from summary text
  String _cleanHtmlText(String? html) {
    if (html == null) return '';
    return html
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'");
  }

  @override
  Widget build(BuildContext context) {
    final recipe = widget.recipe;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Collapsible app bar with recipe image
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                recipe.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  shadows: [
                    Shadow(
                      offset: Offset(0, 1),
                      blurRadius: 3,
                      color: Colors.black54,
                    ),
                  ],
                ),
              ),
              background: Hero(
                tag: 'recipe-${recipe.id}',
                child: Image.network(
                  recipe.image,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[300],
                      child: const Icon(
                        Icons.restaurant,
                        size: 80,
                        color: Colors.grey,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),

          // Scrollable content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Recipe metadata (time, servings, dietary info)
                  _buildMetadataSection(recipe),
                  
                  const SizedBox(height: 24),
                  
                  // Summary/Description
                  if (recipe.summary != null) ...[
                    const Text(
                      'About This Recipe',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _cleanHtmlText(recipe.summary),
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey[700],
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Ingredients section
                  _buildIngredientsSection(recipe),
                  
                  const SizedBox(height: 24),
                  
                  // Instructions section
                  _buildInstructionsSection(recipe),
                  
                  const SizedBox(height: 24),
                  
                  // Source link if available
                  if (recipe.sourceUrl != null)
                    _buildSourceSection(recipe.sourceUrl!),
                  
                  const SizedBox(height: 80), // Space for FAB
                ],
              ),
            ),
          ),
        ],
      ),
      
      // Floating action button for favorites
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isLoading ? null : _toggleFavorite,
        icon: _isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Icon(_isFavorite ? Icons.favorite : Icons.favorite_border),
        label: Text(
          _isLoading
              ? 'Saving...'
              : _isFavorite
                  ? 'Saved'
                  : 'Save to Favorites',
        ),
        backgroundColor: _isFavorite ? Colors.red : null,
      ),
    );
  }

  /// Build metadata chips (cooking time, servings, dietary tags)
  Widget _buildMetadataSection(Recipe recipe) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildChip(
          Icons.timer_outlined,
          '${recipe.readyInMinutes} min',
          Colors.blue,
        ),
        _buildChip(
          Icons.people_outline,
          '${recipe.servings} servings',
          Colors.green,
        ),
        if (recipe.vegetarian == true)
          _buildChip(Icons.eco_outlined, 'Vegetarian', Colors.orange),
        if (recipe.vegan == true)
          _buildChip(Icons.spa_outlined, 'Vegan', Colors.purple),
        if (recipe.glutenFree == true)
          _buildChip(Icons.grain_outlined, 'Gluten Free', Colors.brown),
      ],
    );
  }

  /// Build individual metadata chip
  Widget _buildChip(IconData icon, String label, Color color) {
    return Chip(
      avatar: Icon(icon, size: 18, color: color),
      label: Text(label),
      backgroundColor: color.withValues(alpha: 0.1),
      side: BorderSide(color: color.withValues(alpha: 0.3)),
    );
  }

  /// Build ingredients list section
  Widget _buildIngredientsSection(Recipe recipe) {
    if (recipe.ingredients == null || recipe.ingredients!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Ingredients',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: recipe.ingredients!.asMap().entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check,
                        size: 16,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        entry.value,
                        style: const TextStyle(fontSize: 15),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  /// Build cooking instructions section
  Widget _buildInstructionsSection(Recipe recipe) {
    if (recipe.instructions == null || recipe.instructions!.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Instructions',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Detailed instructions not available for this recipe.',
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey[600],
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Instructions',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...recipe.instructions!.asMap().entries.map((entry) {
          final stepNumber = entry.key + 1;
          final step = entry.value;
          
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Step number badge
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '$stepNumber',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Step text
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      step,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }

  /// Build source link section
  Widget _buildSourceSection(String sourceUrl) {
    return Card(
      elevation: 2,
      child: ListTile(
        leading: const Icon(Icons.link, color: Colors.blue),
        title: const Text('View Original Recipe'),
        subtitle: Text(
          sourceUrl,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: const Icon(Icons.open_in_new),
        onTap: () {
          // TODO: Launch URL in browser
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Open: $sourceUrl')),
          );
        },
      ),
    );
  }
}
