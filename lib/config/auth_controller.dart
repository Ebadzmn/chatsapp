import 'package:chat_app/config/database.dart';
import 'package:chat_app/config/shared_preference.dart';
import 'package:chat_app/views/home/home.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final SharedPreferenceHelper _prefs = SharedPreferenceHelper();
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  bool _isSigningIn = false;

  Future<User?> getCurrentUser() async {
    return _auth.currentUser;
  }

  Future<void> signInWithGoogle(BuildContext context) async {
    if (_isSigningIn) return;
    _isSigningIn = true;

    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        _showSnackbar('Cancelled', 'Google sign-in was cancelled',
            isError: true);
        return;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential =
          await _auth.signInWithCredential(credential);
      final User? user = userCredential.user;
      if (user == null)
        throw FirebaseAuthException(code: 'USER_NULL', message: 'User is null');

      // Parse user info
      final String userName = user.email?.split('@').first ?? '';
      final String firstLetter =
          userName.isNotEmpty ? userName[0].toUpperCase() : '';

      // Save to local storage
      await Future.wait([
        _prefs.saveUserDisplayName(user.displayName ?? ''),
        _prefs.saveUserEmail(user.email ?? ''),
        _prefs.saveUserId(user.uid),
        _prefs.saveUserImage(user.photoURL ?? ''),
        _prefs.saveUserUserName(userName),
      ]);

      // Upload user to Firestore
      await DatabaseMethod().addUser({
        'name': user.displayName,
        'email': user.email,
        'Image': user.photoURL,
        'Id': user.uid,
        'username': userName.toUpperCase(),
        'searchKey': firstLetter,
      }, user.uid);

      // Success message
      _showSnackbar('Login Successful', 'Welcome ${credential.accessToken}');
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (context) => Home()));
    } catch (e) {
      debugPrint('Google sign-in error: $e');
      _showSnackbar('Login Failed', e.toString(), isError: true);
    } finally {
      _isSigningIn = false;
    }
  }

  void _showSnackbar(String title, String message, {bool isError = false}) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      backgroundColor:
          isError ? Colors.red.withOpacity(0.6) : Colors.green.withOpacity(0.6),
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }
}
