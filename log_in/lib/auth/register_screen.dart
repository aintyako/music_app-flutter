import 'package:flutter/material.dart';
import 'auth_service.dart';
import '../screens/otp_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final firstnameCtrl = TextEditingController();
  final lastnameCtrl = TextEditingController();
  final usernameCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  String error = '';

  // ----------------------------
  // REGISTER + GO TO OTP
  // ----------------------------
  void handleRegister() async {
    final firstname = firstnameCtrl.text.trim();
    final lastname = lastnameCtrl.text.trim();
    final username = usernameCtrl.text.trim();
    final password = passCtrl.text.trim();

    if (firstname.isEmpty ||
        lastname.isEmpty ||
        username.isEmpty ||
        password.isEmpty) {
      setState(() => error = 'All fields are required');
      return;
    }

    final result = await AuthService().register(
      firstname: firstname,
      lastname: lastname,
      username: username,
      password: password,
    );

    if (result == null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => OTPScreen(email: username),
        ),
      );
    } else {
      setState(() => error = result);
    }
  }

  // ----------------------------
  // UI
  // ----------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF1A1A1A), // deep black
              Color(0xFF2C2C2C), // charcoal gray
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              children: [
                // 🔥 NEW ICON (unique, modern)
                const Icon(Icons.equalizer, size: 90, color: Colors.white),
                const SizedBox(height: 10),

                const Text(
                  "Create Account",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1.2,
                  ),
                ),

                const SizedBox(height: 40),

                // GLASS CARD
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.15)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.4),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      glassField(firstnameCtrl, "First Name"),
                      const SizedBox(height: 18),

                      glassField(lastnameCtrl, "Last Name"),
                      const SizedBox(height: 18),

                      glassField(usernameCtrl, "Email (Username)"),
                      const SizedBox(height: 18),

                      glassField(passCtrl, "Password", obscure: true),
                      const SizedBox(height: 25),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: handleRegister,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'REGISTER',
                            style: TextStyle(fontSize: 18),
                          ),
                        ),
                      ),

                      if (error.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            error,
                            style: const TextStyle(color: Colors.redAccent),
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                TextButton(
                  onPressed: () => Navigator.pushNamed(context, '/login'),
                  child: const Text(
                    'Already have an account? Login',
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ----------------------------
  // GLASS TEXTFIELD
  // ----------------------------
  Widget glassField(TextEditingController ctrl, String label,
      {bool obscure = false}) {
    return TextField(
      controller: ctrl,
      obscureText: obscure,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.white24),
          borderRadius: BorderRadius.circular(14),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.white),
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}