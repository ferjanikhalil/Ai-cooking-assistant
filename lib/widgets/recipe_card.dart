import 'package:flutter/material.dart';
import '../models/recipe.dart';
import '../screens/recipe_details_screen.dart';

/// RecipeCard - Reusable widget to display recipe in grid/list
/// Shows recipe image, title, cooking time, and servings
/// 
/// Data Passing:
/// When tapped, navigates to RecipeDetailsScreen and passes the Recipe object
/// using Navigator.push with MaterialPageRoute arguments
class RecipeCard extends StatelessWidget {
  final Recipe recipe;
  
  const RecipeCard({
    super.key,
    required this.recipe,
  });
  
  @override
  Widget build(BuildContext context) {
    return Card(
      // Material elevation for shadow effect
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,  // Clip image to card shape
      child: InkWell(
        // Make card tappable with ripple effect
        onTap: () {
          // Navigate to RecipeDetailsScreen and pass recipe object
          // The recipe data flows: RecipeCard → Navigator → RecipeDetailsScreen
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => RecipeDetailsScreen(recipe: recipe),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Recipe image
            _buildImage(),
            
            // Recipe information
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Recipe title
                    Text(
                      recipe.title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,              // Limit to 2 lines
                      overflow: TextOverflow.ellipsis,  // Add ... if too long
                    ),
                    
                    const Spacer(),
                    
                    // Time and servings info
                    _buildMetadata(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  /// Build recipe image with loading and error handling
  /// Uses Hero widget for smooth transition animation to details screen
  Widget _buildImage() {
    return AspectRatio(
      aspectRatio: 16 / 9,  // Standard image aspect ratio
      child: Hero(
        tag: 'recipe-${recipe.id}',  // Unique tag for Hero animation
        child: recipe.image.isNotEmpty
            ? Image.network(
                recipe.image,
                fit: BoxFit.cover,       // Cover entire area
                loadingBuilder: (context, child, loadingProgress) {
                  // Show loading indicator while image loads
                  if (loadingProgress == null) return child;
                  return Center(
                    child: CircularProgressIndicator(
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                          : null,
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  // Show placeholder if image fails to load
                  return Container(
                    color: Colors.grey[300],
                    child: const Icon(
                      Icons.restaurant,
                      size: 48,
                      color: Colors.grey,
                    ),
                  );
                },
              )
            : Container(
                // Placeholder for missing image
                color: Colors.grey[300],
                child: const Icon(
                  Icons.restaurant,
                  size: 48,
                  color: Colors.grey,
                ),
              ),
      ),
    );
  }
  
  /// Build metadata row (time and servings)
  Widget _buildMetadata(BuildContext context) {
    return Row(
      children: [
        // Cooking time
        Icon(
          Icons.access_time,
          size: 14,
          color: Colors.grey[600],
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            '${recipe.readyInMinutes} min',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey[600],
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        
        const SizedBox(width: 8),
        
        // Servings
        Icon(
          Icons.people,
          size: 14,
          color: Colors.grey[600],
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            '${recipe.servings}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey[600],
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
