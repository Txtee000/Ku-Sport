

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

Future<String?> changePassword({
  required String currentPassword,
  required String newPassword,
}) async {
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) return "Please Sign in";
  final email = user.email;
  if (email == null) return "This account don't have email";

  try {
    // 1) re-authenticate
    final credential = EmailAuthProvider.credential(
      email: email,
      password: currentPassword,
    );
    await user.reauthenticateWithCredential(credential);

    // 2) update password
    await user.updatePassword(newPassword);

    return null; // null = สำเร็จ
  } on FirebaseAuthException catch (e) {
    switch (e.code) {
      case 'wrong-password':
      case 'weak-password':
        return "New password must be at least 6 digits";
      case 'requires-recent-login':
        return "Please sign in again and try changing your password.";
      case 'too-many-requests':
        return "Try again later (too many attempts have been made).";
      default:
        return "Failed to change password";
    }
  } catch (_) {
    return "An unknown error occurred.";
  }
}

