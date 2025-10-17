import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/schedule.dart';
import '../models/course.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  List<Schedule> _schedules = [];
  final _db = DatabaseHelper.instance;

  @override
  void initState() {
    super.initState();
    _loadSchedules();
  }

  Future<void> _loadSchedules() async {
    final list = await _db.getAllSchedules();
    setState(() => _schedules = list);
  }

  Future<void> _showDialogSchedule({Schedule? existing}) async {
    final dateController = TextEditingController(text: existing?.date ?? '');
    final startController = TextEditingController(
      text: existing?.startTime ?? '',
    );
    final endController = TextEditingController(text: existing?.endTime ?? '');
    final roomController = TextEditingController(text: existing?.room ?? '');
    final formKey = GlobalKey<FormState>();
    DateTime? selectedDate;

    // Récupérer la liste des cours
    final courses = await _db.getAllCourses();
    Course? selectedCourse;

    // Si on est en mode édition, trouver le cours correspondant
    if (existing != null) {
      selectedCourse = await _db.getCourseById(existing.courseId);
    } else if (courses.isNotEmpty) {
      selectedCourse = courses.first;
    }
    final result = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(
              existing == null ? 'Ajouter un créneau' : 'Modifier le créneau',
            ),
            content: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<Course>(
                      initialValue: selectedCourse,
                      decoration: const InputDecoration(
                        labelText: 'Cours',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 0,
                        ),
                      ),
                      items:
                          courses.map((Course course) {
                            return DropdownMenuItem<Course>(
                              value: course,
                              child: Text(
                                course.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                      onChanged: (Course? newValue) {
                        if (newValue != null) {
                          selectedCourse = newValue;
                        }
                      },
                      validator:
                          (value) =>
                              value == null
                                  ? 'Veuillez sélectionner un cours'
                                  : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: dateController,
                      decoration: const InputDecoration(
                        labelText: 'Date',
                        suffixIcon: Icon(Icons.calendar_today),
                      ),
                      readOnly: true,
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: selectedDate ?? DateTime.now(),
                          firstDate: DateTime.now().subtract(
                            const Duration(days: 365),
                          ),
                          lastDate: DateTime.now().add(
                            const Duration(days: 365),
                          ),
                        );
                        if (date != null) {
                          selectedDate = date;
                          dateController.text =
                              '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
                        }
                      },
                      validator:
                          (v) => (v == null || v.isEmpty) ? 'Requis' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: startController,
                      decoration: const InputDecoration(
                        labelText: 'Début (HH:MM)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: endController,
                      decoration: const InputDecoration(
                        labelText: 'Fin (HH:MM)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: roomController,
                      decoration: const InputDecoration(labelText: 'Salle'),
                    ),
                  ],
                ),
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
                  final s = Schedule(
                    id: existing?.id,
                    courseId: selectedCourse?.id ?? 1,
                    date: dateController.text.trim(),
                    startTime: startController.text.trim(),
                    endTime: endController.text.trim(),
                    room: roomController.text.trim(),
                  );
                  if (existing == null) {
                    await _db.insertSchedule(s);
                  } else {
                    await _db.updateSchedule(s);
                  }
                  if (mounted) Navigator.pop(context, true);
                },
                child: Text(existing == null ? 'Ajouter' : 'Enregistrer'),
              ),
            ],
          ),
    );
    if (result == true) {
      await _loadSchedules();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Créneau enregistré')));
      }
    }
  }

  Future<void> _confirmDelete(Schedule s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Supprimer'),
            content: Text('Supprimer le créneau du ${s.date} ?'),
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
      await _db.deleteSchedule(s.id!);
      await _loadSchedules();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Créneau supprimé')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Emploi du temps')),
      body:
          _schedules.isEmpty
              ? const Center(child: Text('Aucun créneau disponible'))
              : ListView.separated(
                itemCount: _schedules.length,
                separatorBuilder: (_, __) => const Divider(height: 0),
                itemBuilder: (context, i) {
                  final s = _schedules[i];
                  return ListTile(
                    title: Text('${s.date}  ${s.startTime}-${s.endTime}'),
                    subtitle: Text('Cours: ${s.courseId}  •  Salle: ${s.room}'),
                    trailing: PopupMenuButton<String>(
                      onSelected: (v) {
                        if (v == 'edit') _showDialogSchedule(existing: s);
                        if (v == 'delete') _confirmDelete(s);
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
        onPressed: () => _showDialogSchedule(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
