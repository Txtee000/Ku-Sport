
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RegisterFormState {
  final String username;
  final String firstname;
  final String lastname;
  final String password;
  final String confirmPassword;
  final String email;
  final String phone;
  final int gender;      // 1=ชาย 2=หญิง 3=อื่นๆ
  final String profile;  // เช่น "man1.png"
  final bool status;

  const RegisterFormState({
    this.username = "",
    this.firstname = "",
    this.lastname = "",
    this.password = "",
    this.confirmPassword = "",
    this.email = "",
    this.phone = "",
    this.gender = 1,
    this.profile = "man1.png",
    this.status = false,
  });

  RegisterFormState copyWith({
    String? username,
    String? firstname,
    String? lastname,
    String? password,
    String? confirmPassword,
    String? email,
    String? phone,
    int? gender,
    String? profile,
    bool? status,
  }) {
    return RegisterFormState(
      username: username ?? this.username,
      firstname: firstname ?? this.firstname,
      lastname: lastname ?? this.lastname,
      password: password ?? this.password,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      gender: gender ?? this.gender,
      profile: profile ?? this.profile,
      status: status ?? this.status,
    );
  }
}

class RegisterFormNotifier extends Notifier<RegisterFormState> {
  @override
  RegisterFormState build() => const RegisterFormState();

  void setUsername(String v) => state = state.copyWith(username: v);
  void setFirstname(String v) => state = state.copyWith(firstname: v);
  void setLastname(String v) => state = state.copyWith(lastname: v);
  void setPassword(String v) => state = state.copyWith(password: v);
  void setConfirmPassword(String v) => state = state.copyWith(confirmPassword: v);
  void setEmail(String v) => state = state.copyWith(email: v);
  void setPhone(String v) => state = state.copyWith(phone: v);

  void setGender(int v) {state = state.copyWith(gender: v);}
  void setStatus(bool v) {state = state.copyWith(status: v);}

  void setProfile(String v) => state = state.copyWith(profile: v);

  void reset() => state = const RegisterFormState();
}

final registerFormProvider =
    NotifierProvider<RegisterFormNotifier, RegisterFormState>(
  RegisterFormNotifier.new,
);
