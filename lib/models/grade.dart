class Grade {
  final String id;
  final String studentId;
  final String assessmentId;
  final double scoreObtained;

  Grade({
    required this.id,
    required this.studentId,
    required this.assessmentId,
    required this.scoreObtained,
  });

  Grade copyWith({
    String? id,
    String? studentId,
    String? assessmentId,
    double? scoreObtained,
  }) {
    return Grade(
      id: id ?? this.id,
      studentId: studentId ?? this.studentId,
      assessmentId: assessmentId ?? this.assessmentId,
      scoreObtained: scoreObtained ?? this.scoreObtained,
    );
  }

  factory Grade.fromJson(Map<String, dynamic> json) {
    return Grade(
      id: json['id'] as String,
      studentId: json['studentId'] as String,
      assessmentId: json['assessmentId'] as String,
      scoreObtained: (json['scoreObtained'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentId': studentId,
      'assessmentId': assessmentId,
      'scoreObtained': scoreObtained,
    };
  }
}
