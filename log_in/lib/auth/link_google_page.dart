import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class LinkGooglePage extends StatelessWidget {
  LinkGooglePage({super.key});

  final GoogleSignIn googleSignIn = GoogleSignIn();

  Future<void> linkGoogleAccount(BuildContext context) async {
    try {
      // Step 1: User picks Google account
      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) return;

      final googleAuth = await googleUser.authentication;

      // Step 2: Create Google credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Step 3: Link Google to current OTP user
      final currentUser = FirebaseAuth.instance.currentUser;

      await currentUser!.linkWithCredential(credential);

      // Refresh profile data (displayName, photoURL)
      await currentUser.reload();

      Navigator.pushReplacementNamed(context, '/home');

    } catch (e) {
      print("Linking failed: $e");

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to link Google: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: ElevatedButton(
          onPressed: () => linkGoogleAccount(context),
          child: const Text("Link Google Account"),
        ),
      ),
    );
  }
}
