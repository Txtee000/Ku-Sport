import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/register_provider.dart';
import '../screens/register_page2.dart';
import 'package:ku_sport/service/account_service.dart';
import '../screens/user/home_page.dart';






void onNextPressed(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => RegisterPage2()),
  );
}

void onBackPressed(BuildContext context) {
  Navigator.pop(context);
}

void onExitRegister(BuildContext context, WidgetRef ref) {
  onBackPressed(context);
  ref.read(registerProvider.notifier).reset();
}

bool isFormValid(WidgetRef ref) {
  final form = ref.read(registerProvider);

  //username
  if ((form.username ?? '').trim().isEmpty) {
    return false;
  }

  // firstname
  if ((form.firstname ?? '').trim().isEmpty) {
    return false;
  }

  // lastname
  if ((form.lastname ?? '').trim().isEmpty) {
    return false;
  }

  // password
  final password = (form.password ?? '');
  if (password.isEmpty) {
    return false;
  } else if (password.length < 6) {
    return false;
  }

  // confirm password
  final confirmPassword = (form.confirmPassword ?? '');
  if (confirmPassword.isEmpty) {
    return false;
  } else if (confirmPassword != form.password) {
    return false;
  }

  // email
  final email = (form.email ?? '').trim();
  if (email.isEmpty) {
    return false;
  }
  final match = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  if (!match) {
    return false;
  }
  // phone
  final phone = (form.phone ?? '').trim();
  if (phone.isEmpty) {
    return false;
  } else if (!RegExp(r'^\d+$').hasMatch(phone)) {
    return false;
  } else if (phone.length != 10) {
    return false;
  }

  return true;
}


Future<void> createAccount(WidgetRef ref) async {
  final fireStoreAccountService = FireStoreAccountService();
  await fireStoreAccountService.addAccount(ref);
  ref.read(registerProvider.notifier).reset();
}

Future<void> onRegisterPressed(BuildContext context, WidgetRef ref) async {
  if (!isFormValid(ref)) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Please fill in the form completely'),
        backgroundColor: Colors.red,
      ),
    );
    return;
  }

  // เปิดโหลดดิ้ง
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => const Center(child: CircularProgressIndicator()),
  );

  try {
    await createAccount(ref);

    if (!context.mounted) return;

    // ปิด dialog ก่อน
    Navigator.of(context, rootNavigator: true).pop();

    // แล้วค่อยไป Home
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomePageNavBar()),
      (route) => false,
    );
  } catch (e) {
    if (!context.mounted) return;

    // ปิด dialog
    Navigator.of(context, rootNavigator: true).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Register failed: $e'),
        backgroundColor: Colors.red,
      ),
    );
  }
}