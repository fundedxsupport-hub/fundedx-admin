import 'package:firebase_auth/firebase_auth.dart';

class AdminAuthService {
  static const String adminEmail = 'suncity@admin.com';
  static const String adminPassword = '123456';

  static Future<void> ensureSignedIn() async {
    final auth = FirebaseAuth.instance;
    final currentEmail = auth.currentUser?.email?.toLowerCase();
    if (currentEmail == adminEmail) return;

    try {
      await auth.signInWithEmailAndPassword(
        email: adminEmail,
        password: adminPassword,
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
        await auth.createUserWithEmailAndPassword(
          email: adminEmail,
          password: adminPassword,
        );
        return;
      }
      throw Exception('Firebase admin login failed: ${e.message ?? e.code}');
    }
  }
}
