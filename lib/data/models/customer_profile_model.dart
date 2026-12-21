
class CustomerProfileModel {
  final int id;
  final int user;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String mobile;
  final String? profilePicture;
  final String? gender;
  final String? dateOfBirth;
  final bool isEmailVerified;
  final bool isMobileVerified;
  final String? createdAt;
  final String? updatedAt;

  CustomerProfileModel({
    required this.id,
    required this.user,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.mobile,
    this.profilePicture,
    this.gender,
    this.dateOfBirth,
    required this.isEmailVerified,
    required this.isMobileVerified,
    this.createdAt,
    this.updatedAt,
  });

  factory CustomerProfileModel.fromJson(Map<String, dynamic> json) {
    return CustomerProfileModel(
      id: json['id'] ?? 0,
      user: json['user'] ?? 0,
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      mobile: json['mobile']?.toString() ?? '',
      profilePicture: json['profile_picture']?.toString(),
      gender: json['gender']?.toString(),
      dateOfBirth: json['date_of_birth']?.toString(),
      isEmailVerified: json['is_email_verified'] ?? false,
      isMobileVerified: json['is_mobile_verified'] ?? false,
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user': user,
      'username': username,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'mobile': mobile,
      'profile_picture': profilePicture,
      'gender': gender,
      'date_of_birth': dateOfBirth,
      'is_email_verified': isEmailVerified,
      'is_mobile_verified': isMobileVerified,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  String get fullName => '$firstName $lastName'.trim();
}
