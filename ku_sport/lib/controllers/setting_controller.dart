

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../service/account_service.dart';
import 'package:image_picker/image_picker.dart';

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
void showImageSourceActionSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    builder: (_) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo),
            title: const Text("Image from Gallery"),
            onTap: () async {
              Navigator.pop(context);
              await _pickImage(context, ImageSource.gallery);
            },
          ),
          ListTile(
            leading: const Icon(Icons.camera_alt),
            title: const Text("Camera"),
            onTap: () async {
              Navigator.pop(context);
              await _pickImage(context, ImageSource.camera);
            },
          ),
        ],
      ),
    ),
  );
}

final ImagePicker _picker = ImagePicker();
final FireStoreAccountService _fireStoreAccountService = FireStoreAccountService();

Future<void> _pickImage(BuildContext context, ImageSource source) async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please sign in again")));
    }
    return;
  }

  final XFile? file = await _picker.pickImage(
    source: source,
    imageQuality: 80,
    maxWidth: 1024,
  );

  if (file == null) return;

  try {
    final downloadUrl = await _fireStoreAccountService.uploadProfileImageToStorage(
      file.path,
    );
    await _fireStoreAccountService.updateAccountFields(
      uid: uid,
      data: {"imageUrl": downloadUrl},
    );

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Profile image updated"),
          backgroundColor: Colors.green,
        ),
      );
    }
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Failed to update profile image"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
