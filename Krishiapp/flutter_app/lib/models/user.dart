class User {
  final String id;
  final String name;
  final String phone;
  final String district;
  final String state;

  User({
    required this.id,
    required this.name,
    required this.phone,
    required this.district,
    required this.state,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
      district: json['district'],
      state: json['state'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'district': district,
      'state': state,
    };
  }
}

