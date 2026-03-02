import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ku_sport/screens/admin/admin_home_page.dart';
import 'package:ku_sport/screens/user/home_page.dart';
import 'package:ku_sport/service/firebase_options.dart';
import 'screens/welcome_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  ); // เริ่มต้น Firebase
  runApp(
    const ProviderScope(child: MyApp()),
  ); // ห่อหุ้ม MyApp ด้วย ProviderScope
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.green)),
      // home: user == null ? WelcomePage() : HomePageNavBar(),
      home: WelcomePage(),
    );
  }
}
