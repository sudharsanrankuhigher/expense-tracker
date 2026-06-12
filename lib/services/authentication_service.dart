import 'package:firebase_auth/firebase_auth.dart';

class AuthenticationService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  // Check if a user is currently logged in
  bool get hasUser => _firebaseAuth.currentUser != null;

  // Get current authenticated user details
  User? get currentUser => _firebaseAuth.currentUser;

  // Sign in using email and password
  Future<void> loginWithEmail({
    required String email,
    required String password,
  }) async {
    await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // Create a new user account using email and password
  Future<void> registerWithEmail({
    required String email,
    required String password,
  }) async {
    await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // Sign out the current user
  Future<void> logout() async {
    await _firebaseAuth.signOut();
  }
}
