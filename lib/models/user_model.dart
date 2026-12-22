class UserModel {
  final String id;
  final String name;
  final String email;
  final String role;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  // Supabase se aayi row ko UserModel banata hai
  factory UserModel.fromJson(Map<String, dynamic> json) {
    final rawName = (json['name'] ?? '').toString().trim();
    return UserModel(
      id: json['id'],
      name: rawName.isEmpty ? 'Unnamed user' : rawName,
      email: json['email'] ?? '',
      role: json['role'] ?? 'Investigator',
    );
  }
}