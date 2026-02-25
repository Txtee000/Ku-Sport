import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/register_provider.dart';
import '../controllers/register_controller.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class RegisterPage2 extends ConsumerWidget {
  RegisterPage2({super.key});

  void printValue(WidgetRef ref){
    final form = ref.read(registerProvider);
    print(form.username);
    print(form.firstname);
    print(form.lastname);
    print(form.password);
    print(form.email);
    print(form.phone);
    print(form.gender);
    print(form.imageUrl);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(registerProvider);
    return Scaffold(
      body: Container(
        child: ListView(
          children: [
            SizedBox(height: 100),
            Center(
              child: Text(
                "Sign up",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(
                left: 32,
                right: 32,
                bottom: 32,
                top: 16,
              ),
              child: Column(
                children: [
                  CustomTextField(
                    label: "Email",
                    initialValue: form.email,
                    textType: TextInputType.emailAddress,
                    onChanged: (v) {
                      ref.read(registerProvider.notifier).setEmail(v);
                    },
                    validator: (v) {
                      final s = (v ?? '').trim();
                      if (s.isEmpty) {
                        return "Please fill in your email";
                      }
                      final match = RegExp(
                        r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                      ).hasMatch(s);
                      if (!match) {
                        return "Format is incorrect";
                      }
                      if (s.endsWith('@gmail.com') ) {
                        return null; 
                      }
                      else {
                        return "For Sign in, use @gmail.com only";
                      }
                    },
                  ),
                  CustomTextField(
                    label: "Phone",
                    initialValue: form.phone,
                    textType: TextInputType.phone,
                    onChanged: (v) {
                      ref.read(registerProvider.notifier).setPhone(v);
                    },
                    validator: (v) {
                      final s = (v ?? '').trim();
                      if (s.isEmpty) {
                        return "Please fill in your phone number";
                      }
                      if (!RegExp(r'^\d+$').hasMatch(s)) {
                        return "Please fill only number";
                      }
                      if (s.length != 10) {
                        return "Phone number must be 10 digits";
                      }
                      return null;
                    },
                  ),

                  // gender
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Gender",
                        style: TextStyle(
                          fontSize: 20,
                          color: Color.fromRGBO(0, 152, 102, 1),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 0),
                      Row(
                        children: [
                          _genderOption(
                            ref,
                            title: "Male",
                            value: 1,
                            groupValue: form.gender,
                          ),
                          SizedBox(width: 12),
                          _genderOption(
                            ref,
                            title: "Female",
                            value: 2,
                            groupValue: form.gender,
                          ),
                          SizedBox(width: 12),
                          _genderOption(
                            ref,
                            title: "Other",
                            value: 3,
                            groupValue: form.gender,
                          ),
                        ],
                      ),
                    ],
                  ),
                  // profile
                  ProfileSelect(),
                  SizedBox(height: 20),
                  // button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: () { 
                          ref.read(registerProvider.notifier).setImageUrl("");
                          onBackPressed(context);  
                        },
                        child: Container(
                          height: 60,
                          width: 160,
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              "Back",
                              style: TextStyle(
                                fontSize: 20,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 20),
                      GestureDetector(
                        onTap: () { onRegisterPressed(context, ref);},
                        child: Container(
                          height: 60,
                          width: 160,
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              "Sign up",
                              style: TextStyle(
                                fontSize: 20,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                      
                    ],
                    
                  ),
                  GestureDetector(
                        onTap: () { printValue(ref);},
                        child: Container(
                          height: 60,
                          width: 160,
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              "Debug button",
                              style: TextStyle(
                                fontSize: 20,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _genderOption(
    WidgetRef ref, {
    required String title,
    required int value,
    required int groupValue,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Radio<int>(
          value: value,
          groupValue: groupValue,
          onChanged: (v) =>
              ref.read(registerProvider.notifier).setGender(v ?? 1),
        ),
        Text(title, style: const TextStyle(fontSize: 18)),
      ],
    );
  }
}

class CustomTextField extends StatelessWidget {
  final String label;
  final String initialValue;
  final TextInputType textType;
  final ValueChanged<String> onChanged;
  final String? Function(String?)? validator;

  const CustomTextField({
    super.key,
    required this.label,
    required this.initialValue,
    required this.textType,
    required this.onChanged,
    required this.validator,
  });
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 20,
              color: const Color.fromRGBO(0, 152, 102, 1),
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          TextFormField(
            autovalidateMode: AutovalidateMode.onUserInteraction,
            onChanged: onChanged,
            initialValue: initialValue,
            keyboardType: textType,
            validator: validator,
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color.fromARGB(255, 218, 217, 217),
              contentPadding: EdgeInsets.symmetric(
                vertical: 12, // height
                horizontal: 8, // paddint input
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(4),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileSelect extends ConsumerStatefulWidget {
  const ProfileSelect({super.key});

  @override
  ConsumerState<ProfileSelect> createState() => _ProfileSelectState();
}

class _ProfileSelectState extends ConsumerState<ProfileSelect> {
  final ImagePicker _picker = ImagePicker();
  File? _image;
  XFile? file;

  Future<void> _pickImage(ImageSource source) async {
    file = await _picker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1024,
    );
    if (file == null) return;

    setState(() {
      _image = File(file!.path);
    });

    // update registerProvider
    ref.read(registerProvider.notifier).setImageUrl(file!.path);
  }

  void _showImageSourceActionSheet() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo),
              title: const Text("Image for Gallery"),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text("Camera"),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        const Text(
          "Profile Image",
          style: TextStyle(
            fontSize: 20,
            color: Color.fromRGBO(0, 152, 102, 1),
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap:  _showImageSourceActionSheet,
          child: Center(
            child: CircleAvatar(
              radius: 68,
              backgroundColor: const Color.fromARGB(255, 218, 217, 217),
              backgroundImage: _image != null ? FileImage(_image!) : null,
              child: _image == null
                  ? const Icon(Icons.person, size: 80, color: Colors.white)
                  : null,
            ),
          ),
        ),
        
        Center(
          child:  Text("Choose Image", style: TextStyle(color: Colors.green),),
          
        ),
      ],
    );
  }
}
