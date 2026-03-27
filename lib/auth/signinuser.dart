import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SignInService {
  static Future<Map<String, dynamic>?> signInUser({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: email, password: password);

      User user = userCredential.user!;

      if (!user.emailVerified) {
        return {"error": "Please verify your email before login."};
      }

      // Fetch user data from Firestore
      DocumentSnapshot userData =
          await FirebaseFirestore.instance.collection('users').doc(user.uid).get();

      if (!userData.exists) {
        return {"error": "User record not found!"};
      }

      String role = userData['role'];

      return {"success": true, "role": role};
    } catch (e) {
      return {"error": e.toString()};
    }
  }
}
