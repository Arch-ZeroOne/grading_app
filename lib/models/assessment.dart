class Assessment {
  final String id;
  final String courseId;
  final String name;
  final String category; // 'Homework', 'Quiz', 'Midterm', 'Final'
  final double maxPoints;
  final double weightPercentage; // e.g. 20.0 for 20% of final grade

  Assessment({
    required this.id,
    required this.courseId,
    required this.name,
    required this.category,
    required this.maxPoints,
    required this.weightPercentage,
  });

  Assessment copyWith({
    String? id,
    String? courseId,
    String? name,
    String? category,
    double? maxPoints,
    double? weightPercentage,
  }) {
    return Assessment(
      id: id ?? this.id,
      courseId: courseId ?? this.courseId,
      name: name ?? this.name,
      category: category ?? this.category,
      maxPoints: maxPoints ?? this.maxPoints,
      weightPercentage: weightPercentage ?? this.weightPercentage,
    );
  }

  factory Assessment.fromJson(Map<String, dynamic> json) {
    return Assessment(
      id: json['id'] as String,
      courseId: json['courseId'] as String,
      name: json['name'] as String,
      category: json['category'] as String? ?? 'Homework',
      maxPoints: (json['maxPoints'] as num?)?.toDouble() ?? 100.0,
      weightPercentage: (json['weightPercentage'] as num?)?.toDouble() ?? 10.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'courseId': courseId,
      'name': name,
      'category': category,
      'maxPoints': maxPoints,
      'weightPercentage': weightPercentage,
    };
  }
}
