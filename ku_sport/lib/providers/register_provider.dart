import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/register.dart';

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
