import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/register.dart';

class RegisterNotifier extends Notifier<Register> {
  @override
  Register build() => const Register();

  void setUsername(String v) => state = state.copyWith(username: v);
  void setFirstname(String v) => state = state.copyWith(firstname: v);
  void setLastname(String v) => state = state.copyWith(lastname: v);
  void setPassword(String v) => state = state.copyWith(password: v);
  void setConfirmPassword(String v) => state = state.copyWith(confirmPassword: v);
  void setEmail(String v) => state = state.copyWith(email: v);
  void setPhone(String v) => state = state.copyWith(phone: v);

  void setGender(int v) {state = state.copyWith(gender: v);}
  void setStatus(bool v) {state = state.copyWith(status: v);}

  void setImageType(String v) => state = state.copyWith(imageType: v);
  void setImageAvatar(String v) => state = state.copyWith(imageAvatar: v);
  void setImageUrl(String v) => state = state.copyWith(imageUrl: v);

  void reset() => state = const Register();
}

final registerProvider =
    NotifierProvider<RegisterNotifier, Register>(
  RegisterNotifier.new,
);


