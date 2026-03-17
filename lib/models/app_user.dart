class AppUser {
  final String uid;
  final String email;
  final String? displayName;
  final String? phone;
  final String role;

  AppUser({
    required this.uid,
    required this.email,
    this.displayName,
    this.phone,
    required this.role,
  });

  bool get isAdmin => role == 'admin';

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      uid: json['uid'] as String,
      email: json['email'] as String,
      displayName: json['displayName'] as String?,
      phone: json['phone'] as String?,
      role: json['role'] as String? ?? 'user',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'phone': phone,
      'role': role,
    };
  }
}
