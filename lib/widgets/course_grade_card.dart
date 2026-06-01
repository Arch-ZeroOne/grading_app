import 'package:flutter/material.dart';
import '../models/course.dart';
import '../services/grading_service.dart';

class CourseGradeCard extends StatelessWidget {
  final Course course;
  final StudentCourseReport report;
  final VoidCallback onTap;

  const CourseGradeCard({
    super.key,
    required this.course,
    required this.report,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final double score = report.finalPercentage;
    final String letter = report.letterGrade;
    
    Color accentColor;
    if (score >= 85.0) {
      accentColor = const Color(0xFF10B981); // Emerald Green
    } else if (score >= 70.0) {
      accentColor = const Color(0xFF3B82F6); // Blue
    } else if (score >= 60.0) {
      accentColor = const Color(0xFFF59E0B); // Amber
    } else if (score > 0.0) {
      accentColor = const Color(0xFFEF4444); // Red
    } else {
      accentColor = Colors.grey.shade400;
    }

    return Card(
      elevation: 0.0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.0),
        side: BorderSide(color: Colors.grey.shade100, width: 1.5),
      ),
      margin: const EdgeInsets.only(bottom: 16.0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20.0),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Course Code & Credits
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4F46E5).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: Text(
                      course.code,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF4F46E5),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  Text(
                    '${course.creditHours} Credits',
                    style: TextStyle(
                      fontSize: 11.0,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14.0),

              // Course Name & Grade Badge
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      course.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                        height: 1.25,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16.0),
                  // Grade Letter Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
                    decoration: BoxDecoration(
                      color: accentColor.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12.0),
                      border: Border.all(color: accentColor.withOpacity(0.2), width: 1.0),
                    ),
                    child: Text(
                      score > 0.0 ? letter : '-',
                      style: TextStyle(
                        fontSize: 18.0,
                        fontWeight: FontWeight.w900,
                        color: accentColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18.0),
              
              // Score details and Linear Progress Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Current Score',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Colors.grey.shade400,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    score > 0.0 ? '${score.toStringAsFixed(1)}%' : 'No Grades Yet',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                      color: score > 0.0 ? const Color(0xFF1E293B) : Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8.0),
              
              // Progress track
              ClipRRect(
                borderRadius: BorderRadius.circular(4.0),
                child: LinearProgressIndicator(
                  value: score > 0.0 ? score / 100.0 : 0.0,
                  minHeight: 6.0,
                  backgroundColor: Colors.grey.shade100,
                  valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
