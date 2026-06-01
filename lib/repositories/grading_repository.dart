import '../models/course.dart';
import '../models/student.dart';
import '../models/assessment.dart';
import '../models/grade.dart';

abstract class GradingRepository {
  Future<List<Course>> getCourses();
  Future<List<Student>> getStudents();
  Future<List<Assessment>> getAssessments(String courseId);
  Future<List<Grade>> getGrades(String courseId);
  
  Future<Course> addCourse(Course course);
  Future<Student> addStudent(Student student);
  Future<Assessment> addAssessment(Assessment assessment);
  Future<void> saveGrades(List<Grade> grades);
}
