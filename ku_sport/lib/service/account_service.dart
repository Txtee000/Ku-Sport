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
    static const Duration _requestTimeout = Duration(seconds: 12);


    // Create
    Future<void> addAccount(WidgetRef ref) async {
      final form = ref.read(registerProvider);
      User? createdUser;
      try {
        final auth = await _auth
            .createUserWithEmailAndPassword(
              email: form.email,
              password: form.password,
            )
            .timeout(_requestTimeout);
        createdUser = auth.user;
        final uid = createdUser!.uid;

        if(form.imageUrl != ""){
          final String downloadUrl = await uploadProfileImageToStorage(form.imageUrl);
          ref.read(registerProvider.notifier).setImageUrl(downloadUrl);
        }
        final updateForm = ref.read(registerProvider); 
  

        try {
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
          }).timeout(_requestTimeout);
        } catch (e) {
          // Compensation: rollback Firebase Auth account if Firestore write failed.
          try {
            await createdUser?.delete().timeout(_requestTimeout);
          } catch (_) {}
          rethrow;
        }

        print("Account created and saved successfully");
      } catch (e) {
        print("Error creating account: $e");
        rethrow;
      }
    }
    Future<String> uploadProfileImageToStorage(String localPath) async {
      try {
        final file = File(localPath);

        final uid = _auth.currentUser?.uid;
        final fileName = 'profile_${DateTime.now().millisecondsSinceEpoch}.jpg';

        final ref = FirebaseStorage.instance.ref().child('users/$uid/profile/$fileName');

        print("Loading...");
        final task = await ref.putFile(
          file,SettableMetadata(contentType: 'image/jpeg'),
        ).timeout(_requestTimeout);

        final url = await task.ref.getDownloadURL().timeout(_requestTimeout);
        print("Finish");
        return url;
      } catch (e) {
        print("Error uploadProfileImageToStorage: $e");
        rethrow;
      }
    }






    // Read
    Future<String> getuid(String email, String password) async{
      try {
        final auth = await _auth
            .signInWithEmailAndPassword(
              email: email.trim(),
              password: password,
            )
            .timeout(_requestTimeout);
        final uid = auth.user!.uid;
        return uid;
      } catch (e) {
        print("Error getuid: $e");
        rethrow;
      }
    }
    // ดึงข้อมูลมาครั้งเดียว
    Future<DocumentSnapshot> getAccount(String uid) async{
      try {
        final accountSnapshot =
            await _db.collection("account").doc(uid).get().timeout(_requestTimeout);
        return accountSnapshot;
      } catch (e) {
        print("Error getAccount: $e");
        rethrow;
      }
    }
    // อัพเดตข้อมูลเเบบ realtime
    Stream<DocumentSnapshot> getAccountStream(String uid) {
      final accountStream = _db.collection("account").doc(uid).snapshots();
      return accountStream;
    }


    // Update
    Map<String, dynamic> _sanitizeUpdateFields(Map<String, dynamic> data) {
      const allowedFields = <String>{
        'username',
        'firstname',
        'lastname',
        'email',
        'phone',
        'gender',
        'imageType',
        'imageAvatar',
        'imageUrl',
        'status',
      };

      final cleaned = <String, dynamic>{};
      data.forEach((key, value) {
        if (!allowedFields.contains(key) || value == null) return;
        cleaned[key] = value is String ? value.trim() : value;
      });
      return cleaned;
    }

    Future<void> updateAccountFields({
      required String uid,
      required Map<String, dynamic> data,
    }) async {
      try {
        final cleaned = _sanitizeUpdateFields(data);
        if (cleaned.isEmpty) return;
        await _db
            .collection("account")
            .doc(uid)
            .update(cleaned)
            .timeout(_requestTimeout);
      } catch (e) {
        print("Error updateAccountFields: $e");
        rethrow;
      }
    }

    Future<void> updateAccount({
      required String uid,
      required Map<String, dynamic> userData,
      // required String img
    }){
      return updateAccountFields(uid: uid, data: userData);
    }







    // Delete
    Future<void> deleteAccount(WidgetRef ref) async{
      try {
        final form = ref.read(userProvider);
        await _db.collection("account").doc(form.id).delete().timeout(_requestTimeout);
      } catch (e) {
        print("Error deleteAccount: $e");
        rethrow;
      }
    }
}
