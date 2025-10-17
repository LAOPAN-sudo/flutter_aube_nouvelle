import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/course.dart';
import '../models/teacher.dart';

class CourseListScreen extends StatefulWidget {
  const CourseListScreen({super.key});

  @override
  State<CourseListScreen> createState() => _CourseListScreenState();
}

class _CourseListScreenState extends State<CourseListScreen> {
  List<Course> _courses = [];
  List<Teacher> _teachers = [];
  final _db = DatabaseHelper.instance;

  @override
  void initState() {
    super.initState();
    _loadCourses();
    _loadTeachers();
  }

  Future<void> _loadCourses() async {
    final list = await _db.getAllCourses();
    setState(() => _courses = list);
  }

  Future<void> _loadTeachers() async {
    final list = await _db.getAllTeachers();
    setState(() => _teachers = list);
  }

  Future<void> _showCourseDialog({Course? existing}) async {
    final nameController = TextEditingController(text: existing?.name ?? '');
    final descController = TextEditingController(
      text: existing?.description ?? '',
    );
    int? selectedTeacherId = existing?.teacherId;

    final formKey = GlobalKey<FormState>();
    final result = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(
              existing == null ? 'Nouveau cours' : 'Modifier le cours',
            ),
            content: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: 'Nom'),
                    validator:
                        (v) => (v == null || v.isEmpty) ? 'Requis' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: descController,
                    decoration: const InputDecoration(labelText: 'Description'),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: selectedTeacherId,
                    decoration: const InputDecoration(labelText: 'Enseignant'),
                    items:
                        _teachers
                            .map(
                              (teacher) => DropdownMenuItem(
                                value: teacher.id,
                                child: Text(
                                  '${teacher.firstName} ${teacher.lastName}',
                                ),
                              ),
                            )
                            .toList(),
                    onChanged: (value) => selectedTeacherId = value,
                    validator: (v) => v == null ? 'Requis' : null,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Annuler'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (!(formKey.currentState?.validate() ?? false)) return;
                  final course = Course(
                    id: existing?.id,
                    name: nameController.text.trim(),
                    description: descController.text.trim(),
                    teacherId: selectedTeacherId ?? 1,
                  );
                  if (existing == null) {
                    await _db.insertCourse(course);
                  } else {
                    await _db.updateCourse(course);
                  }
                  if (mounted) Navigator.pop(context, true);
                },
                child: Text(existing == null ? 'Créer' : 'Enregistrer'),
              ),
            ],
          ),
    );
    if (result == true) {
      await _loadCourses();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Cours enregistré')));
      }
    }
  }

  Future<void> _confirmDelete(Course course) async {
    final ok = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Supprimer'),
            content: Text('Supprimer "${course.name}" ?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Annuler'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Supprimer'),
              ),
            ],
          ),
    );
    if (ok == true) {
      await _db.deleteCourse(course.id!);
      await _loadCourses();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Cours supprimé')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cours')),
      body:
          _courses.isEmpty
              ? const Center(child: Text('Aucun cours'))
              : ListView.separated(
                itemCount: _courses.length,
                separatorBuilder: (_, __) => const Divider(height: 0),
                itemBuilder: (context, i) {
                  final c = _courses[i];
                  return ListTile(
                    title: Text(c.name),
                    subtitle: Text(
                      c.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap:
                        () => Navigator.pushNamed(
                          context,
                          '/course_detail',
                          arguments: c.id,
                        ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') _showCourseDialog(existing: c);
                        if (value == 'delete') _confirmDelete(c);
                      },
                      itemBuilder:
                          (context) => const [
                            PopupMenuItem(
                              value: 'edit',
                              child: Text('Modifier'),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('Supprimer'),
                            ),
                          ],
                    ),
                  );
                },
              ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCourseDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
