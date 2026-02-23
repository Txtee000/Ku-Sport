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
    Future<void> addAccount(WidgetRef ref) async {
      final form = ref.read(registerProvider);

      try {
        final auth = await _auth.createUserWithEmailAndPassword(
          email: form.email,
          password: form.password,
        );
        final uid = auth.user!.uid;

        await _account_db.doc(uid).set({
          'uid': uid,
          'username': form.username.trim(),
          'firstname': form.firstname.trim(),
          'lastname': form.lastname.trim(),
          'email': form.email.trim(),
          'phone': form.phone.trim(),
          'gender': form.gender,
          'imageType': form.imageType.trim(),
          'imageAvatar': form.imageAvatar?.trim(),
          'imageUrl': form.imageUrl?.trim(),
          'status': true, // false ระงับบัญชี
        });

        print("Account created and saved successfully");
      } catch (e) {
        print("Error creating account: $e");
      }
    }


    // Read
    Future<String> getuid(String email, String password) async{
      final auth = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final uid = auth.user!.uid;
      return uid;
    }
    Future<DocumentSnapshot> getAccount(String uid) async{
      final accountSnapshot = await _account_db.doc(uid).get();
      return accountSnapshot;
    }
    Stream<DocumentSnapshot> getAccountStream(String uid) {
      final accountStream = _account_db.doc(uid).snapshots();
      return accountStream;
    }
    

    // Update
    Future<void> updateAccount({
      required String uid,
      required Map<String, dynamic> userData,
      // required String img
    }){


      return _account_db.doc(uid).update({ 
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
      return _account_db.doc(form.id).delete();
    }
}