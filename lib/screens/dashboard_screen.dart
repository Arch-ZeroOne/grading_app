import 'package:flutter/material.dart';
import '../models/student.dart';
import '../services/app_state.dart';
import '../services/grading_service.dart';
import '../widgets/course_grade_card.dart';
import '../widgets/stat_card.dart';
import 'course_detail_screen.dart';

class DashboardScreen extends StatelessWidget {
  final AppState appState;
  final VoidCallback onLogout;

  const DashboardScreen({
    super.key,
    required this.appState,
    required this.onLogout,
  });

  // Calculate Cumulative GPA (weighted by Course Credit Hours)
  double _calculateCumulativeGpa() {
    final student = appState.currentStudent;
    if (student == null) return 0.0;

    double weightedGpaSum = 0.0;
    int totalCredits = 0;

    for (var course in appState.courses) {
      final assessments = appState.getAssessmentsForCourse(course.id);
      final grades = appState.getGradesForCourse(course.id);
      
      // Check if student has any grades in this course
      final hasGrades = grades.any((g) => g.studentId == student.id);
      if (hasGrades) {
        final report = GradingService.calculateStudentReport(student, assessments, grades);
        weightedGpaSum += report.gpa * course.creditHours;
        totalCredits += course.creditHours;
      }
    }

    return totalCredits > 0 ? weightedGpaSum / totalCredits : 0.0;
  }

  // Calculate Weighted Semester Average Percentage
  double _calculateTermAverage() {
    final student = appState.currentStudent;
    if (student == null) return 0.0;

    double weightedScoreSum = 0.0;
    int totalCredits = 0;

    for (var course in appState.courses) {
      final assessments = appState.getAssessmentsForCourse(course.id);
      final grades = appState.getGradesForCourse(course.id);

      final hasGrades = grades.any((g) => g.studentId == student.id);
      if (hasGrades) {
        final report = GradingService.calculateStudentReport(student, assessments, grades);
        weightedScoreSum += report.finalPercentage * course.creditHours;
        totalCredits += course.creditHours;
      }
    }

    return totalCredits > 0 ? weightedScoreSum / totalCredits : 0.0;
  }

  // Calculate Total Credit Hours Completed
  int _calculateTotalCredits() {
    final student = appState.currentStudent;
    if (student == null) return 0;

    int totalCredits = 0;
    for (var course in appState.courses) {
      final grades = appState.getGradesForCourse(course.id);
      final hasGrades = grades.any((g) => g.studentId == student.id);
      if (hasGrades) {
        totalCredits += course.creditHours;
      }
    }
    return totalCredits;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final student = appState.currentStudent;
        final courses = appState.courses;
        final cumGpa = _calculateCumulativeGpa();
        final termAvg = _calculateTermAverage();
        final totalCredits = _calculateTotalCredits();

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          body: CustomScrollView(
            slivers: [
              // 1. Sleek Dashboard Header
              SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(24.0, 56.0, 24.0, 32.0),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(32.0),
                      bottomRight: Radius.circular(32.0),
                    ),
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
                                'Academic Portal',
                                style: TextStyle(
                                  color: Colors.indigo.shade200,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 4.0),
                              Text(
                                student?.name ?? 'Student',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24.0,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 2.0),
                              Text(
                                'Roll No: ${student?.rollNumber ?? 'N/A'}',
                                style: TextStyle(
                                  color: Colors.grey.shade400,
                                  fontSize: 12.0,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          IconButton(
                            icon: const Icon(Icons.logout_outlined, color: Colors.white),
                            onPressed: onLogout,
                            tooltip: 'Log Out',
                          ),
                        ],
                      ),
                      const SizedBox(height: 28.0),
                      
                      // 2. High-aesthetic Stats cards inside the header
                      Row(
                        children: [
                          Expanded(
                            child: StatCard(
                              title: 'CUMULATIVE GPA',
                              value: cumGpa > 0 ? cumGpa.toStringAsFixed(2) : 'N/A',
                              subtitle: 'Weighted scale 4.0',
                              icon: Icons.school_outlined,
                              accentColor: const Color(0xFF6366F1),
                            ),
                          ),
                          const SizedBox(width: 16.0),
                          Expanded(
                            child: StatCard(
                              title: 'SEMESTER AVG',
                              value: termAvg > 0 ? '${termAvg.toStringAsFixed(1)}%' : 'N/A',
                              subtitle: 'Overall academic avg',
                              icon: Icons.trending_up,
                              accentColor: const Color(0xFF10B981),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16.0),
                      // Mini full-width secondary metric
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.04),
                          borderRadius: BorderRadius.circular(12.0),
                          border: Border.all(color: Colors.white.withOpacity(0.05), width: 1.0),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total Registered Credit Hours:',
                              style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12.0, fontWeight: FontWeight.w500),
                            ),
                            Text(
                              '$totalCredits Credits',
                              style: const TextStyle(color: Colors.white, fontSize: 13.0, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 3. Section label
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24.0, 24.0, 24.0, 12.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Your Enrolled Courses',
                        style: TextStyle(
                          fontSize: 18.0,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      Text(
                        '${courses.length} Courses',
                        style: TextStyle(
                          fontSize: 12.0,
                          color: Colors.grey.shade400,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 4. Grid of student grades
              if (courses.isEmpty)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 60.0),
                    child: Center(
                      child: Text(
                        'No enrolled courses found.',
                        style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final course = courses[index];
                        final assessments = appState.getAssessmentsForCourse(course.id);
                        final grades = appState.getGradesForCourse(course.id);
                        
                        // Calculate report for active student
                        final report = GradingService.calculateStudentReport(
                          student ?? Student(id: '', name: 'Student', rollNumber: 'N/A', email: ''),
                          assessments,
                          grades,
                        );

                        return CourseGradeCard(
                          course: course,
                          report: report,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => CourseDetailScreen(
                                  appState: appState,
                                  course: course,
                                ),
                              ),
                            );
                          },
                        );
                      },
                      childCount: courses.length,
                    ),
                  ),
                ),
                
              const SliverToBoxAdapter(child: SizedBox(height: 32.0)),
            ],
          ),
        );
      },
    );
  }
}
