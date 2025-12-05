import 'package:flutter/material.dart';
import '../services/favorites_service.dart';
import '../models/recipe.dart';
import '../widgets/recipe_card.dart';

/// FavoritesScreen - Display user's favorite/saved recipes from Firestore
/// 
/// Firestore Integration:
/// - Uses StreamBuilder for real-time updates
/// - Listens to changes in user's favorites collection
/// - Automatically rebuilds UI when favorites change
/// 
/// Data Flow:
/// 1. StreamBuilder subscribes to FavoritesService.getFavoritesStream()
/// 2. Firestore sends snapshots whenever data changes
/// 3. StreamBuilder rebuilds with new data
/// 4. UI updates automatically (no manual refresh needed)
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favoritesService = FavoritesService();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
        centerTitle: true,
        actions: [
          // Optional: Clear all favorites button
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            tooltip: 'Clear all favorites',
            onPressed: () => _showClearConfirmation(context, favoritesService),
          ),
        ],
      ),
      body: StreamBuilder<List<Recipe>>(
        // Subscribe to favorites stream from Firestore
        // This creates a persistent connection that sends updates
        stream: favoritesService.getFavoritesStream(),
        builder: (context, snapshot) {
          // Handle loading state
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          // Handle error state
          if (snapshot.hasError) {
            return Center(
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
                    'Error loading favorites',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${snapshot.error}',
                    style: TextStyle(color: Colors.grey[600]),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          // Get favorites list from snapshot
          final favorites = snapshot.data ?? [];

          // Show empty state if no favorites
          if (favorites.isEmpty) {
            return _buildEmptyState(context);
          }

          // Display favorites in grid
          return RefreshIndicator(
            onRefresh: () async {
              // Pull-to-refresh (though StreamBuilder auto-updates)
              // This is more for user feedback
              await Future.delayed(const Duration(milliseconds: 500));
            },
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.75,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: favorites.length,
                itemBuilder: (context, index) {
                  final recipe = favorites[index];
                  
                  // Wrap RecipeCard with Dismissible for swipe-to-delete
                  return Dismissible(
                    key: Key('favorite-${recipe.id}'),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 16),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.delete, color: Colors.white, size: 32),
                          SizedBox(height: 4),
                          Text(
                            'Remove',
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                    confirmDismiss: (direction) async {
                      // Show confirmation dialog before removing
                      return await _showRemoveConfirmation(
                        context,
                        recipe.title,
                      );
                    },
                    onDismissed: (direction) async {
                      // Remove from Firestore
                      try {
                        await favoritesService.removeFromFavorites(recipe.id);
                        
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${recipe.title} removed'),
                              action: SnackBarAction(
                                label: 'UNDO',
                                onPressed: () {
                                  // Re-add to favorites
                                  favoritesService.addToFavorites(recipe);
                                },
                              ),
                            ),
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Error removing recipe: $e'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    },
                    child: RecipeCard(recipe: recipe),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  /// Build empty state UI when no favorites exist
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.favorite_border,
              size: 80,
              color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 24),
            Text(
              'No Favorites Yet',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Start saving recipes you love!\nTap the heart icon on any recipe to add it here.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () {
                // Navigate to home tab
                Navigator.of(context).pop();
              },
              icon: const Icon(Icons.search),
              label: const Text('Discover Recipes'),
            ),
          ],
        ),
      ),
    );
  }

  /// Show confirmation dialog before removing recipe
  Future<bool?> _showRemoveConfirmation(
    BuildContext context,
    String recipeName,
  ) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove from Favorites?'),
        content: Text('Remove "$recipeName" from your favorites?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('REMOVE'),
          ),
        ],
      ),
    );
  }

  /// Show confirmation dialog before clearing all favorites
  void _showClearConfirmation(
    BuildContext context,
    FavoritesService service,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Favorites?'),
        content: const Text(
          'This will remove all recipes from your favorites. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await service.clearAllFavorites();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('All favorites cleared'),
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('CLEAR ALL'),
          ),
        ],
      ),
    );
  }
}
