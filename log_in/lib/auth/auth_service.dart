import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:uuid/uuid.dart';

class AuthService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Cloud Functions instance using your region
  final FirebaseFunctions functions =
      FirebaseFunctions.instanceFor(region: "asia-southeast1");

  // ------------------------------------------------------------
  // SEND LOGIN EMAIL (Cloud Function)
  // ------------------------------------------------------------
  Future<void> sendLoginEmail(String email) async {
    try {
      final callable = functions.httpsCallable('sendLoginEmail');
      await callable.call({'email': email});
      print("Login email sent to $email");
    } catch (e) {
      print("ERROR sending login email: $e");
    }
  }

  // ------------------------------------------------------------
  // REGISTER USER + SEND OTP
  // ------------------------------------------------------------
  Future<String?> register({
    required String firstname,
    required String lastname,
    required String username, // also used as email
    required String password,
  }) async {
    try {
      // Check if username already exists
      final existing = await _db
          .collection('users')
          .where('username', isEqualTo: username)
          .get();

      if (existing.docs.isNotEmpty) {
        return 'Username already exists';
      }

      // --- SEND OTP USING CLOUD FUNCTIONS ---
      try {
        print("Calling sendOTP Cloud Function...");

        final callable = functions.httpsCallable('sendOTP');
        final response = await callable.call({'email': username});

        print("sendOTP result: ${response.data}");
      } catch (e) {
        print("ERROR sending OTP: $e");
        return "Error sending OTP: $e";
      }

      // --- CREATE USER ---
      final id = const Uuid().v4();

      await _db.collection('users').doc(id).set({
        'id': id,
        'firstname': firstname,
        'lastname': lastname,
        'username': username,
        'password': password, // for school project only
        'createdAt': Timestamp.now(),
      });

      return null; // Success
    } catch (e) {
      print("REGISTER ERROR: $e");
      return e.toString();
    }
  }

  // ------------------------------------------------------------
  // LOGIN + SEND LOGIN EMAIL
  // ------------------------------------------------------------
  Future<String?> login({
    required String username,
    required String password,
  }) async {
    try {
      final user = await _db
          .collection('users')
          .where('username', isEqualTo: username)
          .where('password', isEqualTo: password)
          .get();

      if (user.docs.isEmpty) {
        return 'Invalid username or password';
      }

      // --- SEND LOGIN EMAIL ---
      await sendLoginEmail(username);

      return null; // success
    } catch (e) {
      print("LOGIN ERROR: $e");
      return e.toString();
    }
  }

  // ------------------------------------------------------------
  // VERIFY OTP STORED IN FIRESTORE
  // ------------------------------------------------------------
  Future<bool> verifyOTP(String email, String otp) async {
    try {
      final doc = await _db.collection("otps").doc(email).get();

      if (!doc.exists) return false;

      return doc["otp"] == otp;
    } catch (e) {
      print("OTP VERIFY ERROR: $e");
      return false;
    }
  }
}