import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:ku_sport/service/account_service.dart';
import '../providers/register_provider.dart';
import '../controllers/register_controller.dart';
import 'package:image_picker/image_picker.dart';

class RegisterPage2 extends ConsumerWidget {
  RegisterPage2({super.key});
  final FireStoreAccountService fireStoreAccountService = FireStoreAccountService();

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
                            title: "other",
                            value: 3,
                            groupValue: form.gender,
                          ),
                        ],
                      ),
                    ],
                  ),
                  // profile
                  ProfileSelect(),

                  // button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: () => onBackPressed(context),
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
  List<String> imagesByGender(int gender) {
    if (gender == 1) return ["man1", "man2"];
    if (gender == 2) return ["woman1", "woman2"];
    return ["man1", "woman1"];
  }

  int selectedIndex = 0;
  final _picker = ImagePicker();

  Future<void> _pickImage() async {
    final XFile? file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (file == null) return;

    // TODO: เก็บ state ว่าผู้ใช้เลือก "upload"
    // ตัวอย่าง:
    // ref.read(registerProvider.notifier).setAvatarUpload(file.path);

    // ถ้าอยากให้ UI โชว์ preview ทันที คุณต้องมี state เก็บ path แล้ว build แสดง FileImage
    // (เดี๋ยวผมสรุปให้ด้านล่าง)
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(registerProvider);

    // เพิ่มการ์ดสุดท้ายเป็นอัปโหลด
    final images = [...imagesByGender(form.gender), "upload"];

    if (selectedIndex >= images.length) selectedIndex = 0;

    return Center(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          const Text(
            "โปรไฟล์",
            style: TextStyle(
              fontSize: 20,
              color: Color.fromRGBO(0, 152, 102, 1),
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          CarouselSlider.builder(
            itemCount: images.length,
            itemBuilder: (context, index, realIndex) {
              final item = images[index];

              // ✅ การ์ดอัปโหลด (อันสุดท้าย)
              if (item == "upload") {
                return GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    margin: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(color: Colors.grey.shade400),
                    ),
                    child: const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add_a_photo, size: 40),
                          SizedBox(height: 8,),
                          Text("Upload Image")
                        ],
                      ),
                    ),
                  ),
                );
              }

              // ✅ avatar ปกติ
              return Container(
                margin: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  image: DecorationImage(
                    image: AssetImage("assets/images/profile/$item.png"),
                    fit: BoxFit.cover,
                  ),
                ),
              );
            },
            options: CarouselOptions(
              height: 180,
              enlargeCenterPage: true,
              enlargeFactor: 0.5,
              viewportFraction: 0.5,
              onPageChanged: (index, reason) async {
                setState(() => selectedIndex = index);

                // ถ้าอยาก "เลื่อนไปสุดท้ายแล้วเด้ง picker ทันที"
                if (images[index] == "upload") {
                  // กันเด้งรัว ๆ เวลาลาก
                  await _pickImage();
                } else {
                  // TODO: set เป็น preset
                  // ref.read(registerProvider.notifier).setAvatarPreset(images[index]);
                }
              },
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
