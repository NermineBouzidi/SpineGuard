class User {
  String? id;

  // Step 1 (register)
  String name;
  String email;

  // Step 3 (profile completion)
  double? height;
  double? weight;
  String? gender;
  DateTime? dateOfBirth;

  bool? isAccountVerified;
  String? role;

  User({
    this.id,
    required this.name,
    required this.email,
    this.height,
    this.weight,
    this.gender,
    this.dateOfBirth,
    this.isAccountVerified,
    this.role,
  });

  // Backend → Flutter
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json["_id"],
      name: json["name"],
      email: json["email"],
      height: json["height"]?.toDouble(),
      weight: json["weight"]?.toDouble(),
      gender: json["gender"],
      dateOfBirth: json["dateOfBirth"] != null
          ? DateTime.parse(json["dateOfBirth"])
          : null,
      isAccountVerified: json["isAccountVerified"],
      role: json["role"],
    );
  }

  // Flutter → Backend (profile update)
  Map<String, dynamic> toProfileJson() {
    return {
      "height": height,
      "weight": weight,
      "gender": gender,
      "dateOfBirth": dateOfBirth?.toIso8601String(),
    };
  }
}
