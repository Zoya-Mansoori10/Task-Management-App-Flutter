import 'package:firebase_auth/firebase_auth.dart';

class AuthServices {
  final FirebaseAuth auth = FirebaseAuth.instance;

  // Sign In
  Future<User?> signInWithEmailAndPassword(String email, String password) async {
    try {
      UserCredential result =
          await auth.signInWithEmailAndPassword(email: email, password: password);
      return result.user;
    } catch (e) {
      print("Sign-in Error: ${e.toString()}");
      return null;
    }
  }

  // Sign Up
  Future<User?> registerWithEmailAndPassword(String email, String password) async {
    try {
      UserCredential result =
          await auth.createUserWithEmailAndPassword(email: email, password: password); // ✅ Corrected
      return result.user;
    } catch (e) {
      print("Sign-up Error: ${e.toString()}");
      return null;
    }
  }

  // Sign Out
  Future<void> signOut() async {
    try {
      await auth.signOut();
    } catch (e) {
      print("Sign-out Error: ${e.toString()}");
    }
  }
}
