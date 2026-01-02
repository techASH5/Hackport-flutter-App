import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'providers/theme_provider.dart';
import 'pages/login_page.dart';
import 'pages/participant/participant_dashboard.dart';
import 'pages/judge/judge_dashboard.dart';
import 'pages/organizer/organizer_dashboard.dart';
import 'services/seed_data.dart';

// Global seed instance for console access
final seedData = SeedData();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    if (kIsWeb) {
      // For web, Firebase is initialized in index.html
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: "AIzaSyCI_ZH5YqVMxy0-eqzsLALrOFUFmuBQeN8",
          authDomain: "hackathon-app-c896b.firebaseapp.com",
          projectId: "hackathon-app-c896b",
          storageBucket: "hackathon-app-c896b.firebasestorage.app",
          messagingSenderId: "844921129422",
          appId: "1:844921129422:web:11537c3fba01f687db839f",
        ),
      );
    } else {
      // For mobile platforms
      await Firebase.initializeApp();
    }
    print('✅ Firebase initialized successfully!');
    print('');
    print('🌱 To seed data, run these commands in console:');
    print('   seedData.createAllEmptyCollections()');
    print('   seedData.seedTeams()');
    print('');
  } catch (e) {
    print('❌ Firebase initialization error: $e');
  }
  
  // 🌱 Seed data - Already seeded, commented out
  // print('');
  // print('🌱 Starting to seed data...');
  // await seedData.createAllEmptyCollections();
  // await seedData.seedTeams();
  // print('✅ Seeding complete!');
  // print('');
  
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    
    return MaterialApp(
      title: 'Hackport',
      debugShowCheckedModeBanner: false,
      theme: themeProvider.lightTheme,
      darkTheme: themeProvider.darkTheme,
      themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: const LoginPage(),
      routes: {
        '/participant-dashboard': (context) => const ParticipantDashboard(),
        '/judge-dashboard': (context) => const JudgeDashboard(),
        '/organizer-dashboard': (context) => const OrganizerDashboard(),
      },
    );
  }
}
