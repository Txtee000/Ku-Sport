import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/register_provider.dart';
import '../screens/user/homePage.dart';



void onBackPressed(BuildContext context){
  Navigator.pop(context);
}

bool checkFormValues(TextEditingController nameController, TextEditingController passwordControlller){
   //username
    if((nameController.text ?? '').trim().isEmpty){
      return false;
    }
    // password
    final password = (passwordControlller.text ?? '');
    if (password.isEmpty) {
      return false;
    }
    else if (password.length < 6) {
      return false;
    }
    return true;
}


void onLoginPressed(BuildContext context){
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const HomePageNavBar()),(route) => false, // ลบทุกรูทก่อนหน้า
  );
}


void onCheckedErrorLogin(BuildContext context, TextEditingController nameController, TextEditingController passwordControlller){
  if(!checkFormValues(nameController, passwordControlller)){ 
    ScaffoldMessenger.of(context).showSnackBar( 
      SnackBar( 
        content: Text('Please fill in the form completely'), 
        backgroundColor: Colors.red, ), 
      ); 
    } 
    else{ 
      onLoginPressed(context);
    }
}