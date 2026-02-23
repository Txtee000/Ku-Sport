import 'package:flutter/material.dart';
import '../screens/user/home_page.dart';
import 'dart:async';
import 'package:ku_sport/service/account_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';



void onBackPressed(BuildContext context){
  Navigator.pop(context);
}

bool isFormValid(TextEditingController nameController, TextEditingController passwordController){
   //username
    if((nameController.text ?? '').trim().isEmpty){
      return false;
    }
    // password
    final password = (passwordController.text ?? '');
    if (password.isEmpty) {
      return false;
    }
    else if (password.length < 6) {
      return false;
    }
    return true;
}


void fetchData(BuildContext context, TextEditingController emailController, TextEditingController passwordController) async{
  final FireStoreAccountService fireStoreAccountService = FireStoreAccountService();

  String uid = await fireStoreAccountService.getuid(emailController.text, passwordController.text);
  DocumentSnapshot userSnapshot = await fireStoreAccountService.getAccount(uid);

  if (userSnapshot.exists) {
    // ข้อมูลผู้ใช้สำเร็จ
    print("Successful}");

    // นำทางไปหน้า HomePage
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomePageNavBar()),
      (route) => false, // ลบทุกรูทก่อนหน้า
    );
  } else {
    // ถ้าข้อมูลผู้ใช้ไม่พบใน Firestore
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Account not found'),
        backgroundColor: Colors.red,
      ),
    );
  }

}


void onLoginPressed(BuildContext context, TextEditingController nameController, TextEditingController passwordController){
  if(!isFormValid(nameController, passwordController)){ 
    ScaffoldMessenger.of(context).showSnackBar( 
      SnackBar( 
        content: Text('Please fill in the form completely'), 
        backgroundColor: Colors.red, ), 
      ); 
    } 
    else{ 
      fetchData(context, nameController, passwordController);
    }
}
