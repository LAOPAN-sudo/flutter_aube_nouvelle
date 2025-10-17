import 'package:flutter/material.dart';
import '../db/database_helper.dart';
import '../models/course.dart';
import '../models/schedule.dart';

class CourseDetailScreen extends StatefulWidget {
	const CourseDetailScreen({super.key});

	@override
	State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen> {
    Course? _course;
    List<Schedule> _schedules = [];

	@override
	void didChangeDependencies() {
		super.didChangeDependencies();
		final id = ModalRoute.of(context)!.settings.arguments as int?;
		if (id != null) _loadCourse(id);
	}

    Future<void> _loadCourse(int id) async {
        final db = DatabaseHelper.instance;
        final c = await db.getCourseById(id);
        final sc = await db.getSchedulesForCourse(id);
        setState(() { _course = c; _schedules = sc; });
    }

    Future<void> _showScheduleDialog({Schedule? existing}) async {
        if(_course == null) return;
        final dateController = TextEditingController(text: existing?.date ?? '');
        final startController = TextEditingController(text: existing?.startTime ?? '');
        final endController = TextEditingController(text: existing?.endTime ?? '');
        final roomController = TextEditingController(text: existing?.room ?? '');
        final formKey = GlobalKey<FormState>();
        DateTime? selectedDate;
        final result = await showDialog<bool>(
            context: context,
            builder: (context)=> AlertDialog(
                title: Text(existing==null? 'Ajouter créneau' : 'Modifier créneau'),
                content: Form(
                    key: formKey,
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                        TextFormField(
                            controller: dateController,
                            decoration: const InputDecoration(labelText: 'Date', suffixIcon: Icon(Icons.calendar_today)),
                            readOnly: true,
                            onTap: () async {
                                final date = await showDatePicker(
                                    context: context,
                                    initialDate: selectedDate ?? DateTime.now(),
                                    firstDate: DateTime.now().subtract(const Duration(days: 365)),
                                    lastDate: DateTime.now().add(const Duration(days: 365)),
                                );
                                if (date != null) {
                                    selectedDate = date;
                                    dateController.text = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
                                }
                            },
                            validator: (v)=> (v==null||v.isEmpty)?'Requis':null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(controller: startController, decoration: const InputDecoration(labelText: 'Début (HH:MM)')),
                        const SizedBox(height: 12),
                        TextFormField(controller: endController, decoration: const InputDecoration(labelText: 'Fin (HH:MM)')),
                        const SizedBox(height: 12),
                        TextFormField(controller: roomController, decoration: const InputDecoration(labelText: 'Salle')),
                    ]),
                ),
                actions: [
                    TextButton(onPressed: ()=> Navigator.pop(context, false), child: const Text('Annuler')),
                    ElevatedButton(onPressed: () async {
                        if(!(formKey.currentState?.validate() ?? false)) return;
                        final s = Schedule(
                            id: existing?.id,
                            courseId: _course!.id!,
                            date: dateController.text.trim(),
                            startTime: startController.text.trim(),
                            endTime: endController.text.trim(),
                            room: roomController.text.trim(),
                        );
                        final db = DatabaseHelper.instance;
                        if(existing == null) {
                            await db.insertSchedule(s);
                        } else {
                            await db.updateSchedule(s);
                        }
                        if(mounted) Navigator.pop(context, true);
                    }, child: Text(existing==null? 'Ajouter' : 'Enregistrer')),
                ],
            ),
        );
        if(result == true) {
            await _loadCourse(_course!.id!);
            if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Créneau enregistré')));
        }
    }

    Future<void> _confirmDeleteSchedule(Schedule s) async {
        final ok = await showDialog<bool>(context: context, builder: (context)=> AlertDialog(title: const Text('Supprimer'), content: Text('Supprimer le créneau du ${s.date} ?'), actions: [TextButton(onPressed: ()=>Navigator.pop(context,false), child: const Text('Annuler')), ElevatedButton(onPressed: ()=>Navigator.pop(context,true), child: const Text('Supprimer'))]));
        if(ok == true){
            final db = DatabaseHelper.instance;
            await db.deleteSchedule(s.id!);
            await _loadCourse(_course!.id!);
            if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Créneau supprimé')));
        }
    }

	@override
	Widget build(BuildContext context) {
        return Scaffold(
            appBar: AppBar(title: const Text('Détails du cours')),
            body: _course == null
                    ? const Center(child: CircularProgressIndicator())
                    : Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(_course!.name, style: Theme.of(context).textTheme.headlineSmall),
                                const SizedBox(height: 8),
                                Text(_course!.description),
                                const SizedBox(height: 16),
                                Text('Professeur ID: ${_course!.teacherId}'),
                                const SizedBox(height: 24),
                                Text('Créneaux', style: Theme.of(context).textTheme.titleMedium),
                                const SizedBox(height: 8),
                                Expanded(
                                    child: _schedules.isEmpty
                                        ? const Center(child: Text('Aucun créneau'))
                                        : ListView.separated(
                                            itemCount: _schedules.length,
                                            separatorBuilder: (_, __)=> const Divider(height: 0),
                                            itemBuilder: (context, i){
                                                final s = _schedules[i];
                                                return ListTile(
                                                    title: Text('${s.date}  ${s.startTime}-${s.endTime}'),
                                                    subtitle: Text('Salle: ${s.room}'),
                                                    trailing: PopupMenuButton<String>(
                                                        onSelected: (v){ if(v=='edit') _showScheduleDialog(existing: s); if(v=='delete') _confirmDeleteSchedule(s); },
                                                        itemBuilder: (context)=> const [
                                                            PopupMenuItem(value: 'edit', child: Text('Modifier')),
                                                            PopupMenuItem(value: 'delete', child: Text('Supprimer')),
                                                        ],
                                                    ),
                                                );
                                            },
                                        ),
                                ),
                            ]),
                        ),
            floatingActionButton: _course==null? null : FloatingActionButton(onPressed: ()=> _showScheduleDialog(), child: const Icon(Icons.add)),
        );
	}
}
