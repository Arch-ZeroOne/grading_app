import 'package:flutter/material.dart';
import '../services/app_state.dart';
import '../widgets/todo_list_item.dart';
import '../widgets/custom_dialogs.dart';

class TodoScreen extends StatefulWidget {
  final AppState appState;

  const TodoScreen({
    super.key,
    required this.appState,
  });

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  String _filter = 'All'; // 'All', 'Pending', 'Completed'

  void _showAddTaskDialog() {
    showDialog(
      context: context,
      builder: (context) => AddTodoDialog(
        onAdd: (title, priority, dueDate) async {
          await widget.appState.addTodo(title, priority, dueDate);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Study task added to planner')),
            );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final todos = widget.appState.todos;
        final isFirebaseReady = widget.appState.isFirebaseTodoConfigured;

        // Apply filters
        final filteredTodos = todos.where((element) {
          if (_filter == 'Pending') return !element.isCompleted;
          if (_filter == 'Completed') return element.isCompleted;
          return true; // 'All'
        }).toList();

        // Sort by priority (High -> Medium -> Low) and due date
        filteredTodos.sort((a, b) {
          if (a.isCompleted != b.isCompleted) {
            return a.isCompleted ? 1 : -1;
          }
          final priorityWeights = {'High': 3, 'Medium': 2, 'Low': 1};
          final weightA = priorityWeights[a.priority] ?? 2;
          final weightB = priorityWeights[b.priority] ?? 2;
          if (weightA != weightB) {
            return weightB.compareTo(weightA); // Higher weight first
          }
          return a.dueDate.compareTo(b.dueDate);
        });

        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppBar(
            backgroundColor: const Color(0xFF0F172A),
            elevation: 0.0,
            title: const Text(
              'Academic Planner',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 18.0),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.add, color: Colors.white),
                onPressed: _showAddTaskDialog,
                tooltip: 'Add Task',
              ),
            ],
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Firebase API Empty / Warning Banner
              if (!isFirebaseReady)
                Container(
                  margin: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 4.0),
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7), // Amber yellow warning fill
                    borderRadius: BorderRadius.circular(12.0),
                    border: Border.all(color: const Color(0xFFF59E0B).withOpacity(0.3), width: 1.0),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.warning_amber_rounded, color: Color(0xFFD97706), size: 20.0),
                      const SizedBox(width: 12.0),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Local Sandbox Mode',
                              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF92400E)),
                            ),
                            const SizedBox(height: 2.0),
                            Text(
                              'Firebase database endpoints are empty. Your study tasks will be saved in local RAM memory and reset on restart.',
                              style: TextStyle(fontSize: 10.5, color: const Color(0xFFB45309).withOpacity(0.9), height: 1.3),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

              // 2. Filter tabs control bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 8.0),
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'All', label: Text('All Goals')),
                    ButtonSegment(value: 'Pending', label: Text('Pending')),
                    ButtonSegment(value: 'Completed', label: Text('Completed')),
                  ],
                  selected: {_filter},
                  onSelectionChanged: (newSelection) {
                    setState(() {
                      _filter = newSelection.first;
                    });
                  },
                  showSelectedIcon: false,
                  style: SegmentedButton.styleFrom(
                    backgroundColor: Colors.white,
                    selectedBackgroundColor: const Color(0xFF4F46E5),
                    selectedForegroundColor: Colors.white,
                    foregroundColor: const Color(0xFF64748B),
                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                  ),
                ),
              ),

              // 3. Tasks list
              Expanded(
                child: filteredTodos.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _filter == 'Completed' ? Icons.check_circle_outline : Icons.checklist_rtl_outlined,
                              size: 48.0,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 12.0),
                            Text(
                              _filter == 'Completed'
                                  ? 'No completed planner items.'
                                  : (_filter == 'Pending' ? 'No pending planner items.' : 'Academic planner is empty.'),
                              style: const TextStyle(
                                color: Colors.grey,
                                fontWeight: FontWeight.bold,
                                fontSize: 14.0,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                        itemCount: filteredTodos.length,
                        itemBuilder: (context, index) {
                          final item = filteredTodos[index];
                          return TodoListItem(
                            todo: item,
                            onToggle: (val) async {
                              await widget.appState.toggleTodo(item);
                            },
                            onDelete: () async {
                              final title = item.title;
                              await widget.appState.deleteTodo(item.id);
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Removed "$title"'),
                                    action: SnackBarAction(
                                      label: 'Undo',
                                      textColor: Colors.indigo.shade200,
                                      onPressed: () async {
                                        await widget.appState.addTodo(item.title, item.priority, item.dueDate);
                                      },
                                    ),
                                  ),
                                );
                              }
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: _showAddTaskDialog,
            backgroundColor: const Color(0xFF4F46E5),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}
