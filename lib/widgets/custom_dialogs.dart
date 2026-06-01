import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// Modal dialog to input course metadata.
class AddCourseDialog extends StatefulWidget {
  final Function(String code, String name, int creditHours) onAdd;

  const AddCourseDialog({super.key, required this.onAdd});

  @override
  State<AddCourseDialog> createState() => _AddCourseDialogState();
}

class _AddCourseDialogState extends State<AddCourseDialog> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  int _creditHours = 3;

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add New Course'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _codeController,
                decoration: const InputDecoration(
                  labelText: 'Course Code (e.g. CS 101)',
                  hintText: 'CS 101',
                ),
                validator: (value) => value == null || value.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12.0),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Course Name',
                  hintText: 'Introduction to Computer Science',
                ),
                validator: (value) => value == null || value.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Credit Hours:',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  DropdownButton<int>(
                    value: _creditHours,
                    items: [1, 2, 3, 4, 5].map((hours) {
                      return DropdownMenuItem<int>(
                        value: hours,
                        child: Text('$hours Credits'),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _creditHours = val;
                        });
                      }
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              widget.onAdd(_codeController.text.trim(), _nameController.text.trim(), _creditHours);
              Navigator.of(context).pop();
            }
          },
          child: const Text('Create'),
        ),
      ],
    );
  }
}

/// Modal dialog to enroll a new student.
class AddStudentDialog extends StatefulWidget {
  final Function(String name, String rollNumber, String email) onAdd;

  const AddStudentDialog({super.key, required this.onAdd});

  @override
  State<AddStudentDialog> createState() => _AddStudentDialogState();
}

class _AddStudentDialogState extends State<AddStudentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _rollController = TextEditingController();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _rollController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Enroll New Student'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Full Name'),
                validator: (value) => value == null || value.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12.0),
              TextFormField(
                controller: _rollController,
                decoration: const InputDecoration(labelText: 'Roll Number (e.g. CS-001)'),
                validator: (value) => value == null || value.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12.0),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email Address'),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'Required';
                  if (!value.contains('@') || !value.contains('.')) return 'Invalid email';
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              widget.onAdd(_nameController.text.trim(), _rollController.text.trim(), _emailController.text.trim());
              Navigator.of(context).pop();
            }
          },
          child: const Text('Enroll'),
        ),
      ],
    );
  }
}

/// Modal dialog to create an assessment (like a test or homework assignment).
class AddAssessmentDialog extends StatefulWidget {
  final double totalAssignedWeight;
  final Function(String name, String category, double maxPoints, double weightPercentage) onAdd;

  const AddAssessmentDialog({
    super.key,
    required this.totalAssignedWeight,
    required this.onAdd,
  });

  @override
  State<AddAssessmentDialog> createState() => _AddAssessmentDialogState();
}

class _AddAssessmentDialogState extends State<AddAssessmentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _pointsController = TextEditingController(text: '100');
  final _weightController = TextEditingController(text: '10');
  String _category = 'Homework';

  @override
  void dispose() {
    _nameController.dispose();
    _pointsController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double maxPossibleWeight = 100.0 - widget.totalAssignedWeight;

    return AlertDialog(
      title: const Text('Add Assessment'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Assessment Name (e.g. Homework 3)',
                ),
                validator: (value) => value == null || value.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12.0),
              DropdownButtonFormField<String>(
                value: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: ['Homework', 'Quiz', 'Midterm', 'Final'].map((cat) {
                  return DropdownMenuItem<String>(
                    value: cat,
                    child: Text(cat),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _category = val;
                    });
                  }
                },
              ),
              const SizedBox(height: 12.0),
              TextFormField(
                controller: _pointsController,
                decoration: const InputDecoration(labelText: 'Max Points'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null) return 'Required';
                  final numVal = double.tryParse(value);
                  if (numVal == null || numVal <= 0) return 'Must be a positive number';
                  return null;
                },
              ),
              const SizedBox(height: 12.0),
              TextFormField(
                controller: _weightController,
                decoration: InputDecoration(
                  labelText: 'Weight Percentage (%)',
                  helperText: 'Current allocated weight: ${widget.totalAssignedWeight.toStringAsFixed(1)}% (Max: 100%)',
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null) return 'Required';
                  final numVal = double.tryParse(value);
                  if (numVal == null || numVal <= 0 || numVal > maxPossibleWeight) {
                    return 'Must be between 0.1% and ${maxPossibleWeight.toStringAsFixed(1)}%';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              widget.onAdd(
                _nameController.text.trim(),
                _category,
                double.parse(_pointsController.text),
                double.parse(_weightController.text),
              );
              Navigator.of(context).pop();
            }
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}

/// Modal dialog to insert a ToDo checklist task.
class AddTodoDialog extends StatefulWidget {
  final Function(String title, String priority, DateTime dueDate) onAdd;

  const AddTodoDialog({super.key, required this.onAdd});

  @override
  State<AddTodoDialog> createState() => _AddTodoDialogState();
}

class _AddTodoDialogState extends State<AddTodoDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  String _priority = 'Medium';
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Grading Task'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Task Title',
                  hintText: 'Grade Final Projects',
                ),
                validator: (value) => value == null || value.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12.0),
              DropdownButtonFormField<String>(
                value: _priority,
                decoration: const InputDecoration(labelText: 'Priority Level'),
                items: ['Low', 'Medium', 'High'].map((prio) {
                  return DropdownMenuItem<String>(
                    value: prio,
                    child: Text(prio),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _priority = val;
                    });
                  }
                },
              ),
              const SizedBox(height: 16.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Due Date:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4.0),
                      Text(DateFormat('yMMMMd').format(_selectedDate)),
                    ],
                  ),
                  TextButton(
                    onPressed: () => _selectDate(context),
                    child: const Text('Choose Date'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              widget.onAdd(_titleController.text.trim(), _priority, _selectedDate);
              Navigator.of(context).pop();
            }
          },
          child: const Text('Add Task'),
        ),
      ],
    );
  }
}
