import 'package:flutter/material.dart';
import '../screens/user/home_page.dart';
import 'package:ku_sport/service/account_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../screens/admin/admin_home_page.dart';



void onBackPressed(BuildContext context){
  Navigator.pop(context);
}

void _showLoadingDialog(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => const Center(child: CircularProgressIndicator()),
  );
}

void _hideLoadingDialog(BuildContext context) {
  if (Navigator.of(context, rootNavigator: true).canPop()) {
    Navigator.of(context, rootNavigator: true).pop();
  }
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


Future<void> fetchData(BuildContext context, TextEditingController emailController, TextEditingController passwordController) async{
  final FireStoreAccountService fireStoreAccountService = FireStoreAccountService();
  _showLoadingDialog(context);

  try {
    String uid = await fireStoreAccountService.getuid(emailController.text, passwordController.text);
    DocumentSnapshot userSnapshot = await fireStoreAccountService.getAccount(uid);

    if (!context.mounted) return;

    if (userSnapshot.exists) {
      // ข้อมูลผู้ใช้สำเร็จ
      
      final accountData = userSnapshot.data() as Map<String, dynamic>;
      print("Successful ${accountData["admin"]}");
      
      // นำทางไปหน้า HomePage
      if(accountData["admin"] == 1){
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const AdminHomePageNavBar()),
          (route) => false, // ลบทุกรูทก่อนหน้า
        );
      }
      else{
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const HomePageNavBar()),
          (route) => false, // ลบทุกรูทก่อนหน้า
        );
      }
    } else {
      // ถ้าข้อมูลผู้ใช้ไม่พบใน Firestore
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Account not found'),
          backgroundColor: Colors.red,
        ),
      );
    }
  } catch(e) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Login failed'),
        backgroundColor: Colors.red,
      ),
    );
  } finally {
    if (context.mounted) {
      _hideLoadingDialog(context);
    }
  }
}


Future<void> onLoginPressed(BuildContext context, TextEditingController nameController, TextEditingController passwordController) async{
  if(!isFormValid(nameController, passwordController)){ 
    ScaffoldMessenger.of(context).showSnackBar( 
      const SnackBar(
        content: Text('Please fill in the form completely'), 
        backgroundColor: Colors.red, ), 
      ); 
    } 
    else{ 
      await fetchData(context, nameController, passwordController);
    }
}
