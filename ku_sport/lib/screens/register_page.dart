import 'package:flutter/material.dart';
import 'package:ku_sport/controllers/register_controller.dart';
import '../providers/register_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RegisterPage extends ConsumerWidget {
  const RegisterPage({super.key});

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
                    label: "Username",
                    initialValue: form.username,
                    textType: TextInputType.text,
                    onChanged: (v) {
                      ref.read(registerProvider.notifier).setUsername(v);
                    },
                    validator: (v) {
                      final s = (v ?? '').trim();
                      if (s.isEmpty) {
                        return "Please fill in your username";
                      }
                      return null;
                    },
                  ),
                  CustomTextField(
                    label: "Firstname",
                    initialValue: form.firstname,
                    textType: TextInputType.text,
                    onChanged: (v) {
                      ref.read(registerProvider.notifier).setFirstname(v);
                    },
                    validator: (v) {
                      if ((v ?? '').trim().isEmpty) {
                        return "Please fill in your firstname";
                      }
                      return null;
                    },
                  ),
                  CustomTextField(
                    label: "Lastname",
                    initialValue: form.lastname,
                    textType: TextInputType.text,
                    onChanged: (v) {
                      ref.read(registerProvider.notifier).setLastname(v);
                    },
                    validator: (v) {
                      if ((v ?? '').trim().isEmpty) {
                        return "Please fill in your lastname";
                      }
                      return null;
                    },
                  ),
                  CustomTextField(
                    label: "Password",
                    initialValue: form.password,
                    textType: TextInputType.visiblePassword,
                    onChanged: (v) {
                      ref.read(registerProvider.notifier).setPassword(v);
                    },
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
                  CustomTextField(
                    label: "Confirm Password",
                    initialValue: form.confirmPassword,
                    textType: TextInputType.visiblePassword,
                    onChanged: (v) {
                      ref.read(registerProvider.notifier).setConfirmPassword(v);
                    },
                    validator: (v) {
                      final s = (v ?? '');
                      if (s.isEmpty) {
                        return "Please fill in your confirm password";
                      }
                      if (s != form.password) {
                        return "Password don't match";
                      }
                      return null;
                    },
                  ),

                  SizedBox(height: 40),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => onExitRegister(context, ref),
                          child: Container(
                            height: 60,
                            decoration: BoxDecoration(
                              color: Colors.green,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Center(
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
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => onNextPressed(context),
                          child: Container(
                            height: 60,
                            decoration: BoxDecoration(
                              color: Colors.green,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Center(
                              child: Text(
                                "Next",
                                style: TextStyle(
                                  fontSize: 20,
                                  color: Colors.white,
                                ),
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
}

class CustomTextField extends StatefulWidget {
  final String label;
  final String initialValue;
  final TextInputType textType;
  final ValueChanged<String> onChanged;
  final String? Function(String?)? validator;

  const CustomTextField({
    required this.label,
    required this.initialValue,
    required this.textType,
    required this.onChanged,
    required this.validator,
  });
  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _obscureStatus = false;
  Widget _obscureIcon = Icon(null);
  @override
  void initState() {
    super.initState();
    if (widget.textType == TextInputType.visiblePassword) {
      _obscureStatus = true;
      _obscureIcon = Icon(
        Icons.visibility_off,
      ); // Initial icon for hidden password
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
          Text(
            widget.label,
            style: TextStyle(
              fontSize: 20,
              color: const Color.fromRGBO(0, 152, 102, 1),
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          TextFormField(
            autovalidateMode: AutovalidateMode.onUserInteraction,
            onChanged: widget.onChanged,
            obscureText: (widget.textType == TextInputType.visiblePassword)
                ? _obscureStatus
                : false,
            validator: widget.validator,
            initialValue: widget.initialValue,
            keyboardType: widget.textType,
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
              suffixIcon: (widget.textType == TextInputType.visiblePassword)
                  ? GestureDetector(
                      onTap: _toggleObscureText,
                      child: _obscureIcon,
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}
