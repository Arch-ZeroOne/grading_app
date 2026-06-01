import 'package:flutter/material.dart';
import '../models/course.dart';
import '../services/grading_service.dart';

class CourseCard extends StatelessWidget {
  final Course course;
  final int studentCount;
  final CourseStats stats;
  final VoidCallback onTap;

  const CourseCard({
    super.key,
    required this.course,
    required this.studentCount,
    required this.stats,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final double classAvg = stats.average;
    final String letterGrade = GradingService.getLetterGrade(classAvg);
    
    // Choose theme colors based on performance
    Color gradeColor;
    if (classAvg >= 85.0) {
      gradeColor = const Color(0xFF10B981); // Emerald Green
    } else if (classAvg >= 70.0) {
      gradeColor = const Color(0xFF3B82F6); // Blue
    } else if (classAvg >= 60.0) {
      gradeColor = const Color(0xFFF59E0B); // Amber
    } else if (classAvg > 0.0) {
      gradeColor = const Color(0xFFEF4444); // Red
    } else {
      gradeColor = Colors.grey.shade400;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20.0),
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Colors.grey.shade50],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              offset: const Offset(0, 8),
              blurRadius: 16.0,
            ),
          ],
          border: Border.all(color: Colors.grey.shade100, width: 1.5),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Course Code & Credit badge
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6366F1).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: Text(
                      course.code,
                      style: const TextStyle(
                        fontSize: 12.0,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF6366F1),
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
              const SizedBox(height: 16.0),
              
              // Course Name
              Expanded(
                child: Text(
                  course.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17.0,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                    height: 1.3,
                  ),
                ),
              ),
              
              const SizedBox(height: 16.0),
              const Divider(height: 1.0, thickness: 1.0),
              const SizedBox(height: 16.0),

              // Footer: Student Count & Class Avg
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Students',
                        style: TextStyle(
                          fontSize: 11.0,
                          color: Colors.grey.shade400,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2.0),
                      Text(
                        '$studentCount Enrolled',
                        style: const TextStyle(
                          fontSize: 13.0,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF334155),
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Class Avg',
                        style: TextStyle(
                          fontSize: 11.0,
                          color: Colors.grey.shade400,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2.0),
                      Row(
                        children: [
                          Container(
                            width: 8.0,
                            height: 8.0,
                            decoration: BoxDecoration(
                              color: gradeColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6.0),
                          Text(
                            classAvg > 0.0 ? '${classAvg.toStringAsFixed(1)}% ($letterGrade)' : 'No grades',
                            style: TextStyle(
                              fontSize: 13.0,
                              fontWeight: FontWeight.bold,
                              color: classAvg > 0.0 ? const Color(0xFF1E293B) : Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
