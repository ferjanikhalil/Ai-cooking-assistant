# Authentication Screens Documentation

## Overview
This document explains the LoginScreen and RegisterScreen implementation with Firebase Authentication, including all widgets, validation logic, and navigation patterns.

---

## File Structure

```
lib/
├── main.dart                    # App entry point with auth state management
├── firebase_options.dart         # Firebase configuration
├── screens/
│   ├── login_screen.dart        # Login authentication screen
│   ├── register_screen.dart     # User registration screen
│   └── home_screen.dart         # Post-authentication home screen
└── services/
    └── auth_service.dart        # Firebase Auth service layer
```

---

## 1. AuthService (`lib/services/auth_service.dart`)

### Purpose
Centralized service to handle all Firebase Authentication operations. Separates business logic from UI.

### Key Components

#### **FirebaseAuth Instance**
```dart
final FirebaseAuth _auth = FirebaseAuth.instance;
```
- Singleton instance managing authentication state
- Persists across app lifecycle

#### **Methods**

**`registerWithEmailPassword()`**
- Creates new user account
- Updates display name
- Parameters: email, password, name
- Returns: `UserCredential` on success
- Throws: `FirebaseAuthException` on failure

**`signInWithEmailPassword()`**
- Authenticates existing user
- Parameters: email, password
- Returns: `UserCredential` on success

**`signOut()`**
- Signs out current user
- Triggers `authStateChanges` stream

**`authStateChanges`**
- Stream that emits User object when auth state changes
- Used for real-time authentication monitoring

**`getErrorMessage()`**
- Converts Firebase error codes to user-friendly messages
- Handles: user-not-found, wrong-password, email-already-in-use, etc.

---

## 2. LoginScreen (`lib/screens/login_screen.dart`)

### Widgets Explained

#### **StatefulWidget**
```dart
class LoginScreen extends StatefulWidget
```
- Uses StatefulWidget because UI changes based on user input and loading state
- State includes: form data, loading status, password visibility

#### **Form & GlobalKey**
```dart
final _formKey = GlobalKey<FormState>();
```
- `Form` widget wraps all input fields for centralized validation
- `GlobalKey` provides access to form state from anywhere
- Calling `_formKey.currentState!.validate()` validates all fields at once

#### **TextEditingController**
```dart
final _emailController = TextEditingController();
final _passwordController = TextEditingController();
```
- Manages text input state
- Allows reading current text: `_emailController.text`
- Allows clearing: `_emailController.clear()`
- **Must dispose** in `dispose()` method to prevent memory leaks

#### **TextFormField - Email**
```dart
TextFormField(
  controller: _emailController,
  keyboardType: TextInputType.emailAddress,
  textInputAction: TextInputAction.next,
  validator: _validateEmail,
  decoration: InputDecoration(...),
)
```
- **controller**: Links to `_emailController` for text management
- **keyboardType**: Shows email-optimized keyboard (includes @)
- **textInputAction**: Shows "next" button, moves to password field
- **validator**: Function called during validation
- **decoration**: Visual styling (label, hint, prefix icon, border)

#### **TextFormField - Password**
```dart
TextFormField(
  obscureText: _obscurePassword,
  suffixIcon: IconButton(
    icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility),
    onPressed: () { setState(() { _obscurePassword = !_obscurePassword; }); },
  ),
)
```
- **obscureText**: Hides password characters (shows dots)
- **suffixIcon**: Toggle button to show/hide password
- **setState()**: Rebuilds widget with new `_obscurePassword` value
- **onFieldSubmitted**: Triggers login when user presses "done"

#### **Validation Logic**

**Email Validation**
```dart
String? _validateEmail(String? value) {
  if (value == null || value.isEmpty) return 'Please enter your email';
  final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
  if (!emailRegex.hasMatch(value)) return 'Please enter a valid email';
  return null; // null = validation passed
}
```
- Returns `String` (error message) if invalid
- Returns `null` if valid
- Regex pattern checks: username@domain.extension format

**Password Validation**
```dart
String? _validatePassword(String? value) {
  if (value == null || value.isEmpty) return 'Please enter your password';
  if (value.length < 6) return 'Password must be at least 6 characters';
  return null;
}
```
- Checks minimum length (Firebase requires 6+ characters)
- Can be extended with complexity requirements

#### **ElevatedButton - Login**
```dart
ElevatedButton(
  onPressed: _isLoading ? null : _handleLogin,
  child: _isLoading
      ? CircularProgressIndicator()
      : Text('Login'),
)
```
- **onPressed**: Set to `null` when loading (disables button)
- **Conditional child**: Shows spinner during loading, text otherwise
- Prevents multiple simultaneous login attempts

#### **Navigation to Register**
```dart
Navigator.of(context).push(
  MaterialPageRoute(builder: (context) => const RegisterScreen()),
);
```
- `Navigator.push`: Adds RegisterScreen to navigation stack
- User can press back button to return to login
- `MaterialPageRoute`: Standard material design page transition

### Login Flow

1. User enters email and password
2. User presses "Login" button
3. `_handleLogin()` is called:
   - Validates form using `_formKey.currentState!.validate()`
   - Sets `_isLoading = true` (shows spinner, disables button)
   - Calls `authService.signInWithEmailPassword()`
   - If successful: Navigates to home screen using `pushReplacementNamed`
   - If error: Shows SnackBar with error message
   - Finally: Sets `_isLoading = false`

#### **Error Handling**
```dart
try {
  await _authService.signInWithEmailPassword(...);
  Navigator.of(context).pushReplacementNamed('/home');
} on FirebaseAuthException catch (e) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(_authService.getErrorMessage(e)))
  );
}
```
- `try-catch` captures Firebase errors
- `FirebaseAuthException` provides error codes
- `SnackBar` shows temporary message at bottom of screen
- `mounted` check ensures widget still exists before showing UI

---

## 3. RegisterScreen (`lib/screens/register_screen.dart`)

### Additional Components

#### **Name Field**
```dart
TextFormField(
  controller: _nameController,
  textCapitalization: TextCapitalization.words,
  validator: _validateName,
)
```
- **textCapitalization**: Auto-capitalizes first letter of each word
- Stores display name for user profile

#### **Confirm Password Field**
```dart
String? _validateConfirmPassword(String? value) {
  if (value != _passwordController.text) {
    return 'Passwords do not match';
  }
  return null;
}
```
- Compares with password field
- Ensures user typed password correctly

#### **Registration Flow**
1. User enters name, email, password, confirm password
2. All fields validated (including password match)
3. `authService.registerWithEmailPassword()` creates account
4. Display name updated in Firebase
5. Success SnackBar shown
6. Navigate to home screen

#### **Back to Login**
```dart
TextButton(
  onPressed: () => Navigator.of(context).pop(),
  child: const Text('Login'),
)
```
- `Navigator.pop()`: Removes current screen from stack
- Returns to previous screen (LoginScreen)

---

## 4. Main App (`lib/main.dart`)

### Authentication State Management

#### **StreamBuilder**
```dart
StreamBuilder(
  stream: authService.authStateChanges,
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return CircularProgressIndicator(); // Loading
    }
    if (snapshot.hasData) {
      return HomeScreen(); // User logged in
    } else {
      return LoginScreen(); // User logged out
    }
  },
)
```

**How It Works:**
1. **Listens to authStateChanges stream** - Real-time auth monitoring
2. **While connecting** - Shows loading indicator
3. **If user exists** (`snapshot.hasData`) - Shows HomeScreen
4. **If no user** - Shows LoginScreen
5. **Automatic updates** - Stream emits when user logs in/out

#### **Named Routes**
```dart
routes: {
  '/login': (context) => const LoginScreen(),
  '/home': (context) => const HomeScreen(),
}
```
- Defines named routes for easy navigation
- Called with: `Navigator.pushReplacementNamed('/home')`

#### **pushReplacementNamed vs push**
```dart
Navigator.pushReplacementNamed('/home')  // Replaces current screen
Navigator.push(...)                      // Adds to stack
```
- **pushReplacementNamed**: Removes login from stack after successful auth
  - User can't press back to return to login
  - Used after login/register success
- **push**: Keeps previous screen in stack
  - User can press back
  - Used when navigating to register from login

---

## 5. Navigation Patterns

### Login → Register → Login
```
LoginScreen
    ↓ (push)
RegisterScreen
    ↓ (pop)
LoginScreen
```
- User can go back and forth
- Navigation stack maintained

### Login → Home (Success)
```
LoginScreen
    ↓ (pushReplacementNamed)
HomeScreen
```
- Login screen removed from stack
- Back button doesn't return to login

### Register → Home (Success)
```
RegisterScreen
    ↓ (pushReplacementNamed)
HomeScreen
```
- Both login and register removed from stack

### Home → Login (Logout)
```
HomeScreen
    ↓ (pushReplacementNamed)
LoginScreen
```
- Home screen removed
- User must log in again

---

## 6. Material Design Widgets Used

### **Scaffold**
- Provides basic material design layout
- Contains: AppBar, body, floatingActionButton

### **AppBar**
- Top bar with title and actions
- `centerTitle: true` centers the title

### **SafeArea**
- Ensures content doesn't go under notches/status bars

### **SingleChildScrollView**
- Makes content scrollable
- Prevents overflow when keyboard appears

### **Form**
- Groups form fields
- Enables batch validation

### **TextFormField**
- Material design text input
- Built-in validation support
- Customizable decoration

### **ElevatedButton**
- Filled button with elevation shadow
- Primary action button

### **OutlinedButton**
- Button with border, no fill
- Secondary action button

### **TextButton**
- Flat text-only button
- Tertiary actions

### **CircularProgressIndicator**
- Material spinner animation
- Shows loading state

### **SnackBar**
- Temporary message at bottom
- Used for errors and success messages

### **Card**
- Elevated container with rounded corners
- Material design surface

---

## 7. State Management Concepts

### **setState()**
```dart
setState(() {
  _isLoading = true;
});
```
- Notifies Flutter to rebuild widget
- Only changes inside `setState` trigger rebuild
- Must be called on StatefulWidget

### **mounted Check**
```dart
if (mounted) {
  setState(() { ... });
}
```
- Ensures widget still exists in tree
- Prevents errors when async operations complete after navigation
- Important for async operations

### **dispose()**
```dart
@override
void dispose() {
  _emailController.dispose();
  _passwordController.dispose();
  super.dispose();
}
```
- Clean up resources when widget destroyed
- Prevents memory leaks
- Must call `super.dispose()` last

---

## 8. Firebase Authentication Flow

### Registration
1. User fills form → Validates locally
2. Calls `createUserWithEmailAndPassword()`
3. Firebase creates account
4. Updates display name with `updateDisplayName()`
5. Auth state changes → Stream emits User
6. StreamBuilder detects user → Shows HomeScreen

### Login
1. User fills form → Validates locally
2. Calls `signInWithEmailAndPassword()`
3. Firebase verifies credentials
4. Auth state changes → Stream emits User
5. StreamBuilder detects user → Shows HomeScreen

### Logout
1. User presses logout button
2. Calls `signOut()`
3. Auth state changes → Stream emits null
4. StreamBuilder detects no user → Shows LoginScreen

---

## 9. Error Handling

### Common Firebase Errors
- **user-not-found**: Email not registered
- **wrong-password**: Incorrect password
- **email-already-in-use**: Email already registered
- **invalid-email**: Malformed email address
- **weak-password**: Password < 6 characters
- **too-many-requests**: Rate limit exceeded

### User Feedback
- **SnackBar**: Shows error/success messages
- **Form validation**: Prevents submission of invalid data
- **Loading indicators**: Shows operation in progress
- **Disabled buttons**: Prevents duplicate submissions

---

## 10. Testing the Screens

### Before Running
1. Complete Firebase setup with `flutterfire configure`
2. Ensure `firebase_options.dart` has real API keys
3. Enable Email/Password authentication in Firebase Console

### Test Scenarios

**Registration:**
1. ✅ Valid registration with all fields
2. ❌ Empty fields
3. ❌ Invalid email format
4. ❌ Password < 6 characters
5. ❌ Passwords don't match
6. ❌ Email already exists

**Login:**
1. ✅ Valid credentials
2. ❌ Wrong password
3. ❌ Unregistered email
4. ❌ Empty fields
5. ❌ Invalid email format

**Navigation:**
1. ✅ Login → Register → Back to Login
2. ✅ Successful login → Home (can't go back)
3. ✅ Successful register → Home (can't go back)
4. ✅ Home → Logout → Login

---

## Summary

The authentication system provides:
- ✅ **Secure Firebase authentication**
- ✅ **Real-time auth state management**
- ✅ **Comprehensive input validation**
- ✅ **User-friendly error messages**
- ✅ **Material Design UI**
- ✅ **Proper navigation flow**
- ✅ **Loading states**
- ✅ **Password visibility toggle**
- ✅ **Separation of concerns** (UI vs business logic)
