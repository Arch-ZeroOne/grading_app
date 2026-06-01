import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/todo.dart';

class TodoListItem extends StatelessWidget {
  final Todo todo;
  final ValueChanged<bool?>? onToggle;
  final VoidCallback onDelete;

  const TodoListItem({
    super.key,
    required this.todo,
    required this.onToggle,
    required this.onDelete,
  });

  Color _getPriorityColor() {
    switch (todo.priority) {
      case 'High':
        return const Color(0xFFEF4444); // Red
      case 'Medium':
        return const Color(0xFFF59E0B); // Amber
      case 'Low':
      default:
        return const Color(0xFF3B82F6); // Blue
    }
  }

  String _getDueDateText() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(todo.dueDate.year, todo.dueDate.month, todo.dueDate.day);
    final difference = due.difference(today).inDays;

    if (difference == 0) {
      return 'Due Today';
    } else if (difference == 1) {
      return 'Due Tomorrow';
    } else if (difference == -1) {
      return 'Overdue by 1 day';
    } else if (difference < -1) {
      return 'Overdue by ${difference.abs()} days';
    } else {
      return 'Due in $difference days (${DateFormat('MMM d').format(todo.dueDate)})';
    }
  }

  bool _isOverdue() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(todo.dueDate.year, todo.dueDate.month, todo.dueDate.day);
    return due.isBefore(today) && !todo.isCompleted;
  }

  @override
  Widget build(BuildContext context) {
    final Color priorityColor = _getPriorityColor();
    final bool overdue = _isOverdue();

    return Container(
      margin: const EdgeInsets.only(bottom: 12.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            offset: const Offset(0, 4),
            blurRadius: 8.0,
          ),
        ],
        border: Border.all(
          color: todo.isCompleted 
              ? Colors.grey.shade100 
              : (overdue ? Colors.red.shade100 : Colors.grey.shade100),
          width: 1.5,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.0),
        child: IntrinsicHeight(
          child: Row(
            children: [
              // Priority bar indicator
              Container(
                width: 5.0,
                color: todo.isCompleted ? Colors.grey.shade300 : priorityColor,
              ),
              const SizedBox(width: 12.0),
              
              // Checkbox
              Checkbox(
                value: todo.isCompleted,
                onChanged: onToggle,
                activeColor: const Color(0xFF6366F1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5.0),
                ),
              ),
              const SizedBox(width: 4.0),
              
              // Text Content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        todo.title,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          color: todo.isCompleted 
                              ? Colors.grey.shade400 
                              : const Color(0xFF1E293B),
                          decoration: todo.isCompleted 
                              ? TextDecoration.lineThrough 
                              : TextDecoration.none,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 6.0),
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 11.0,
                            color: overdue ? Colors.red : Colors.grey.shade400,
                          ),
                          const SizedBox(width: 4.0),
                          Text(
                            _getDueDateText(),
                            style: TextStyle(
                              fontSize: 11.0,
                              fontWeight: FontWeight.w600,
                              color: overdue 
                                  ? const Color(0xFFEF4444) 
                                  : (todo.isCompleted ? Colors.grey.shade400 : Colors.grey.shade500),
                            ),
                          ),
                          const SizedBox(width: 12.0),
                          // Mini Priority Label
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
                            decoration: BoxDecoration(
                              color: todo.isCompleted 
                                  ? Colors.grey.shade100 
                                  : priorityColor.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(4.0),
                            ),
                            child: Text(
                              todo.priority.toUpperCase(),
                              style: TextStyle(
                                fontSize: 9.0,
                                fontWeight: FontWeight.bold,
                                color: todo.isCompleted ? Colors.grey : priorityColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Delete button
              IconButton(
                icon: const Icon(
                  Icons.delete_outline,
                  color: Color(0xFF94A3B8),
                  size: 20.0,
                ),
                onPressed: onDelete,
              ),
              const SizedBox(width: 8.0),
            ],
          ),
        ),
      ),
    );
  }
}
