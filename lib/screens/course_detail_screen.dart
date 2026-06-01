import 'package:flutter/material.dart';
import '../models/course.dart';
import '../models/assessment.dart';
import '../models/grade.dart';
import '../models/student.dart';
import '../services/app_state.dart';
import '../services/grading_service.dart';
import '../widgets/custom_charts.dart';

class CourseDetailScreen extends StatefulWidget {
  final AppState appState;
  final Course course;

  const CourseDetailScreen({
    super.key,
    required this.appState,
    required this.course,
  });

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this); // Simplified to 2 tabs: Performance and Gradebook
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Helper: compute class average for a specific assessment
  double _calculateAssessmentClassAverage(String assessmentId) {
    final students = widget.appState.students;
    final courseGrades = widget.appState.getGradesForCourse(widget.course.id);
    final assessmentGrades = courseGrades.where((g) => g.assessmentId == assessmentId).toList();
    
    if (assessmentGrades.isEmpty || students.isEmpty) return 0.0;
    
    final double sum = assessmentGrades.map((e) => e.scoreObtained).reduce((a, b) => a + b);
    return sum / assessmentGrades.length;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final student = widget.appState.currentStudent ?? Student(id: '', name: 'Student', rollNumber: 'N/A', email: '');
        final students = widget.appState.students;
        final assessments = widget.appState.getAssessmentsForCourse(widget.course.id);
        final grades = widget.appState.getGradesForCourse(widget.course.id);
        
        final report = GradingService.calculateStudentReport(student, assessments, grades);
        final stats = GradingService.calculateCourseStats(students, assessments, grades);

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppBar(
            backgroundColor: const Color(0xFF0F172A),
            elevation: 0.0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.course.code,
                  style: const TextStyle(fontSize: 13.0, color: Color(0xFF818CF8), fontWeight: FontWeight.bold),
                ),
                Text(
                  widget.course.name,
                  style: const TextStyle(fontSize: 16.0, color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            bottom: TabBar(
              controller: _tabController,
              labelColor: Colors.white,
              unselectedLabelColor: const Color(0xFF94A3B8),
              indicatorColor: const Color(0xFF6366F1),
              indicatorWeight: 3.0,
              tabs: const [
                Tab(text: 'My Performance'),
                Tab(text: 'Detailed Gradebook'),
              ],
            ),
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              // --- Tab 1: Performance overview ---
              _buildPerformanceTab(report, stats),

              // --- Tab 2: Detailed grades checklist ---
              _buildGradebookTab(assessments, grades, student.id),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPerformanceTab(StudentCourseReport report, CourseStats stats) {
    final letter = report.letterGrade;
    final pct = report.finalPercentage;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Circular Progress & Term Score Card
          Container(
            padding: const EdgeInsets.all(24.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20.0),
              border: Border.all(color: Colors.grey.shade100, width: 1.5),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.01), offset: const Offset(0, 4), blurRadius: 10.0),
              ],
            ),
            child: Column(
              children: [
                const Text(
                  'Current Standing',
                  style: TextStyle(fontSize: 14.0, fontWeight: FontWeight.bold, color: Color(0xFF475569)),
                ),
                const SizedBox(height: 20.0),
                GradeCircularProgress(
                  percentage: pct,
                  letterGrade: letter,
                  size: 120.0,
                ),
                const SizedBox(height: 16.0),
                Text(
                  'GPA Weight: ${report.gpa.toStringAsFixed(2)} / 4.0',
                  style: const TextStyle(fontSize: 13.0, color: Color(0xFF6366F1), fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20.0),

          // Class Comparison Bar (Student score vs Class Average)
          Container(
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20.0),
              border: Border.all(color: Colors.grey.shade100, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Comparison to Classroom',
                  style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                ),
                const SizedBox(height: 16.0),
                ClassComparisonBar(
                  myScore: pct,
                  classAverage: stats.average,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20.0),

          // Category percentages breakdown
          Container(
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20.0),
              border: Border.all(color: Colors.grey.shade100, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Weight Category Breakdown',
                  style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                ),
                const SizedBox(height: 16.0),
                if (report.categoryPercentages.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 16.0),
                      child: Text('No grades recorded for weight calculations.', style: TextStyle(color: Colors.grey, fontSize: 13.0)),
                    ),
                  )
                else
                  ...report.categoryPercentages.entries.map((entry) {
                    final cat = entry.key;
                    final catPct = entry.value;

                    Color trackColor;
                    if (catPct >= 85.0) {
                      trackColor = const Color(0xFF10B981);
                    } else if (catPct >= 70.0) {
                      trackColor = const Color(0xFF3B82F6);
                    } else if (catPct >= 60.0) {
                      trackColor = const Color(0xFFF59E0B);
                    } else {
                      trackColor = const Color(0xFFEF4444);
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(cat, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.0, color: Color(0xFF475569))),
                              Text('${catPct.toStringAsFixed(1)}%', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.0, color: trackColor)),
                            ],
                          ),
                          const SizedBox(height: 6.0),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(3.0),
                            child: LinearProgressIndicator(
                              value: catPct / 100.0,
                              minHeight: 6.0,
                              backgroundColor: Colors.grey.shade100,
                              valueColor: AlwaysStoppedAnimation<Color>(trackColor),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGradebookTab(List<Assessment> assessments, List<Grade> grades, String studentId) {
    if (assessments.isEmpty) {
      return const Center(
        child: Text('No assessments logged for this course yet.', style: TextStyle(color: Colors.grey)),
      );
    }

    // Index grades by assessmentId for the student
    final Map<String, Grade> myGrades = {
      for (var g in grades) if (g.studentId == studentId) g.assessmentId: g
    };

    return ListView.builder(
      padding: const EdgeInsets.all(24.0),
      itemCount: assessments.length,
      itemBuilder: (context, index) {
        final assessment = assessments[index];
        final grade = myGrades[assessment.id];
        final double score = grade?.scoreObtained ?? -1.0;
        final double pct = score >= 0.0 ? (score / assessment.maxPoints) * 100.0 : 0.0;
        final double avg = _calculateAssessmentClassAverage(assessment.id);

        Color badgeColor = Colors.grey;
        if (score >= 0.0) {
          if (pct >= 85.0) {
            badgeColor = const Color(0xFF10B981);
          } else if (pct >= 70.0) {
            badgeColor = const Color(0xFF3B82F6);
          } else if (pct >= 60.0) {
            badgeColor = const Color(0xFFF59E0B);
          } else {
            badgeColor = const Color(0xFFEF4444);
          }
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 12.0),
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.0),
            border: Border.all(color: Colors.grey.shade100),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          assessment.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5, color: Color(0xFF0F172A)),
                        ),
                        const SizedBox(height: 2.0),
                        Text(
                          'Category: ${assessment.category} • Weight: ${assessment.weightPercentage}% of final score',
                          style: TextStyle(fontSize: 10.5, color: Colors.grey.shade400, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  // Score Indicator
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                    decoration: BoxDecoration(
                      color: score >= 0.0 ? badgeColor.withOpacity(0.08) : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: Text(
                      score >= 0.0 ? '${score.toStringAsFixed(1)} / ${assessment.maxPoints.toStringAsFixed(0)}' : 'Ungraded',
                      style: TextStyle(
                        fontSize: 12.0,
                        fontWeight: FontWeight.bold,
                        color: score >= 0.0 ? badgeColor : Colors.grey.shade500,
                      ),
                    ),
                  ),
                ],
              ),
              
              // If graded, show comparison to class average
              if (score >= 0.0) ...[
                const SizedBox(height: 12.0),
                const Divider(height: 1.0, thickness: 1.0),
                const SizedBox(height: 12.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Class average: ${avg.toStringAsFixed(1)} / ${assessment.maxPoints.toStringAsFixed(0)}',
                      style: TextStyle(fontSize: 11.0, color: Colors.grey.shade500, fontWeight: FontWeight.w500),
                    ),
                    Text(
                      score >= avg ? 'Above Average (+${(score - avg).toStringAsFixed(1)})' : 'Below Average (-${(avg - score).toStringAsFixed(1)})',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                        color: score >= avg ? Colors.green : Colors.amber.shade700,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
