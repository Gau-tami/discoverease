// ---------------- FLUTTER & FIREBASE IMPORTS ----------------
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// ---------------- APP FILES ----------------
import 'firebase_options.dart';
import 'login_page.dart';
import 'main_screen.dart';
import 'theme.dart';

// ---------------- APP ENTRY POINT ----------------
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DiscoverEaseApp());
}

// ---------------- ROOT APP WIDGET ----------------
class DiscoverEaseApp extends StatefulWidget {
  const DiscoverEaseApp({super.key});

  @override
  State<DiscoverEaseApp> createState() => _AppInitializerState();
}

// ---------------- APP INITIALIZATION STATE ----------------
class _AppInitializerState extends State<DiscoverEaseApp> {
  late final Future<void> _initFuture;

  @override
  void initState() {
    super.initState();
    _initFuture = _initializeFirebase();
  }

  // ---------------- FIREBASE INITIALIZATION ----------------
  Future<void> _initializeFirebase() async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      // Enable Firestore offline persistence safely after init
      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );
    } catch (e) {
      // Re-throw so FutureBuilder shows error UI
      throw Exception('Firebase initialization failed: $e');
    }
  }

  // ---------------- APP BUILD ----------------
  @override
  Widget build(BuildContext context) {
    // SINGLE root MaterialApp — FutureBuilder determines its "home"
    return MaterialApp(
      title: 'DiscoverEase',
      debugShowCheckedModeBanner: false,

      // ---------------- THEME ----------------
      theme: AppTheme.light(), // <- light theme
      darkTheme: AppTheme.dark(), // <- dark theme (optional)
      themeMode: ThemeMode.light,

      // ---------------- APP START FLOW ----------------
      home: FutureBuilder<void>(
        future: _initFuture,
        builder: (context, snapshot) {
          // While Firebase is initializing: show splash
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          // If initialization failed: show friendly error
          if (snapshot.hasError) {
            return Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 64, color: Colors.red),
                      const SizedBox(height: 12),
                      const Text(
                        'Failed to initialize app.',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        snapshot.error.toString(),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          // ---------------- AUTH STATE HANDLING ----------------
          return StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (context, authSnapshot) {
              // while checking auth state
              if (authSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              // user is signed in
              if (authSnapshot.hasData) {
                return const MainScreen();
              }

              // not signed in
              return const LoginPage();
            },
          );
        },
      ),
    );
  }
}
