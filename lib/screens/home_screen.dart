import 'package:flutter/material.dart';
import 'main_screen.dart';

/// Home screen shown after successful authentication
/// Immediately redirects to MainScreen with bottom navigation
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Return MainScreen which has the bottom navigation
    return const MainScreen();
  }
}
