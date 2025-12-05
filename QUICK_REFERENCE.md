# Quick Reference: Login & Register Screens

## Key Widgets & Their Purpose

### Form Management
| Widget | Purpose |
|--------|---------|
| `Form` | Groups input fields for batch validation |
| `GlobalKey<FormState>` | Access form state to trigger validation |
| `TextEditingController` | Manage text input, read/clear values |

### Input Fields
| Widget | Purpose |
|--------|---------|
| `TextFormField` | Material design text input with validation |
| `validator` | Function that returns error message or null |
| `obscureText` | Hides password characters |
| `keyboardType` | Specifies keyboard type (email, number, etc.) |
| `textInputAction` | Next/Done button behavior |

### Buttons
| Widget | Purpose |
|--------|---------|
| `ElevatedButton` | Primary action (Login, Register) |
| `OutlinedButton` | Secondary action (Create Account) |
| `TextButton` | Tertiary action (Back to Login) |

### Layout
| Widget | Purpose |
|--------|---------|
| `Scaffold` | Basic screen structure |
| `SafeArea` | Avoids notches and system UI |
| `SingleChildScrollView` | Makes content scrollable |
| `Column` | Vertical layout |
| `SizedBox` | Spacing between widgets |

### Feedback
| Widget | Purpose |
|--------|---------|
| `CircularProgressIndicator` | Loading spinner |
| `SnackBar` | Temporary message at bottom |

---

## Navigation Methods

```dart
// Add screen to stack (can go back)
Navigator.push(context, MaterialPageRoute(builder: (context) => Screen()));

// Replace current screen (can't go back)
Navigator.pushReplacementNamed(context, '/home');

// Go back to previous screen
Navigator.pop(context);
```

---

## Validation Pattern

```dart
String? validateField(String? value) {
  if (value == null || value.isEmpty) {
    return 'Error message';  // Shows error
  }
  return null;  // Validation passed
}
```

---

## State Management

```dart
// Update UI
setState(() {
  _variable = newValue;
});

// Check if widget still exists before setState
if (mounted) {
  setState(() { ... });
}

// Clean up resources
@override
void dispose() {
  _controller.dispose();
  super.dispose();
}
```

---

## Firebase Auth Operations

```dart
// Register
await _auth.createUserWithEmailAndPassword(email: email, password: password);

// Login
await _auth.signInWithEmailAndPassword(email: email, password: password);

// Logout
await _auth.signOut();

// Get current user
User? user = _auth.currentUser;

// Listen to auth changes
Stream<User?> authStream = _auth.authStateChanges();
```

---

## Error Handling

```dart
try {
  await authOperation();
} on FirebaseAuthException catch (e) {
  // Handle Firebase errors
  String message = getErrorMessage(e.code);
} catch (e) {
  // Handle other errors
}
```

---

## Common Patterns

### Form Validation
```dart
if (_formKey.currentState!.validate()) {
  // All fields valid, proceed
}
```

### Show Loading
```dart
setState(() { _isLoading = true; });
try {
  await operation();
} finally {
  if (mounted) {
    setState(() { _isLoading = false; });
  }
}
```

### Show Error Message
```dart
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    content: Text('Error message'),
    backgroundColor: Colors.red,
  ),
);
```

### Password Toggle
```dart
IconButton(
  icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility),
  onPressed: () {
    setState(() { _obscure = !_obscure; });
  },
)
```
