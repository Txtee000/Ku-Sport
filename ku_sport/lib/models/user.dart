class User {
  final String id;
  final String username;
  final String firstname;
  final String lastname;
  final String email;
  final String phone;
  final int gender;
  final String profile;
  final bool status;

  const User({
    this.id = '',
    this.username = '',
    this.firstname = '',
    this.lastname = '',
    this.email = '',
    this.phone = '',
    this.gender = 0,
    this.profile = '',
    this.status = true,
  });

  String get fullName => '$firstname $lastname';

  User copyWith({
    String? id,
    String? username,
    String? firstname,
    String? lastname,
    String? email,
    String? phone,
    int? gender,
    String? profile,
    bool? status,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      firstname: firstname ?? this.firstname,
      lastname: lastname ?? this.lastname,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      gender: gender ?? this.gender,
      profile: profile ?? this.profile,
      status: status ?? this.status,
    );
  }

  factory User.fromMap(Map<String, dynamic> map, {required String id}) {
    return User(
      id: id,
      username: (map['username'] ?? '') as String,
      firstname: (map['firstname'] ?? '') as String,
      lastname: (map['lastname'] ?? '') as String,
      email: (map['email'] ?? '') as String,
      phone: (map['phone'] ?? '') as String,
      gender: (map['gender'] ?? 0) as int,
      profile: (map['profile'] ?? '') as String,
      status: (map['status'] ?? true) as bool,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'username': username,
      'firstname': firstname,
      'lastname': lastname,
      'email': email,
      'phone': phone,
      'gender': gender,
      'profile': profile,
      'status': status,
    };
  }
}
