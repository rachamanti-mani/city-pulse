class UserModel {
  final String fullName;
  final String email;
  final String phone;
  final String city;
  final int reputation;
  final String role;

  UserModel({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.city,
    required this.reputation,
    required this.role,
  });
}