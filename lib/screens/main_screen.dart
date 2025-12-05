import 'package:flutter/material.dart';
import 'recipe_home_screen.dart';
import 'favorites_screen.dart';
import 'ai_chatbot_screen.dart';
import 'profile_screen.dart';

/// MainScreen - Wrapper screen with bottom navigation bar
/// Manages navigation between Home, Favorites, AI Chatbot, and Profile screens
/// Uses IndexedStack to preserve state of each screen
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  // Current selected index for bottom navigation
  int _selectedIndex = 0;
  
  // List of screens for each tab
  // Using IndexedStack preserves state when switching tabs
  static const List<Widget> _screens = [
    HomeScreen(),           // Index 0: Home/Search
    FavoritesScreen(),      // Index 1: Favorites
    AIChatbotScreen(),      // Index 2: AI Chatbot
    ProfileScreen(),        // Index 3: Profile
  ];
  
  /// Handle bottom navigation tab tap
  /// Updates selected index to show corresponding screen
  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Use IndexedStack to show only the selected screen
      // but keep all screens in memory (preserves scroll position, state, etc.)
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      
      // Bottom navigation bar
      bottomNavigationBar: BottomNavigationBar(
        // Current selected tab
        currentIndex: _selectedIndex,
        
        // Callback when tab is tapped
        onTap: _onItemTapped,
        
        // Visual style
        type: BottomNavigationBarType.fixed,  // Fixed = all labels always shown
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Colors.grey,
        
        // Navigation items
        items: const [
          // Home tab
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),  // Filled icon when selected
            label: 'Home',
            tooltip: 'Search recipes',
          ),
          
          // Favorites tab
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            activeIcon: Icon(Icons.favorite),
            label: 'Favorites',
            tooltip: 'Saved recipes',
          ),
          
          // AI Chatbot tab
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_outlined),
            activeIcon: Icon(Icons.chat),
            label: 'AI Chat',
            tooltip: 'AI Cooking Assistant',
          ),
          
          // Profile tab
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
            tooltip: 'User profile',
          ),
        ],
      ),
    );
  }
}
