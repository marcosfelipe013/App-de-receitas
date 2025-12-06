class UserModel {
  final String email;
  final String birthDate;
  final String password;

  UserModel({
    required this.email,
    required this.birthDate,
    required this.password,
  });

  Map<String, dynamic> toMap() => {
        'email': email,
        'birthDate': birthDate,
        'password': password,
      };

  factory UserModel.fromMap(Map m) => UserModel(
        email: m['email'] ?? '',
        birthDate: m['birthDate'] ?? '',
        password: m['password'] ?? '',
      );
}
