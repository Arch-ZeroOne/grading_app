class Course {
  final String id;
  final String code;
  final String name;
  final int creditHours;

  Course({
    required this.id,
    required this.code,
    required this.name,
    required this.creditHours,
  });

  Course copyWith({
    String? id,
    String? code,
    String? name,
    int? creditHours,
  }) {
    return Course(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      creditHours: creditHours ?? this.creditHours,
    );
  }

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'] as String,
      code: json['code'] as String,
      name: json['name'] as String,
      creditHours: json['creditHours'] as int? ?? 3,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'creditHours': creditHours,
    };
  }
}
