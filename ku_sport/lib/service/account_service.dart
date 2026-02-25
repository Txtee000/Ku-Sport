import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ku_sport/providers/register_provider.dart';
import 'package:ku_sport/providers/user_provider.dart';
import 'dart:io';



class FireStoreAccountService{
    final FirebaseFirestore _db = FirebaseFirestore.instance;
    final _auth = FirebaseAuth.instance;


    // Create
    Future<void> addAccount(WidgetRef ref) async {
      final form = ref.read(registerProvider);

      try {
        final auth = await _auth.createUserWithEmailAndPassword(
          email: form.email,
          password: form.password,
        );
        final uid = auth.user!.uid;

        if(form.imageType == "upload"){
          final String downloadUrl = await uploadProfileImageToStorage(form.imageUrl);
          ref.read(registerProvider.notifier).setImageUrl(downloadUrl);
        }
        final updateForm = ref.read(registerProvider); 
        

        await _db.collection("account").doc(uid).set({
          'uid': uid,
          'username': updateForm.username.trim(),
          'firstname': updateForm.firstname.trim(),
          'lastname': updateForm.lastname.trim(),
          'email': updateForm.email.trim(),
          'phone': updateForm.phone.trim(),
          'gender': updateForm.gender,
          'imageUrl': updateForm.imageUrl.trim(),
          'status': true, // false ระงับบัญชี
        });

        print("Account created and saved successfully");
      } catch (e) {
        print("Error creating account: $e");
      }
    }
    Future<String> uploadProfileImageToStorage(String localPath) async {
      final file = File(localPath);

      final uid = _auth.currentUser?.uid;
      final fileName = 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';

      final ref = FirebaseStorage.instance.ref().child('users/$uid/profile/$fileName');

      print("Loading...");
      final task = await ref.putFile(
        file,SettableMetadata(contentType: 'image/jpeg'),
      );

      final url = await task.ref.getDownloadURL();
      print("Finish");
      return url;
    }






    // Read
    Future<String> getuid(String email, String password) async{
      final auth = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = auth.user!.uid;
      return uid;
    }
    Future<DocumentSnapshot> getAccount(String uid) async{
      final accountSnapshot = await _db.collection("account").doc(uid).get();
      return accountSnapshot;
    }
    Stream<DocumentSnapshot> getAccountStream(String uid) {
      final accountStream = _db.collection("account").doc(uid).snapshots();
      return accountStream;
    }





    // Update
    Future<void> updateAccount({
      required String uid,
      required Map<String, dynamic> userData,
      // required String img
    }){


      return _db.collection("account").doc(uid).update({ 
        'username': userData["username"].trim(),
        'firstname': userData["firstname"].trim(),
        'lastname': userData["lastname"].trim(),
        'email': userData["email"].trim(),
        'phone': userData["phone"].trim(),
        'gender': userData["gender"],
        'imageType': userData["imageType"].trim(),
        'imageAvatar': userData["imageAvatar"].trim(),
        'imageUrl': userData["imageUrl"].trim(),
        
      });

    }







    // Delete
    Future<void> deleteAccount(WidgetRef ref){
      final form = ref.read(userProvider);
      return _db.collection("account").doc(form.id).delete();
    }
}