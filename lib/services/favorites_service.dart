import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/recipe.dart';

/// Service class for managing user favorites with Firebase Firestore
/// 
/// Firestore Structure:
/// users/
///   {userId}/
///     favorites/
///       {recipeId}/
///         - Recipe data (id, title, image, etc.)
///         - savedAt timestamp
/// 
/// This structure allows:
/// 1. User-specific favorites (isolated by userId)
/// 2. Real-time updates with StreamBuilder
/// 3. Easy querying and removal
class FavoritesService {
  // Firestore instance - handles database operations
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Auth instance - gets current user ID
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Get current user's ID
  /// Returns null if user is not authenticated
  String? get _userId => _auth.currentUser?.uid;

  /// Reference to user's favorites collection in Firestore
  /// Path: users/{userId}/favorites
  CollectionReference? get _favoritesCollection {
    if (_userId == null) return null;
    return _firestore.collection('users').doc(_userId).collection('favorites');
  }

  /// Add recipe to favorites
  /// 
  /// Process:
  /// 1. Check if user is authenticated
  /// 2. Create document with recipeId as document ID
  /// 3. Store recipe data + timestamp
  /// 4. Firestore auto-syncs to cloud
  /// 
  /// Throws: Exception if user not logged in
  Future<void> addToFavorites(Recipe recipe) async {
    if (_favoritesCollection == null) {
      throw Exception('User not authenticated');
    }

    try {
      // Use recipe ID as document ID to prevent duplicates
      await _favoritesCollection!.doc(recipe.id.toString()).set({
        ...recipe.toJson(),
        'savedAt': FieldValue.serverTimestamp(), // Server timestamp for consistency
      });
    } catch (e) {
      throw Exception('Failed to add to favorites: $e');
    }
  }

  /// Remove recipe from favorites
  /// 
  /// Simply deletes the document from Firestore
  /// If document doesn't exist, delete() silently succeeds
  Future<void> removeFromFavorites(int recipeId) async {
    if (_favoritesCollection == null) {
      throw Exception('User not authenticated');
    }

    try {
      await _favoritesCollection!.doc(recipeId.toString()).delete();
    } catch (e) {
      throw Exception('Failed to remove from favorites: $e');
    }
  }

  /// Check if recipe is in favorites
  /// 
  /// Useful for showing correct icon state (filled vs outlined heart)
  /// Returns false if user not authenticated or recipe not found
  Future<bool> isFavorite(int recipeId) async {
    if (_favoritesCollection == null) return false;

    try {
      final doc = await _favoritesCollection!.doc(recipeId.toString()).get();
      return doc.exists;
    } catch (e) {
      return false;
    }
  }

  /// Get all favorites as a Stream
  /// 
  /// Stream Benefits:
  /// 1. Real-time updates - UI updates automatically when data changes
  /// 2. Efficient - only sends changes (not full dataset each time)
  /// 3. Works with StreamBuilder widget for reactive UI
  /// 
  /// Returns: Stream<List<Recipe>>
  /// The stream emits new list whenever favorites collection changes
  /// 
  /// Usage with StreamBuilder:
  /// ```dart
  /// StreamBuilder<List<Recipe>>(
  ///   stream: favoritesService.getFavoritesStream(),
  ///   builder: (context, snapshot) {
  ///     if (snapshot.hasData) {
  ///       final recipes = snapshot.data!;
  ///       // Build UI with recipes
  ///     }
  ///   },
  /// )
  /// ```
  Stream<List<Recipe>> getFavoritesStream() {
    if (_favoritesCollection == null) {
      // Return empty stream if not authenticated
      return Stream.value([]);
    }

    // snapshots() returns Stream<QuerySnapshot>
    // We transform it to Stream<List<Recipe>>
    return _favoritesCollection!
        .orderBy('savedAt', descending: true) // Most recent first
        .snapshots()
        .map((querySnapshot) {
          // Convert each document to Recipe
          return querySnapshot.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return Recipe.fromJson(data);
          }).toList();
        });
  }

  /// Get favorites as one-time fetch (Future instead of Stream)
  /// 
  /// Use this when you don't need real-time updates
  /// More efficient for one-time operations
  Future<List<Recipe>> getFavorites() async {
    if (_favoritesCollection == null) return [];

    try {
      final querySnapshot = await _favoritesCollection!
          .orderBy('savedAt', descending: true)
          .get();

      return querySnapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Recipe.fromJson(data);
      }).toList();
    } catch (e) {
      throw Exception('Failed to fetch favorites: $e');
    }
  }

  /// Get count of favorites
  /// 
  /// Useful for displaying "X favorites" in UI
  Future<int> getFavoritesCount() async {
    if (_favoritesCollection == null) return 0;

    try {
      final querySnapshot = await _favoritesCollection!.get();
      return querySnapshot.docs.length;
    } catch (e) {
      return 0;
    }
  }

  /// Clear all favorites
  /// 
  /// Deletes all documents in favorites collection
  /// Useful for testing or "clear all" feature
  Future<void> clearAllFavorites() async {
    if (_favoritesCollection == null) return;

    try {
      final querySnapshot = await _favoritesCollection!.get();
      
      // Batch delete for efficiency
      final batch = _firestore.batch();
      for (var doc in querySnapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      throw Exception('Failed to clear favorites: $e');
    }
  }
}
