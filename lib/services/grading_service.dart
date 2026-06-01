import '../models/assessment.dart';
import '../models/grade.dart';
import '../models/student.dart';

class CourseStats {
  final double average;
  final double highest;
  final double lowest;
  final double passRate; // Percentage of students with grade >= 60%
  final Map<String, int> distribution; // 'A', 'B', 'C', 'D', 'F' counts

  CourseStats({
    required this.average,
    required this.highest,
    required this.lowest,
    required this.passRate,
    required this.distribution,
  });
}

class StudentCourseReport {
  final Student student;
  final double finalPercentage;
  final String letterGrade;
  final double gpa;
  final Map<String, double> categoryPercentages; // Category name -> percentage (0 to 100)

  StudentCourseReport({
    required this.student,
    required this.finalPercentage,
    required this.letterGrade,
    required this.gpa,
    required this.categoryPercentages,
  });
}

class GradingService {
  /// Converts a percentage score (0-100) to a letter grade.
  static String getLetterGrade(double score) {
    if (score >= 90.0) return 'A';
    if (score >= 85.0) return 'A-';
    if (score >= 80.0) return 'B+';
    if (score >= 75.0) return 'B';
    if (score >= 70.0) return 'B-';
    if (score >= 65.0) return 'C+';
    if (score >= 60.0) return 'C';
    if (score >= 55.0) return 'D';
    return 'F';
  }

  /// Converts a percentage score to GPA points.
  static double getGpaPoints(double score) {
    if (score >= 90.0) return 4.0;
    if (score >= 85.0) return 3.7;
    if (score >= 80.0) return 3.3;
    if (score >= 75.0) return 3.0;
    if (score >= 70.0) return 2.7;
    if (score >= 65.0) return 2.3;
    if (score >= 60.0) return 2.0;
    if (score >= 55.0) return 1.0;
    return 0.0;
  }

  /// Calculates a single student's course report.
  static StudentCourseReport calculateStudentReport(
    Student student,
    List<Assessment> assessments,
    List<Grade> grades,
  ) {
    final Map<String, List<Assessment>> categoryAssessments = {};
    for (var a in assessments) {
      categoryAssessments.putIfAbsent(a.category, () => []).add(a);
    }

    // Index grades by assessment ID
    final Map<String, Grade> gradeMap = {
      for (var g in grades) if (g.studentId == student.id) g.assessmentId: g
    };

    double totalWeightedScore = 0.0;
    double totalActiveWeight = 0.0;
    final Map<String, double> categoryPercentages = {};

    categoryAssessments.forEach((category, list) {
      double categoryObtained = 0.0;
      double categoryMax = 0.0;
      bool hasGrades = false;

      for (var assessment in list) {
        final grade = gradeMap[assessment.id];
        if (grade != null) {
          categoryObtained += grade.scoreObtained;
          categoryMax += assessment.maxPoints;
          hasGrades = true;
        }
      }

      if (hasGrades && categoryMax > 0) {
        final double percentage = (categoryObtained / categoryMax) * 100.0;
        categoryPercentages[category] = percentage;

        // Weight for this category is derived from the first assessment found (or averaged)
        // In clean configuration, all assessments in same category share category weight
        final double weight = list.first.weightPercentage;
        totalWeightedScore += (percentage / 100.0) * weight;
        totalActiveWeight += weight;
      }
    });

    double finalPercentage = 0.0;
    if (totalActiveWeight > 0) {
      finalPercentage = (totalWeightedScore / totalActiveWeight) * 100.0;
    }

    final letterGrade = getLetterGrade(finalPercentage);
    final gpa = getGpaPoints(finalPercentage);

    return StudentCourseReport(
      student: student,
      finalPercentage: finalPercentage,
      letterGrade: letterGrade,
      gpa: gpa,
      categoryPercentages: categoryPercentages,
    );
  }

  /// Calculates class-wide statistics for a course.
  static CourseStats calculateCourseStats(
    List<Student> students,
    List<Assessment> assessments,
    List<Grade> grades,
  ) {
    if (students.isEmpty || assessments.isEmpty) {
      return CourseStats(
        average: 0.0,
        highest: 0.0,
        lowest: 0.0,
        passRate: 0.0,
        distribution: {'A': 0, 'B': 0, 'C': 0, 'D': 0, 'F': 0},
      );
    }

    final List<double> finalPercentages = [];
    final Map<String, int> distribution = {'A': 0, 'B': 0, 'C': 0, 'D': 0, 'F': 0};
    int passCount = 0;

    for (var student in students) {
      final report = calculateStudentReport(student, assessments, grades);
      // Only include students who have at least one grade recorded
      final hasAnyGrade = grades.any((g) => g.studentId == student.id);
      if (hasAnyGrade) {
        finalPercentages.add(report.finalPercentage);
        if (report.finalPercentage >= 60.0) {
          passCount++;
        }

        // Map general distributions: A (includes A-), B (includes B+, B-), etc.
        final simpleLetter = report.letterGrade.substring(0, 1);
        distribution[simpleLetter] = (distribution[simpleLetter] ?? 0) + 1;
      }
    }

    if (finalPercentages.isEmpty) {
      return CourseStats(
        average: 0.0,
        highest: 0.0,
        lowest: 0.0,
        passRate: 0.0,
        distribution: {'A': 0, 'B': 0, 'C': 0, 'D': 0, 'F': 0},
      );
    }

    finalPercentages.sort();
    final double sum = finalPercentages.reduce((a, b) => a + b);
    final double average = sum / finalPercentages.length;
    final double highest = finalPercentages.last;
    final double lowest = finalPercentages.first;
    final double passRate = (passCount / finalPercentages.length) * 100.0;

    return CourseStats(
      average: average,
      highest: highest,
      lowest: lowest,
      passRate: passRate,
      distribution: distribution,
    );
  }
}
