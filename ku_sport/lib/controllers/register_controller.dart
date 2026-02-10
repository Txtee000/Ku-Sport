import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/register_provider.dart';
import '../screens/register_page2.dart';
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
  ref.read(registerFormProvider.notifier).reset();
}

bool checkFormValues(WidgetRef ref) {
  final form = ref.read(registerFormProvider);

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

// change later
void onRegisterPressed(BuildContext context, WidgetRef ref) {
  final form = ref.read(registerFormProvider);
  print('Username: ${form.username}');
  print('First Name: ${form.firstname}');
  print('Last Name: ${form.lastname}');
  print('Password: ${form.password}');
  print('Confirm Password: ${form.confirmPassword}');
  print('Email: ${form.email}');
  print('Phone: ${form.phone}');
  print('Gender: ${form.gender}');
  print("Profile: ${form.profile}");
  ref.read(registerFormProvider.notifier).reset();
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const HomePageNavBar()),
    (route) => false, // ลบทุกรูทก่อนหน้า
  );
}

void onCheckedRegister(BuildContext context, WidgetRef ref) {
  if (!checkFormValues(ref)) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Please fill in the form completely'),
        backgroundColor: Colors.red,
      ),
    );
  } else {
    onRegisterPressed(context, ref);
  }
}
