import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_functions/cloud_functions.dart';

// Your existing screens
import 'auth/register_screen.dart';
import 'navigation/home_page.dart';
import 'navigation/lyrics_page.dart';
import 'screens/add_song_screen.dart';
import 'screens/edit_song_screen.dart';
import 'screens/favorites_page.dart';
import 'screens/otp_screen.dart';

// Google Login
import 'auth/google_login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // 👇 Set Cloud Functions region (very important)
  FirebaseFunctions.instanceFor(region: 'asia-southeast1');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Login App',
      debugShowCheckedModeBanner: false,

      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            return HomePage();
          }
          return const GoogleLoginScreen();
        },
      ),

      routes: {
        '/register': (context) => RegisterScreen(),
        '/login': (context) => const GoogleLoginScreen(),
        '/home': (context) => HomePage(),
        '/lyrics': (context) => LyricsPage(),
        '/addSong': (context) => const AddSongScreen(),
        '/editSong': (context) => const EditSongScreen(
              docId: '',
              title: '',
              artist: '',
              audioUrl: '',
              imageUrl: '',
              lyricsLrc: '',
            ),
        '/favorites': (context) => FavoritesPage(),
        '/otp': (context) => OTPScreen(email: ''),
      },
    );
  }
}
