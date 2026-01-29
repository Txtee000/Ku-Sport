
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import './registerPage.dart';
import 'package:carousel_slider/carousel_slider.dart';
import './providers/register_provider.dart';


class RegisterPage2 extends ConsumerWidget {

  const RegisterPage2({super.key,});

  void _printFormValues(WidgetRef ref) {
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
  }
  bool _checkFormValues(WidgetRef ref){
    final form = ref.read(registerFormProvider);

    //username
    if((form.username ?? '').trim().isEmpty){
      return false;
    }

    // firstname
    if((form.firstname ?? '').trim().isEmpty){
      return false;
    }

    // lastname
    if((form.lastname ?? '').trim().isEmpty){
      return false;
    }

    // password
    final password = (form.password ?? '');
    if (password.isEmpty) {
      return false;
    }
    else if (password.length < 6) {
      return false;
    }

    // confirm password
    final confirmPassword = (form.confirmPassword ?? '');
    if (confirmPassword.isEmpty) {
      return false;
    }
    else if (confirmPassword != form.password) {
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
    }
    else if (!RegExp(r'^\d+$').hasMatch(phone)) {
      return false;
    }
    else if (phone.length != 10) {
      return false;
    }
    
    return true;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(registerFormProvider);
    return Scaffold(
      body: Container(
        child: ListView(
          children: [
            SizedBox(height: 100,),
            Center(
              child: Text("Sign up", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),),
            ),
            
            Padding(
              padding: EdgeInsets.only(left: 32, right: 32, bottom: 32, top: 16),
              child: Column(
                children: [
                  CustomTextField(
                    label: "Email", 
                    initialValue: form.email, 
                    textType: TextInputType.emailAddress, 
                    onChanged: (v){
                      ref.read(registerFormProvider.notifier).setEmail(v);
                    },
                    validator: (v) {
                      final s = (v ?? '').trim();
                      if (s.isEmpty) {
                        return "Please fill in your email";
                      }
                      final match = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s);
                      if (!match) {
                        return "Format is incorrect";
                      }
                      return null;
                    },
                  ),
                  CustomTextField(
                    label: "Phone number", 
                    initialValue: form.phone, 
                    textType: TextInputType.phone,
                    onChanged: (v){
                      ref.read(registerFormProvider.notifier).setPhone(v);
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
                          _genderOption(ref, title: "Male", value: 1, groupValue: form.gender),
                          SizedBox(width: 12,),
                          _genderOption(ref, title: "Female", value: 2, groupValue: form.gender),
                          SizedBox(width: 12,),
                          _genderOption(ref, title: "other", value: 3, groupValue: form.gender),
                        ],
                      )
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
                        onTap: () => Navigator.pop(context), 
                        child: Container(
                          height: 60,
                          width: 160,
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(10)
                          ),
                          child: Center(child: Text("Back", style: TextStyle(fontSize: 20, color: Colors.white),), ),
                        ),
                      ),
                      SizedBox(width: 20,),
                      GestureDetector(
                        onTap: () { 
                          if(!_checkFormValues(ref)){ 
                          ScaffoldMessenger.of(context).showSnackBar( 
                            SnackBar( 
                              content: Text('Please fill in the form completely'), 
                              backgroundColor: Colors.red, ), 
                            ); 
                          } 
                          else{ 
                            _printFormValues(ref); 
                            Navigator.popUntil(context, (route) => route.isFirst);
                          }
                        },
                        child: Container(
                          height: 60,
                          width: 160,
                          
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(10)
                          ),
                          child: Center(child: Text("Sign up", style: TextStyle(fontSize: 20, color: Colors.white),),),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _genderOption(WidgetRef ref , {required String title, required int value, required int groupValue}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Radio<int>(
          value: value,
          groupValue: groupValue,
          onChanged: (v) => ref.read(registerFormProvider.notifier).setGender(v ?? 1),
        ),
        Text(title, style: const TextStyle(fontSize: 18)),
      ],
    );
  }
}



class CustomTextField extends StatelessWidget{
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
          Text(label, style: TextStyle(fontSize: 20, color: const Color.fromRGBO(0, 152, 102, 1), fontWeight: FontWeight.bold),),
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



class ProfileSelect extends ConsumerStatefulWidget{
  const ProfileSelect({super.key});

  @override
  ConsumerState<ProfileSelect> createState() => _ProfileSelectState();
}

class _ProfileSelectState extends ConsumerState<ProfileSelect>{
  
   List<String> imagesByGender(int gender) {
    if (gender == 1) return ["man1", "man2"];
    if (gender == 2) return ["woman1", "woman2"];
    return ["man1", "woman1"]; // ตัวอย่างอื่นๆ
  }
  
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context){
    final form = ref.watch(registerFormProvider);
    final images = imagesByGender(form.gender);

    if (selectedIndex >= images.length) selectedIndex = 0;

    return Center(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 20,),
          Text("โปรไฟล์", style: TextStyle(fontSize: 20, color: const Color.fromRGBO(0, 152, 102, 1), fontWeight: FontWeight.bold),),
          SizedBox(height: 10,),
          CarouselSlider.builder(
            itemCount: images.length, 
            itemBuilder: (context, index, realIndex){
              final item = images[index];
              final isSelected = index == selectedIndex;
               return Container(
                margin: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage("assets/images/profile/$item.png"),

                  ),
                ),
              );
            },
            options: CarouselOptions(
              height: 200, // affect toheight image
              enlargeCenterPage: true, // center ขนาดใหญ่กว่า
              enlargeFactor: 0.5,
              viewportFraction: 0.5,
              onPageChanged: (index, reason) {
                setState(() => selectedIndex = index);
                ref.read(registerFormProvider.notifier).setProfile("${images[index]}.png");
              },
            )
          ),
          SizedBox(height: 20,),
        ],
      )
    );
  }
}