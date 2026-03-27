import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CreateUserService {
  static Future<String?> createNewUser({
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);

      User user = userCredential.user!;

      // Send email verification
      await user.sendEmailVerification();

      // Save user info in Firestore
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        "email": email,
        "role": role,
        "isVerified": false,
      });

      return "success";
    } catch (e) {
      return e.toString();
    }
  }
}
