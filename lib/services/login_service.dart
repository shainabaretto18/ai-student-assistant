import 'package:firebase_auth/firebase_auth.dart';

/// Signs students up, in and out with Firebase Authentication.
class LoginService {
  final _auth = FirebaseAuth.instance;

  Stream<User?> get changes => _auth.authStateChanges();

  Future<void> signIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<void> signUp(String email, String password) =>
      _auth.createUserWithEmailAndPassword(email: email, password: password);

  Future<void> signOut() => _auth.signOut();
}
