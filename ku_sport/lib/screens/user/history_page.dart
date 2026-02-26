import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';


class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('History'),
      ),
      body: Center(
        child: Column(
          children: [
            Text('History Page'),
            IconButton(onPressed: (){print(FirebaseAuth.instance.currentUser);}, icon: Icon(Icons.settings)),
            IconButton(onPressed: (){FirebaseAuth.instance.signOut();}, icon: Icon(Icons.exit_to_app))

          ],
        )
      ),
    );
  }
}