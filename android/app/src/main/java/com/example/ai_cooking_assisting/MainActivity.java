package com.example.ai_cooking_assisting;

import android.os.Bundle;
import androidx.annotation.NonNull;
import io.flutter.embedding.android.FlutterActivity;
import io.flutter.embedding.engine.FlutterEngine;
import io.flutter.plugins.GeneratedPluginRegistrant;

/**
 * MainActivity - Java implementation for Flutter app
 * 
 * Flutter Engine Integration:
 * - Extends FlutterActivity (Flutter's base activity class)
 * - Provides lifecycle methods for Flutter engine
 * - Handles plugin registration automatically via GeneratedPluginRegistrant
 * 
 * Firebase Integration:
 * - Firebase is initialized via FlutterFire (firebase_core package)
 * - No manual initialization needed in Java (handled by Flutter)
 * - google-services.json provides configuration
 * 
 * Android-Specific Code Placement:
 * 1. Method Channels: Override configureFlutterEngine() to add platform channels
 * 2. Permissions: Add to AndroidManifest.xml (already configured)
 * 3. Native Features: Create platform channels here
 * 4. Lifecycle Events: Override onCreate, onResume, onPause, onDestroy
 * 5. Intent Handling: Override onNewIntent()
 * 
 * Example Method Channel:
 * ```java
 * new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), "channel_name")
 *     .setMethodCallHandler((call, result) -> {
 *         if (call.method.equals("methodName")) {
 *             // Handle method call from Flutter
 *             result.success("response");
 *         }
 *     });
 * ```
 */
public class MainActivity extends FlutterActivity {
    
    /**
     * Called when the Flutter engine is being configured
     * 
     * This is the main entry point for registering plugins and platform channels
     * GeneratedPluginRegistrant automatically registers all Flutter plugins:
     * - firebase_core
     * - firebase_auth
     * - cloud_firestore
     * - speech_to_text
     * - permission_handler
     * - http
     * 
     * Override this method to add custom platform channels or native integrations
     * 
     * @param flutterEngine The Flutter engine instance
     */
    @Override
    public void configureFlutterEngine(@NonNull FlutterEngine flutterEngine) {
        super.configureFlutterEngine(flutterEngine);
        
        // Register all generated plugins (Firebase, etc.)
        // This line is crucial - it connects Flutter plugins to Android
        GeneratedPluginRegistrant.registerWith(flutterEngine);
        
        // Add custom platform channels here if needed
        // Example:
        // new MethodChannel(flutterEngine.getDartExecutor().getBinaryMessenger(), "com.example/channel")
        //     .setMethodCallHandler((call, result) -> {
        //         // Handle platform-specific calls from Flutter
        //     });
    }
    
    /**
     * Called when the activity is first created
     * 
     * Use this for initialization that needs to happen before Flutter starts
     * Firebase initialization is automatic via FlutterFire plugin
     * 
     * @param savedInstanceState Bundle containing activity's saved state
     */
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        
        // Firebase is automatically initialized by FlutterFire plugin
        // No manual FirebaseApp.initializeApp() needed
        
        // Add custom initialization here if needed
        // Example: Initialize third-party SDKs, configure app-wide settings, etc.
    }
    
    /**
     * Called when the activity is resumed
     * 
     * Use this for tasks that should happen when app comes to foreground
     */
    @Override
    protected void onResume() {
        super.onResume();
        
        // Add resume logic here if needed
        // Example: Resume sensors, refresh data, etc.
    }
    
    /**
     * Called when the activity is paused
     * 
     * Use this to pause ongoing operations when app goes to background
     */
    @Override
    protected void onPause() {
        super.onPause();
        
        // Add pause logic here if needed
        // Example: Pause sensors, save state, etc.
    }
    
    /**
     * Called when the activity is destroyed
     * 
     * Use this for cleanup operations
     */
    @Override
    protected void onDestroy() {
        super.onDestroy();
        
        // Add cleanup logic here if needed
        // Example: Close connections, release resources, etc.
    }
}
