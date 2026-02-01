import 'package:flutter/material.dart';
import 'package:ku_sport/screens/homePage.dart';
import 'loginPage-KU-Account.dart';
import 'registerPage.dart';


class LoginPageKU extends StatefulWidget {
  const LoginPageKU({super.key});

  State<LoginPageKU> createState() => _LoginPageKUState();

}

class _LoginPageKUState extends State<LoginPageKU>{
  final nameController = TextEditingController();
  final passwordControlller = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    passwordControlller.dispose();
    super.dispose();
  }
  void printValue(){
    print(nameController.text);
    print(passwordControlller.text);
  }
  bool _checkFormValues(){
     //username
    if((nameController.text ?? '').trim().isEmpty){
      return false;
    }
    // password
    final password = (passwordControlller.text ?? '');
    if (password.isEmpty) {
      return false;
    }
    else if (password.length < 6) {
      return false;
    }
    
    return true;
  }

  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(image: AssetImage("assets/images/background.png"), fit: BoxFit.cover)
        ),
        child: Padding(
          padding: EdgeInsetsGeometry.only(left: 40, right: 40, bottom: 40),
          child: ListView(
            children:<Widget>[
              SizedBox(height: 86,),
              Center(
                child: Image.asset("assets/images/logoBar-white.png", width: 240,)
              ),
              SizedBox(height: 120,),
              Center(child: Text("KU Account", style: TextStyle(fontSize: 32, color: Colors.white, fontWeight: FontWeight.bold),),),
              SizedBox(height: 20,),


              // name input
              CustomTextField(
                label: "Username", 
                controller: nameController, 
                textType: TextInputType.text, 
                validator: (v) {
                  final s = (v ?? '').trim();
                  if (s.isEmpty) {
                    return "Please fill in your username";
                  }
                  return null;
                },
              ),
              // name input
              CustomTextField(
                label: "Password", 
                controller: passwordControlller, 
                textType: TextInputType.visiblePassword, 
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
              SizedBox(height: 32,),

              // confirm button
              GestureDetector(
                onTap: (){
                  if(!_checkFormValues()){ 
                    ScaffoldMessenger.of(context).showSnackBar( 
                      SnackBar( 
                        content: Text('Please fill in the form completely'), 
                        backgroundColor: Colors.red, ), 
                      ); 
                    } 
                  else{ 
                    printValue(); 
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const HomePage()),(route) => false, // ลบทุกรูทก่อนหน้า
                    );
                  }
                }, 
                child: Container(
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [const Color.fromRGBO(0,105, 102, 100), Color.fromRGBO(60, 199, 109,1)]),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text("Sign in", style: TextStyle(fontSize: 24, color: Colors.white),),
                  ),
                ),
              ),
              SizedBox(height: 48,),

              //back
              Center(
                child: GestureDetector(
                  onTap: () => Navigator.pop(context), 
                  child: Container(
                    width: 80,
                    height: 80,
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(255, 255, 255, 255),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Icon(
                      Icons.arrow_back_outlined, size: 40, color: Color.fromARGB(255, 0, 109, 73),
                    ),
                  ),
                ),
              )
            ],
          ),
        )
      )
    );
  }
}



class CustomTextField extends StatefulWidget{
  final String label;
  final TextInputType textType;
  final String? Function(String?)? validator;
  final TextEditingController controller;
 
  const CustomTextField({
    required this.label,
    required this.textType,
    required this.validator,
    required this.controller
  });
  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField>{
  bool _obscureStatus = false;
  Widget _obscureIcon = Icon(null);
  @override
  void initState() {
    super.initState();
    if (widget.textType == TextInputType.visiblePassword) {
      _obscureStatus = true;
      _obscureIcon = Icon(Icons.visibility_off); // Initial icon for hidden password
    }
  }

  

  @override
  Widget build(BuildContext context) {
    
    void _toggleObscureText() {
      setState(() {
        _obscureStatus = !_obscureStatus;
        _obscureIcon = _obscureStatus
            ? Icon(Icons.visibility_off) // Icon when password is hidden
            : Icon(Icons.visibility_sharp); // Icon when password is visible
      });
    }


    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.label, style: TextStyle(fontSize: 20, color: const Color.fromARGB(255, 0, 109, 73), fontWeight: FontWeight.bold),),
          SizedBox(height: 8),
          TextFormField(
            autovalidateMode: AutovalidateMode.onUserInteraction,
            controller: widget.controller,
            obscureText: _obscureStatus,
            validator: widget.validator,
            keyboardType: widget.textType,
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color.fromARGB(255, 255, 255, 255),
              contentPadding: EdgeInsets.symmetric(
                vertical: 12, // height
                horizontal: 8, // paddint input
              ),
              errorStyle: TextStyle(
                color: Colors.red[400],
              ),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
              ),
              suffixIcon: IconButton(
                onPressed:_toggleObscureText,
                icon: _obscureIcon,
              ),
            ),
            
          ),
        ],
      ),
    );
  }
}