

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../service/account_service.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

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



//  void _showImageSourceActionSheet(BuildContext context, String uid){
//   showModalBottomSheet(
//     context: context, 
//     builder: (_) => SafeArea(
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           ListTile(
//             leading: const Icon(Icons.photo),
//             title: const Text("Image for Gallary"),
//             onTap: (){
//               Navigator.pop(context);
//               _pickImage(ImageSource.gallery);  
//             },
//           ),
//           ListTile(
//             leading: const Icon(Icons.camera_alt),
//             title: const Text("Camera"),
//             onTap: (){
//               Navigator.pop(context);
//               _pickImage(ImageSource.camera);  
//             },
//           )
//         ],
//       )
//     )
//   );
// }


// Future<void> _pickImage(ImageSource source) async {

//   final FireStoreAccountService fireStoreAccountService = FireStoreAccountService();
//   final snapshot = fireStoreAccountService.getAccountStream(FirebaseAuth.instance.currentUser!.uid);
//   var userData = snapshot.data() as Map<String, dynamic>;

//   final ImagePicker _picker = ImagePicker();
//   File? _image;
//   XFile? file = await _picker.pickImage(
//     source: source,
//     imageQuality: 80,
//     maxWidth: 1024,
//   );
//   if (file == null) return;
//   else{
//     _image = File(file!.path);
    



//   }
// }
