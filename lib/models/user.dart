class User {
  final int id;
  final String username;
  final String displayName;
  final String? avatar;
  final String token;

  User({
    required this.id,
    required this.username,
    required this.displayName,
    this.avatar,
    required this.token,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      username: json['username'],
      displayName: json['display_name'] ?? json['username'],
      avatar: json['avatar'],
      token: json['token'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'display_name': displayName,
      'avatar': avatar,
      'token': token,
    };
  }
}