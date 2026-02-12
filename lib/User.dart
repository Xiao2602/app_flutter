class User {
  final String id, name, email, profilePic;
  User({required this.id, required this.name, required this.email, required this.profilePic});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'].toString(),
      name: json['name'],
      email: json['email'],
      profilePic: json['profile_pic'] ?? "",
    );
  }
}