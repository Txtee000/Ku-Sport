import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:ku_sport/service/account_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../welcome_page.dart';
import '../../controllers/setting_controller.dart';

class SettingPage extends StatefulWidget {

  SettingPage({super.key});

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage>{
  final FireStoreAccountService fireStoreAccountService = FireStoreAccountService();
  late String imgUrl;


  Future<ImageProvider?> showImageProfile(Map<String, dynamic> userData) async {
    final imageUrl = (userData["imageUrl"] ?? "").toString();
    if (imageUrl.isNotEmpty) {
      return NetworkImage(imageUrl);
    }
    else{
      return Image.asset("assets/images/profilePlaceholder.png").image;
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if(user == null){
       WidgetsBinding.instance.addPostFrameCallback((_){Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const WelcomePage()),(route) => false);});
    }
    final uid = user!.uid;


    return Scaffold(
      body: StreamBuilder<DocumentSnapshot>(
        stream: fireStoreAccountService.getAccountStream(uid),
        builder: (context, snapshot){
          if (snapshot.connectionState == ConnectionState.waiting) {
            // ขณะกำลังโหลดข้อมูล
            return Center(child: CircularProgressIndicator(),);
          }
          if (snapshot.hasError) {
            // ถ้ามีข้อผิดพลาด
            return Text('Error: ${snapshot.error}');
          } 
         var userData = snapshot.data!.data() as Map<String, dynamic>;

          return Stack(
            children: [
              // Green Section
              Container(
                height: 200, // Adjust this as per your design
                color: Colors.green,
              ),
              
              Transform.translate(
                offset: Offset(0, 140),
                child: Container(

                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: Colors.white,
                  ),
                  child: Container(
                    margin: EdgeInsets.only(left: 32, right: 32, bottom: 32, top: 100),
                    child: Column(
                      children: [
                        CustomTextField(
                          header: "Username", 
                          userData: userData,
                          validator: (v) {
                            final s = (v ?? '').trim();
                            if (s.isEmpty) {
                              return "Please fill in your username";
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 20,),
                        CustomTextField(
                          header: "Firstname", 
                          userData: userData,
                          validator: (v) {
                            if ((v ?? '').trim().isEmpty) {
                              return "Please fill in your firstname";
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 20,),
                        CustomTextField(
                          header: "Lastname", 
                          userData: userData,
                          validator: (v) {
                            if ((v ?? '').trim().isEmpty) {
                              return "Please fill in your lastname";
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 20,),
                        CustomTextField(
                          header: "Password", 
                          userData: null,
                          validator: (v) {
                            final s = (v ?? '');
                            if (s.isEmpty) {
                              return "Please fill in your password";
                            }
                            if (s.length < 6) {
                              return "Password must be at least 6 digits";
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 20,),
                        CustomTextField(
                          header: "Phone", 
                          userData: userData,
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
                        SizedBox(height: 28,),

                        GestureDetector(
                          onTap: () async { 
                            await FirebaseAuth.instance.signOut();
                            Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(builder: (_) => WelcomePage()),
                              (route) => false, // ลบหน้าก่อนหน้าออกจาก stack
                            );
                          },
                          child: Row(
                            children: [
                              Icon(Icons.exit_to_app, color: Colors.green, size: 20,),
                              SizedBox(width: 4,),
                              Text("Sign out", style: TextStyle(color: Colors.green, fontSize: 20),),
                            ],
                          )
                        ),
                      ],
                    ),
                  )
                )
              ),
              Transform.translate(
                offset: Offset(0, 60),
                child: Column(
                  children: [
                    GestureDetector(
                       onTap: () {showImageSourceActionSheet(context);},
                       child: LayoutBuilder(
                        builder: (context, constraints) {                                                    
                          return Center(
                            child: FutureBuilder<ImageProvider?>(
                              future: showImageProfile(userData),
                              builder: (context, snap) {
                                final img = snap.data;
                                return CircleAvatar(
                                  radius: 60,
                                  backgroundColor: Colors.grey,
                                  backgroundImage: img, // ✅ ตอนนี้เป็น ImageProvider? แล้ว
                                  child: (img == null)
                                    ? const Icon(Icons.person, size: 80, color: Colors.white)
                                    : null,
                                );
                              },
                            ),
                          );
                        },
                      ),
                    ),
                    SizedBox(height: 4,),
                    Text("Edi Profile Image", style: TextStyle(color: Colors.green, fontSize: 16),),
                  ],
                )
              ),
            ],
          );  
        }
      )
    );
  }
}

class CustomTextField extends StatefulWidget{
  CustomTextField({super.key, required this.header, required this.userData, required this.validator});
  final String uId = FirebaseAuth.instance.currentUser!.uid;
  final String header;
  final Map<String, dynamic>? userData;
  final TextEditingController textController = TextEditingController();
  final String? Function(String?)? validator;
  
  

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}
class _CustomTextFieldState extends State<CustomTextField>{
  FireStoreAccountService fireStoreAccountService = FireStoreAccountService();

  @override
  void dispose() {
    widget.textController.dispose();
    super.dispose();
  }
    
  
  void openBox(BuildContext context, {String? text}) {
    widget.textController.text = text ?? '';

    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit"),
        content: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                autovalidateMode: AutovalidateMode.onUserInteraction,
                controller: widget.textController,
                decoration: InputDecoration(hintText: widget.header),
                validator: widget.validator,
              ),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () async{
              if (!(formKey.currentState?.validate() ?? false)) return;

              widget.userData!["${widget.header.toLowerCase()}"] = widget.textController.text.trim();
              await fireStoreAccountService.updateAccount(
                uid: widget.uId,
                userData: widget.userData!,
              );
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }
  void openBoxPassword(BuildContext context) {
    final formKey = GlobalKey<FormState>();

    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmNewPasswordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Change Password"),
        content: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Current
              TextFormField(
                controller: currentPasswordController,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                obscureText: true,
                decoration: const InputDecoration(hintText: "Current Password"),
                validator: (v) {
                  final s = (v ?? '').trim();
                  if (s.isEmpty) return "Please fill in your current password";
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // New
              TextFormField(
                controller: newPasswordController,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                obscureText: true,
                decoration: const InputDecoration(hintText: "New Password"),
                validator: (v) {
                  final s = (v ?? '');
                  if (s.isEmpty) return "Please fill in your new password";
                  if (s.length < 6) return "Password must be at least 6 digits";
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // Confirm
              TextFormField(
                controller: confirmNewPasswordController,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                obscureText: true,
                decoration: const InputDecoration(hintText: "Confirm New Password"),
                validator: (v) {
                  final s = (v ?? '');
                  if (s.isEmpty) return "Please confirm your new password";
                  if (s != newPasswordController.text) {
                    return "Passwords do not match";
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          ElevatedButton(
            onPressed: () async {
              if (!(formKey.currentState?.validate() ?? false)) return;

              final msg = await changePassword(
                currentPassword: currentPasswordController.text,
                newPassword: newPasswordController.text,
              );

              if (!context.mounted) return;

              if (msg == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Password updated successfully"), backgroundColor: Colors.green,),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(msg), backgroundColor: Colors.red,),
                );
              }

              if (context.mounted) Navigator.pop(context);
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context){
    final String textLabel = (widget.userData != null) ? widget.userData!["${widget.header.toLowerCase()}"].toString() : "";

    return GestureDetector(
      onTap: () { (widget.header == "Password") ? openBoxPassword(context) : openBox(context,text: textLabel);},
      child: Container(
        padding: EdgeInsets.only(left: 12, right: 20),
        width: double.infinity,
        height: 64,
        decoration: BoxDecoration(
          border: Border.all(
              color: Color.fromRGBO(135, 135, 135, 1),
              width: 3.0, 
            ),
            borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("${widget.header}", style: TextStyle(color: Color.fromRGBO(135, 135, 135, 1), fontSize: 12),),
                (widget.header == "Password") ? 
                  Text("********", style: TextStyle(color: Colors.black, fontSize: 18),) :
                  Text("${textLabel}", style: TextStyle(color: Colors.black, fontSize: 18),)    
              ],
            ),
            Icon(Icons.edit)
          ],
        )
      ),
    );
  }
}
