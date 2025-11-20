// import the basic UI elements
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';

// Import tab widgets
import 'UI/events_input.dart';
import 'UI/registration.dart';
import 'UI/photo_upload.dart';
import 'UI/home.dart';

// import signup/login logic
import 'UI/auth/auth_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const Root());
}

class Root extends StatelessWidget {
  const Root({super.key});

  @override
  Widget build(BuildContext context) {
    final Color seedColor = Colors.deepOrange;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HudlUp',
      theme: ThemeData(
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: Colors.grey[50],
        primaryColor: seedColor,
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: IconThemeData(color: seedColor),
          titleTextStyle: GoogleFonts.oswald(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: seedColor,
          ),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 4,
          shadowColor: Colors.black.withValues(alpha: .1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: seedColor,
            foregroundColor: Colors.white,
            textStyle: GoogleFonts.oswald(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 4,
            shadowColor: seedColor.withOpacity(0.3),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
        textTheme: TextTheme(
          displayLarge: GoogleFonts.oswald(
            fontSize: 48,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
          displaySmall: GoogleFonts.pacifico(fontSize: 36, color: seedColor),
          titleLarge: GoogleFonts.oswald(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
          titleMedium: GoogleFonts.oswald(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
          bodyLarge: GoogleFonts.aldrich(fontSize: 16, color: Colors.black87),
          bodyMedium: GoogleFonts.aldrich(fontSize: 14, color: Colors.black54),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 20,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: Colors.white,
          selectedItemColor: seedColor,
          unselectedItemColor: Colors.grey[400],
          showUnselectedLabels: true,
        ),
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return const MainTabs();
          } else {
            return const AuthRouter();
          }
        },
      ),
    );
  }
}

class MainTabs extends StatelessWidget {
  const MainTabs({super.key});

  @override
  Widget build(BuildContext context) {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('No authenticated user found');
    }

    final displayName = user.displayName;
    if (displayName == null || displayName.isEmpty) {
      throw Exception('User Display name not set');
    }

    var appTitle = 'hudl';

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                appTitle,
                style: Theme.of(context).appBarTheme.titleTextStyle,
              ),
              Text(
                displayName,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).primaryColor,
                ),
              ),
            ],
          ),
        ),
        body: TabBarView(children: [EventForm(), Home(), PhotoUpload()]),
        bottomNavigationBar: const TabBar(
          tabs: [
            Tab(icon: Icon(Icons.event)),
            Tab(icon: Icon(Icons.home_filled)),
            Tab(icon: Icon(Icons.burst_mode)),
          ],
        ),
      ),
    );
  }
}
