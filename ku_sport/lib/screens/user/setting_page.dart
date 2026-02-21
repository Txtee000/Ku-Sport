import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:ku_sport/service/account_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../welcome_page.dart';

class SettingPage extends StatelessWidget {
  final FireStoreAccountService fireStoreAccountService = FireStoreAccountService();

  SettingPage({super.key});

  Future<DocumentSnapshot> getUserSnapshot() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return await fireStoreAccountService.getAccount(uid);
  }

  @override
  Widget build(BuildContext context) {
    // print("${user}");
    return Scaffold(
      appBar: AppBar(
        title: Text('Settings'),
      ),
      body: Center(
        child: FutureBuilder<DocumentSnapshot>(
          future: getUserSnapshot(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              // ขณะกำลังโหลดข้อมูล
              return CircularProgressIndicator();
            }
            if (snapshot.hasError) {
              // ถ้ามีข้อผิดพลาด
              return Text('Error: ${snapshot.error}');
            }
            if (!snapshot.hasData || !snapshot.data!.exists) {
              // ถ้าไม่พบข้อมูลผู้ใช้
              return Text('No user data found');
            }

            var userData = snapshot.data!.data() as Map<String, dynamic>;
            String username = userData['username'] ?? 'Unknown'; // ดึงข้อมูลชื่อผู้ใช้จาก Fires

            return Column(
              children: [
                Text("${username}"),
                IconButton(
                  onPressed: () async { 
                    await FirebaseAuth.instance.signOut();
                    Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => WelcomePage()),
                      (route) => false, // ลบหน้าก่อนหน้าออกจาก stack
                    );
                  }, 
                  icon: Icon(Icons.arrow_back)),
              ]
            );
          }
         
        )
      ),
    );
  }
}

