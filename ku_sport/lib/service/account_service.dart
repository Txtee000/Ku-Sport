import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ku_sport/providers/register_provider.dart';
import 'package:ku_sport/providers/user_provider.dart';


class FireStoreAccountService{
    final CollectionReference _account_db = FirebaseFirestore.instance.collection("account");
    final _auth = FirebaseAuth.instance;


    // Create
    Future<void> addAccount(WidgetRef ref) async{
      final form = ref.read(registerProvider);


      final auth = await _auth.createUserWithEmailAndPassword(
        email: form.email,
        password: form.password,
      );
      final uid = auth.user!.uid;


       await _account_db.doc(uid).set({
        'uid': uid, // เอาไว้ผูกกับ Firebase Auth
        'username': form.username.trim(),
        'firstname': form.firstname.trim(),
        'lastname': form.lastname.trim(),
        'email': form.email.trim(),
        'phone': form.phone.trim(),
        'gender': form.gender,
        'status': true, // false ระงับบัญชี
      });
    }

    // Read
    Future<Stream<DocumentSnapshot>> getAccountStream(String email, String password) async{
      final auth = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final uid = auth.user!.uid;
      final accountStream = _account_db.doc(uid).snapshots();
      return accountStream;
    }

    // Update
    Future<void> updateAccount(WidgetRef ref){
      final form = ref.read(userProvider);

       if (form.id.isEmpty) {
        throw Exception('ยังไม่มี user id (uid) ใน userProvider');
      }

      return _account_db.doc(form.id).update({ 
        'username': form.username.trim(),
        'firstname': form.firstname.trim(),
        'lastname': form.lastname.trim(),
        'phone': form.phone.trim(),
        'gender': form.gender,
        'profile': form.profile,
      });

    }


    // Delete
    Future<void> deleteAccount(WidgetRef ref){
      final form = ref.read(userProvider);
      return _account_db.doc(form.id).delete();
    }
}