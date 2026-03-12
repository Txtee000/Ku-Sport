import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ku_sport/screens/admin/admin_home_page.dart';
import 'package:ku_sport/screens/user/home_page.dart';
import 'package:ku_sport/service/firebase_options.dart';
import 'screens/welcome_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  ); // เริ่มต้น Firebase
  await dotenv.load(fileName: ".env");
  runApp(
    const ProviderScope(child: MyApp()),
  ); // ห่อหุ้ม MyApp ด้วย ProviderScope
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final Future<void> _initAuthCheck;

  @override
  void initState() {
    super.initState();
    _initAuthCheck = _validateCurrentUser();
  }

  Future<void> _validateCurrentUser() async {
    final auth = FirebaseAuth.instance;
    final user = auth.currentUser;
    if (user == null) return;

    try {
      await user.reload();
      final refreshedUser = auth.currentUser;
      if (refreshedUser == null) return;

      final accountDoc = await FirebaseFirestore.instance
          .collection('account')
          .doc(refreshedUser.uid)
          .get();

      if (!accountDoc.exists) {
        await auth.signOut();
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        await auth.signOut();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _initAuthCheck,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return StreamBuilder<User?>(
          stream: FirebaseAuth.instance.authStateChanges(),
          builder: (context, authSnapshot) {
            if (authSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            final user = authSnapshot.data;
            if (user == null) {
              return const WelcomePage();
            }

            return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              future: FirebaseFirestore.instance
                  .collection('account')
                  .doc(user.uid)
                  .get(),
              builder: (context, accountSnapshot) {
                if (accountSnapshot.connectionState == ConnectionState.waiting) {
                  return const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  );
                }

                final accountData = accountSnapshot.data?.data() ?? {};
                final isAdmin = accountData['admin'] == 1;

                if (isAdmin) {
                  return const AdminHomePageNavBar();
                }
                return const HomePageNavBar();
              },
            );
          },
        );
      },
    );
  }
}
