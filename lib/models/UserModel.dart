class UserModel {
  String fullName;
  String email;
  String password;

  UserModel({
    required this.fullName,
    required this.email,
    required this.password,
  });

  // Convert object to map
  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'email': email,
      'password': password,
    };
  }

  // Create object from map
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      fullName: map['fullName'] ?? '',
      email: map['email'] ?? '',
      password: map['password'] ?? '',
    );
  }

  // Convert object to string
  @override
  String toString() {
    return 'UserModel(fullName: $fullName, email: $email, password: $password)';
  }
}
