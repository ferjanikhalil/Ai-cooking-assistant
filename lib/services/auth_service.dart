import 'package:firebase_auth/firebase_auth.dart';

/// Service class to handle all Firebase Authentication operations
/// Provides methods for login, registration, logout, and user state management
class AuthService {
  // FirebaseAuth instance - singleton that manages authentication state
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Get the current authenticated user
  /// Returns null if no user is signed in
  User? get currentUser => _auth.currentUser;

  /// Stream of authentication state changes
  /// Emits a new User object whenever auth state changes (login/logout)
  /// Useful for listening to real-time authentication status
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Register a new user with email and password
  /// 
  /// Parameters:
  /// - email: User's email address
  /// - password: User's password (minimum 6 characters required by Firebase)
  /// - name: User's display name
  /// 
  /// Returns: UserCredential containing user info on success
  /// Throws: FirebaseAuthException on failure (e.g., email already in use)
  Future<UserCredential> registerWithEmailPassword({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      // Create user account with Firebase Authentication
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // Update the user's display name
      await userCredential.user?.updateDisplayName(name.trim());
      
      // Reload user to get updated profile
      await userCredential.user?.reload();
      
      return userCredential;
    } on FirebaseAuthException catch (e) {
      // Re-throw Firebase-specific exceptions with error codes
      throw e;
    } catch (e) {
      // Catch any other unexpected errors
      throw Exception('Registration failed: ${e.toString()}');
    }
  }

  /// Sign in existing user with email and password
  /// 
  /// Parameters:
  /// - email: User's registered email address
  /// - password: User's password
  /// 
  /// Returns: UserCredential containing user info on success
  /// Throws: FirebaseAuthException on failure (e.g., wrong password, user not found)
  Future<UserCredential> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    try {
      // Authenticate user with Firebase
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      
      return userCredential;
    } on FirebaseAuthException catch (e) {
      // Re-throw Firebase-specific exceptions
      throw e;
    } catch (e) {
      // Catch any other unexpected errors
      throw Exception('Sign in failed: ${e.toString()}');
    }
  }

  /// Sign out the current user
  /// 
  /// This will trigger authStateChanges stream to emit null
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw Exception('Sign out failed: ${e.toString()}');
    }
  }

  /// Get user-friendly error message from FirebaseAuthException
  /// 
  /// Converts Firebase error codes into readable messages for users
  String getErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email.';
      case 'wrong-password':
        return 'Wrong password provided.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'weak-password':
        return 'Password should be at least 6 characters.';
      case 'operation-not-allowed':
        return 'Email/password accounts are not enabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      default:
        return 'An error occurred: ${e.message}';
    }
  }
}
