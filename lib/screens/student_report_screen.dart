import 'package:flutter/material.dart';
import '../models/course.dart';
import '../models/student.dart';
import '../models/assessment.dart';
import '../models/grade.dart';
import '../services/grading_service.dart';

class StudentReportScreen extends StatelessWidget {
  final Student student;
  final Course course;
  final StudentCourseReport report;
  final List<Assessment> assessments;
  final List<Grade> grades;

  const StudentReportScreen({
    super.key,
    required this.student,
    required this.course,
    required this.report,
    required this.assessments,
    required this.grades,
  });

  @override
  Widget build(BuildContext context) {
    // Group grades by category
    final Map<String, List<MapEntry<Assessment, Grade?>>> categorizedGrades = {
      'Homework': [],
      'Quiz': [],
      'Midterm': [],
      'Final': [],
    };

    // Index grades by assessment ID
    final Map<String, Grade> gradeMap = {for (var g in grades) g.assessmentId: g};

    for (var assessment in assessments) {
      final grade = gradeMap[assessment.id];
      categorizedGrades.putIfAbsent(assessment.category, () => [])
          .add(MapEntry(assessment, grade));
    }

    Color letterColor;
    if (report.finalPercentage >= 85) {
      letterColor = const Color(0xFF10B981);
    } else if (report.finalPercentage >= 70) {
      letterColor = const Color(0xFF3B82F6);
    } else if (report.finalPercentage >= 60) {
      letterColor = const Color(0xFFF59E0B);
    } else {
      letterColor = const Color(0xFFEF4444);
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('Student Report Card', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16.0)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Student Profile Card
            Container(
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1E293B), Color(0xFF334155)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20.0),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.04), offset: const Offset(0, 6), blurRadius: 16.0),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            student.name,
                            style: const TextStyle(fontSize: 22.0, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: -0.5),
                          ),
                          const SizedBox(height: 4.0),
                          Text(
                            'Roll Number: ${student.rollNumber}',
                            style: const TextStyle(fontSize: 12.0, color: Color(0xFF94A3B8), fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 2.0),
                          Text(
                            student.email,
                            style: const TextStyle(fontSize: 12.0, color: Color(0xFF64748B)),
                          ),
                        ],
                      ),
                      // Big grade letter badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12.0),
                        decoration: BoxDecoration(
                          color: letterColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(16.0),
                          border: Border.all(color: letterColor.withOpacity(0.3), width: 1.0),
                        ),
                        child: Text(
                          report.letterGrade,
                          style: TextStyle(fontSize: 28.0, fontWeight: FontWeight.w900, color: letterColor),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24.0),
                  const Divider(color: Color(0xFF475569), height: 1.0),
                  const SizedBox(height: 20.0),

                  // GPA and Final score summary
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('FINAL SCORE', style: TextStyle(color: Color(0xFF64748B), fontSize: 10.0, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4.0),
                            Text(
                              '${report.finalPercentage.toStringAsFixed(1)}%',
                              style: const TextStyle(color: Colors.white, fontSize: 20.0, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('GPA CONVERSION', style: TextStyle(color: Color(0xFF64748B), fontSize: 10.0, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4.0),
                            Text(
                              '${report.gpa.toStringAsFixed(2)} / 4.00',
                              style: const TextStyle(color: Colors.white, fontSize: 20.0, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28.0),

            const Text(
              'Category Breakdown',
              style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
            ),
            const SizedBox(height: 12.0),

            // Category bars card
            Container(
              padding: const EdgeInsets.all(20.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: Column(
                children: report.categoryPercentages.entries.map((entry) {
                  final cat = entry.key;
                  final pct = entry.value;

                  Color catColor;
                  if (pct >= 85.0) {
                    catColor = const Color(0xFF10B981);
                  } else if (pct >= 70.0) {
                    catColor = const Color(0xFF3B82F6);
                  } else if (pct >= 60.0) {
                    catColor = const Color(0xFFF59E0B);
                  } else {
                    catColor = const Color(0xFFEF4444);
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(cat, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.0, color: Color(0xFF475569))),
                            Text('${pct.toStringAsFixed(1)}%', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.0, color: catColor)),
                          ],
                        ),
                        const SizedBox(height: 6.0),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4.0),
                          child: LinearProgressIndicator(
                            value: pct / 100.0,
                            minHeight: 8.0,
                            backgroundColor: Colors.grey.shade100,
                            valueColor: AlwaysStoppedAnimation<Color>(catColor),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 28.0),

            const Text(
              'Detailed Grade Sheet',
              style: TextStyle(fontSize: 16.0, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
            ),
            const SizedBox(height: 12.0),

            // Grade Sheet Detail rows grouped by Category
            ...categorizedGrades.entries.where((element) => element.value.isNotEmpty).map((categoryGroup) {
              final String catName = categoryGroup.key;
              final List<MapEntry<Assessment, Grade?>> items = categoryGroup.value;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4.0, 10.0, 4.0, 8.0),
                    child: Text(
                      catName.toUpperCase(),
                      style: const TextStyle(fontSize: 11.0, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.0),
                    ),
                  ),
                  ...items.map((entry) {
                    final assessment = entry.key;
                    final grade = entry.value;
                    final double pct = grade != null ? (grade.scoreObtained / assessment.maxPoints) * 100.0 : 0.0;
                    
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8.0),
                      padding: const EdgeInsets.all(16.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12.0),
                        border: Border.all(color: Colors.grey.shade100),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  assessment.name,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                                ),
                                const SizedBox(height: 2.0),
                                Text(
                                  'Weight contribution: ${assessment.weightPercentage}% of course total',
                                  style: TextStyle(fontSize: 10.5, color: Colors.grey.shade400, fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                grade != null ? '${grade.scoreObtained.toStringAsFixed(1)} / ${assessment.maxPoints.toStringAsFixed(0)}' : 'Ungraded',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                  color: grade != null ? const Color(0xFF1E293B) : Colors.grey.shade400,
                                ),
                              ),
                              if (grade != null) ...[
                                const SizedBox(height: 2.0),
                                Text(
                                  '${pct.toStringAsFixed(0)}% (${GradingService.getLetterGrade(pct)})',
                                  style: TextStyle(fontSize: 11.0, color: pct >= 60.0 ? Colors.green : Colors.red, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              );
            }),
            const SizedBox(height: 24.0),
          ],
        ),
      ),
    );
  }
}
