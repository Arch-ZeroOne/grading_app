import '../models/course.dart';
import '../models/student.dart';
import '../models/assessment.dart';
import '../models/grade.dart';
import 'grading_repository.dart';

class MockGradingRepository implements GradingRepository {
  final List<Course> _courses = [];
  final List<Student> _students = [];
  final List<Assessment> _assessments = [];
  final List<Grade> _grades = [];

  MockGradingRepository() {
    _seedData();
  }

  void _seedData() {
    // 1. Seed Courses
    final cs101 = Course(id: 'c_cs101', code: 'CS 101', name: 'Introduction to Computer Science', creditHours: 3);
    final math201 = Course(id: 'c_math201', code: 'MATH 201', name: 'Calculus II', creditHours: 4);
    final eng102 = Course(id: 'c_eng102', code: 'ENG 102', name: 'Creative Writing Workshop', creditHours: 3);

    _courses.addAll([cs101, math201, eng102]);

    // 2. Seed Students
    final s1 = Student(id: 's1', name: 'Alice Vance', rollNumber: 'CS-2026-01', email: 'alice@university.edu');
    final s2 = Student(id: 's2', name: 'Bob Sterling', rollNumber: 'CS-2026-02', email: 'bob@university.edu');
    final s3 = Student(id: 's3', name: 'Charlie Miller', rollNumber: 'MA-2026-08', email: 'charlie@university.edu');
    final s4 = Student(id: 's4', name: 'Diana Prince', rollNumber: 'EG-2026-12', email: 'diana@university.edu');
    final s5 = Student(id: 's5', name: 'Ethan Hunt', rollNumber: 'CS-2026-03', email: 'ethan@university.edu');
    final s6 = Student(id: 's6', name: 'Fiona Stark', rollNumber: 'MA-2026-09', email: 'fiona@university.edu');
    final s7 = Student(id: 's7', name: 'George Costanza', rollNumber: 'EG-2026-15', email: 'george@university.edu');
    final s8 = Student(id: 's8', name: 'Hannah Baker', rollNumber: 'CS-2026-04', email: 'hannah@university.edu');
    
    _students.addAll([s1, s2, s3, s4, s5, s6, s7, s8]);

    // 3. Seed Assessments for CS 101
    final csA1 = Assessment(id: 'a_cs_hw1', courseId: cs101.id, name: 'Homework 1: Control Flows', category: 'Homework', maxPoints: 100, weightPercentage: 10);
    final csA2 = Assessment(id: 'a_cs_hw2', courseId: cs101.id, name: 'Homework 2: OOP Principles', category: 'Homework', maxPoints: 100, weightPercentage: 10);
    final csA3 = Assessment(id: 'a_cs_q1', courseId: cs101.id, name: 'Quiz 1: Recursion & Scope', category: 'Quiz', maxPoints: 50, weightPercentage: 10);
    final csA4 = Assessment(id: 'a_cs_mid', courseId: cs101.id, name: 'Midterm Exam', category: 'Midterm', maxPoints: 100, weightPercentage: 30);
    final csA5 = Assessment(id: 'a_cs_fin', courseId: cs101.id, name: 'Final App Project', category: 'Final', maxPoints: 100, weightPercentage: 40);

    // Seed Assessments for MATH 201
    final maA1 = Assessment(id: 'a_ma_hw1', courseId: math201.id, name: 'Limits & Derivatives Refresher', category: 'Homework', maxPoints: 100, weightPercentage: 15);
    final maA2 = Assessment(id: 'a_ma_hw2', courseId: math201.id, name: 'Integration Techniques', category: 'Homework', maxPoints: 100, weightPercentage: 15);
    final maA3 = Assessment(id: 'a_ma_mid', courseId: math201.id, name: 'Midterm Integration Exam', category: 'Midterm', maxPoints: 100, weightPercentage: 30);
    final maA4 = Assessment(id: 'a_ma_fin', courseId: math201.id, name: 'Final Series & Sequences Exam', category: 'Final', maxPoints: 120, weightPercentage: 40);

    // Seed Assessments for ENG 102
    final egA1 = Assessment(id: 'a_eg_p1', courseId: eng102.id, name: 'Short Story Submission', category: 'Homework', maxPoints: 50, weightPercentage: 20);
    final egA2 = Assessment(id: 'a_eg_p2', courseId: eng102.id, name: 'Poetry Portfolio', category: 'Homework', maxPoints: 50, weightPercentage: 20);
    final egA3 = Assessment(id: 'a_eg_mid', courseId: eng102.id, name: 'In-Class Essay', category: 'Midterm', maxPoints: 100, weightPercentage: 20);
    final egA4 = Assessment(id: 'a_eg_fin', courseId: eng102.id, name: 'Novella Draft (Final)', category: 'Final', maxPoints: 100, weightPercentage: 40);

    _assessments.addAll([
      csA1, csA2, csA3, csA4, csA5,
      maA1, maA2, maA3, maA4,
      egA1, egA2, egA3, egA4
    ]);

    // 4. Seed Grades for CS 101 (All students enrolled)
    final Map<String, List<double>> csScores = {
      's1': [95, 98, 48, 88, 92], // A
      's2': [78, 82, 38, 70, 75], // C
      's3': [88, 85, 42, 80, 84], // B
      's4': [92, 90, 46, 85, 89], // A-
      's5': [55, 60, 25, 50, 58], // F/D
      's6': [84, 88, 40, 78, 82], // B
      's7': [65, 70, 32, 62, 68], // D
      's8': [98, 95, 49, 94, 96], // A
    };

    csScores.forEach((studentId, scores) {
      _grades.add(Grade(id: 'g_${studentId}_cs1', studentId: studentId, assessmentId: csA1.id, scoreObtained: scores[0]));
      _grades.add(Grade(id: 'g_${studentId}_cs2', studentId: studentId, assessmentId: csA2.id, scoreObtained: scores[1]));
      _grades.add(Grade(id: 'g_${studentId}_cs3', studentId: studentId, assessmentId: csA3.id, scoreObtained: scores[2]));
      _grades.add(Grade(id: 'g_${studentId}_cs4', studentId: studentId, assessmentId: csA4.id, scoreObtained: scores[3]));
      _grades.add(Grade(id: 'g_${studentId}_cs5', studentId: studentId, assessmentId: csA5.id, scoreObtained: scores[4]));
    });

    // Seed Grades for MATH 201 (Enrolled: s1, s2, s3, s5, s6, s8)
    final Map<String, List<double>> maScores = {
      's1': [90, 92, 85, 110], // A
      's2': [70, 68, 62, 80],  // C
      's3': [82, 85, 78, 98],  // B
      's5': [50, 48, 45, 55],  // F
      's6': [88, 90, 82, 102], // B+
      's8': [96, 98, 94, 116], // A
    };

    maScores.forEach((studentId, scores) {
      _grades.add(Grade(id: 'g_${studentId}_ma1', studentId: studentId, assessmentId: maA1.id, scoreObtained: scores[0]));
      _grades.add(Grade(id: 'g_${studentId}_ma2', studentId: studentId, assessmentId: maA2.id, scoreObtained: scores[1]));
      _grades.add(Grade(id: 'g_${studentId}_ma3', studentId: studentId, assessmentId: maA3.id, scoreObtained: scores[2]));
      _grades.add(Grade(id: 'g_${studentId}_ma4', studentId: studentId, assessmentId: maA4.id, scoreObtained: scores[3]));
    });

    // Seed Grades for ENG 102 (Enrolled: s1, s3, s4, s6, s7)
    final Map<String, List<double>> egScores = {
      's1': [48, 46, 92, 94], // A
      's3': [40, 42, 80, 82], // B
      's4': [46, 48, 90, 95], // A
      's6': [42, 40, 82, 80], // B
      's7': [32, 35, 68, 70], // D
    };

    egScores.forEach((studentId, scores) {
      _grades.add(Grade(id: 'g_${studentId}_eg1', studentId: studentId, assessmentId: egA1.id, scoreObtained: scores[0]));
      _grades.add(Grade(id: 'g_${studentId}_eg2', studentId: studentId, assessmentId: egA2.id, scoreObtained: scores[1]));
      _grades.add(Grade(id: 'g_${studentId}_eg3', studentId: studentId, assessmentId: egA3.id, scoreObtained: scores[2]));
      _grades.add(Grade(id: 'g_${studentId}_eg4', studentId: studentId, assessmentId: egA4.id, scoreObtained: scores[3]));
    });
  }

  @override
  Future<List<Course>> getCourses() async {
    await Future.delayed(const Duration(milliseconds: 100));
    return List.of(_courses);
  }

  @override
  Future<List<Student>> getStudents() async {
    await Future.delayed(const Duration(milliseconds: 100));
    return List.of(_students);
  }

  @override
  Future<List<Assessment>> getAssessments(String courseId) async {
    await Future.delayed(const Duration(milliseconds: 100));
    return _assessments.where((element) => element.courseId == courseId).toList();
  }

  @override
  Future<List<Grade>> getGrades(String courseId) async {
    await Future.delayed(const Duration(milliseconds: 100));
    final assessmentsForCourse = _assessments.where((element) => element.courseId == courseId).map((e) => e.id).toSet();
    return _grades.where((element) => assessmentsForCourse.contains(element.assessmentId)).toList();
  }

  @override
  Future<Course> addCourse(Course course) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final newCourse = course.copyWith(
      id: 'course_${DateTime.now().millisecondsSinceEpoch}',
    );
    _courses.add(newCourse);
    return newCourse;
  }

  @override
  Future<Student> addStudent(Student student) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final newStudent = student.copyWith(
      id: 'student_${DateTime.now().millisecondsSinceEpoch}',
    );
    _students.add(newStudent);
    return newStudent;
  }

  @override
  Future<Assessment> addAssessment(Assessment assessment) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final newAssessment = assessment.copyWith(
      id: 'assessment_${DateTime.now().millisecondsSinceEpoch}',
    );
    _assessments.add(newAssessment);
    return newAssessment;
  }

  @override
  Future<void> saveGrades(List<Grade> grades) async {
    await Future.delayed(const Duration(milliseconds: 200));
    for (var grade in grades) {
      final index = _grades.indexWhere(
        (g) => g.studentId == grade.studentId && g.assessmentId == grade.assessmentId
      );
      if (index != -1) {
        _grades[index] = grade;
      } else {
        final newGrade = grade.copyWith(
          id: 'grade_${DateTime.now().millisecondsSinceEpoch}_${grade.studentId.hashCode}',
        );
        _grades.add(newGrade);
      }
    }
  }
}
