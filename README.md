# Academica Teacher Gradebook & Task checklist

Academica is a modern, high-aesthetic Flutter application designed for teachers to manage course grades, enroll students, track student performance metrics, and stay organized using a structured task checklist.

The application is written strictly following **Object-Oriented Programming (OOP)** patterns and features a **Repository Pattern** decoupled from the UI. It integrates a **ToDo feature** with **Firebase REST API client placeholders** (which automatically fallback to safe local memory storage if left empty).

---

## 📁 Folder Structure

The project code is organized into a modular folder structure to maintain high decoupling:

```
lib/
├── main.dart                       # App entrance point, ThemeData styling, Auth router
├── models/                         # Data contracts representing core business entities
│   ├── course.dart                 # Subject/Course metadata
│   ├── student.dart                # Student identifiers & profile info
│   ├── assessment.dart             # Weighted course evaluation item configuration
│   ├── grade.dart                  # Student performance score per assessment
│   ├── todo.dart                   # Checklist task profile
│   └── user.dart                   # Teacher session model
├── repositories/                   # Abstract Repository interfaces & implementations
│   ├── auth_repository.dart        # Interface for login/registration operations
│   ├── firebase_auth_repository.dart# REST Auth endpoint controller with Local Fallback
│   ├── todo_repository.dart        # Interface for checklist CRUD operations
│   ├── firebase_todo_repository.dart# Realtime Database REST client with Local Fallback
│   ├── grading_repository.dart     # Interface for student, class & grade databases
│   └── mock_grading_repository.dart# In-memory mock database seeded with mock records
├── services/                       # Central calculators and state containers
│   ├── app_state.dart              # Global State controller extending ChangeNotifier
│   └── grading_service.dart        # Core formulas for weighted scores, GPA & analytics
├── widgets/                        # Reusable visual interface blocks
│   ├── course_card.dart            # Course profile cards displaying class averages
│   ├── stat_card.dart              # Hero metrics displays
│   ├── todo_list_item.dart         # Checklist entry tiles
│   ├── custom_charts.dart          # Custom-painted Grade Progress radial & Bar charts
│   └── custom_dialogs.dart         # Add forms sheets (Course, Student, Assessment, Task)
└── screens/                        # Modular view layout targets
    ├── login_screen.dart           # Username/password entry form
    ├── register_screen.dart        # Account sign-up form
    ├── main_navigation_holder.dart # Shell with Bottom Navigation bar tabs
    ├── dashboard_screen.dart       # Course catalogs overview & general class metrics
    ├── course_detail_screen.dart   # Tabbed view showing class charts, assessment logs & matrix
    ├── grade_entry_screen.dart     # Matrix form sheet to assign student points
    ├── student_report_screen.dart  # Visual academic report card for specific students
    └── todo_screen.dart            # Todo checklist with connection alert banners
```

---

## 🛠️ OOP Architecture & Design Patterns

We applied several key Object-Oriented Programming principles to ensure this application scales easily:

### 1. Abstraction (Repository Pattern)
We created abstract contracts (e.g. `AuthRepository`, `TodoRepository`, `GradingRepository`) defining required methods. The UI and the global state `AppState` only interact with these abstract contracts. They do not know whether the database is saved in a local mock repository, SQL database, or Firebase. This is the **Dependency Inversion Principle**.

```mermaid
graph LR
  UI([Widgets / Screens]) --> AppState[AppState Controller]
  AppState --> AuthRepo[AuthRepository Interface]
  AppState --> TodoRepo[TodoRepository Interface]
  
  AuthRepo -. implements .-> FirebaseAuthRepo[FirebaseAuthRepository]
  TodoRepo -. implements .-> FirebaseTodoRepo[FirebaseTodoRepository]
  
  FirebaseAuthRepo --> Firebase[Firebase Auth REST API / Local Fallback]
  FirebaseTodoRepo --> FirebaseDB[Firebase Database REST API / Local Fallback]
```

### 2. Encapsulation
All model entities (`User`, `Todo`, `Course`, `Student`, `Assessment`, `Grade`) have private or final properties. They can only be modified via copy constructor modifiers (`copyWith`) or instantiated via standard formats (`fromJson`), protecting internal state integrity.

### 3. Polymorphism
Concrete implementations (`FirebaseAuthRepository`, `FirebaseTodoRepository`, `MockGradingRepository`) implement their parent abstract classes. At runtime, we supply the concrete implementation. If we decide to swap our local memory repository with SQLite, we simply write a new class `SqliteTodoRepository implements TodoRepository` and swap the instantiation line in `AppState`. No other file changes!

---

## ✏️ Function Implementation Details

Here is an explanation of what each core class and method does:

### 1. `GradingService` (`lib/services/grading_service.dart`)
This utility class contains stateless mathematical functions for computing grades.

*   `calculateStudentReport(student, assessments, grades)`:
    *   **Logic**: Finds all assessments in a course and the student's corresponding scores. It groups them by category (Homework, Quiz, Midterm, Final). For each category, it sums the scores obtained and divides by the sum of max points to calculate a category percentage.
    *   It then aggregates these percentages by multiplying them by the category weight, but dynamically handles incomplete configurations: it scales weights based on *active* categories (those with at least one assessment) so students are graded fairly even if the final exam has not been created yet.
*   `calculateCourseStats(students, assessments, grades)`:
    *   **Logic**: Aggregates final percentages across all enrolled students to compute the class average, highest grade, lowest grade, and pass rate (percentage of students with a final grade $\ge 60\%$). It also loops through letters to create a distribution frequency chart (number of A's, B's, etc.).
*   `getLetterGrade(score)` & `getGpaPoints(score)`:
    *   **Logic**: Standard conditional mapping converting double percentages to standard academic letter brackets (A, A-, B+, etc.) and GPA points on a 4.0 scale.

### 2. `AppState` (`lib/services/app_state.dart`)
Our central state provider extending `ChangeNotifier`. It acts as a controller orchestrating data updates.

*   `login(username, password)` & `register(username, password)`: Updates `_currentUser` and calls `loadAllData()` upon success. Catches repository exceptions and updates `errorMessage`.
*   `loadAllData()`: Triggers loading sequences, downloads courses, students, and tasks asynchronously, and groups grades and assessments by course ID in quick-lookup caches.
*   `addCourse()` / `addStudent()` / `addAssessment()`: Instantiates local model templates and pushes them to repositories. Once saved, appends the saved item to the UI state lists and triggers a widget rebuild via `notifyListeners()`.
*   `toggleTodo(todo)` & `deleteTodo(id)`: Employs **Optimistic UI Updates**. It immediately updates the task list in local memory and triggers a repaint so the app feels extremely fast. It makes the network call in the background. If the API call fails, it rolls back the changes and alerts the teacher.

### 3. `FirebaseAuthRepository` & `FirebaseTodoRepository`
These repositories handle network data synchronization.

*   **Firebase Check**: They inspect the constants `firebaseApiKey`, `firebaseAuthUrl`, and `databaseUrl`. If these are empty strings, the repository logs a warning message and triggers a **local memory fallback** using a pre-populated static array, allowing you to test everything in the UI immediately without compiling errors.
*   **Sign In / Registration REST calls**: Pushes username (mapped to local dummy email addresses) and password payloads to the Google Identity REST endpoints using `http.post`.
*   **Todo CRUD REST calls**: Interfaces with the Firebase Realtime Database REST API:
    *   `fetchTodos()`: Calls GET request on `databaseUrl/todos.json`.
    *   `addTodo(todo)`: Calls POST request on `databaseUrl/todos.json` and parses the response to retrieve the assigned UUID.
    *   `updateTodo(todo)`: Calls PUT request on `databaseUrl/todos/${todo.id}.json` to overwrite state.
    *   `deleteTodo(id)`: Calls DELETE request on `databaseUrl/todos/$id.json`.

---

## 🔒 Setting up Firebase Connectors

To connect the application to your Firebase Backend, locate the following configuration blocks and input your project's credentials:

### 1. Setup Authentication endpoints in `lib/repositories/firebase_auth_repository.dart`:
```dart
// Line 11
static const String firebaseApiKey = 'YOUR_WEB_API_KEY_HERE';
```
*(You can obtain the Web API Key in your Firebase Console under Project Settings -> General).*

### 2. Setup Database endpoints in `lib/repositories/firebase_todo_repository.dart`:
```dart
// Line 9
static const String databaseUrl = 'https://YOUR-PROJECT-ID-default-rtdb.firebaseio.com';
```
*(Remember to configure read/write rules in your Firebase Realtime Database Console so that the REST calls are authorized).*
