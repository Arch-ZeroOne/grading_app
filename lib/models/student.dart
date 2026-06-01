class Student {
  final String id;
  final String name;
  final String rollNumber;
  final String email;

  Student({
    required this.id,
    required this.name,
    required this.rollNumber,
    required this.email,
  });

  Student copyWith({
    String? id,
    String? name,
    String? rollNumber,
    String? email,
  }) {
    return Student(
      id: id ?? this.id,
      name: name ?? this.name,
      rollNumber: rollNumber ?? this.rollNumber,
      email: email ?? this.email,
    );
  }

  factory Student.fromJson(Map<String, dynamic> json) {
    return Student(
      id: json['id'] as String,
      name: json['name'] as String,
      rollNumber: json['rollNumber'] as String,
      email: json['email'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'rollNumber': rollNumber,
      'email': email,
    };
  }
}
