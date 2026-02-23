class Register {
  final String username;
  final String firstname;
  final String lastname;
  final String password;
  final String confirmPassword;
  final String email;
  final String phone;
  final int gender;      // 1=ชาย 2=หญิง 3=อื่นๆ
  final String imageType;  // upload, avatar
  final String? imageAvatar;
  final String? imageUrl;
  final bool status;

  const Register({
    this.username = "",
    this.firstname = "",
    this.lastname = "",
    this.password = "",
    this.confirmPassword = "",
    this.email = "",
    this.phone = "",
    this.gender = 1,
    this.imageType = "",
    this.imageAvatar = null,
    this.imageUrl = null,
    this.status = false,
  });

  Register copyWith({
    String? username,
    String? firstname,
    String? lastname,
    String? password,
    String? confirmPassword,
    String? email,
    String? phone,
    int? gender,
    String? imageType,
    String? imageAvatar,
    String? imageUrl,
    bool? status,
  }) {
    return Register(
      username: username ?? this.username,
      firstname: firstname ?? this.firstname,
      lastname: lastname ?? this.lastname,
      password: password ?? this.password,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      gender: gender ?? this.gender,
      imageType: imageType ?? this.imageType,
      imageAvatar: imageAvatar ?? this.imageAvatar,
      imageUrl: imageUrl ?? this.imageUrl,
      status: status ?? this.status,
    );
  }
}
