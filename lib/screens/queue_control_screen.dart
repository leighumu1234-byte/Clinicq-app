import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/queue_ticket.dart';
import '../services/db_service.dart';
import '../widgets/data_loader.dart';

class QueueControlScreen extends StatelessWidget {
const QueueControlScreen({super.key});

void _snack(BuildContext context, String msg) {
ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
}

Future<void> _assign(BuildContext context, QueueTicket t,
Future<void> Function() reload) async {
try {
final docs = await DbService.instance.doctorsForDepartment(t.departmentId);
if (!context.mounted) return;
if (docs.isEmpty) {
_snack(context, 'No doctor in ${t.department}');
return;
}
int? chosen = docs.first['id'] as int;
final ok = await showDialog<bool>(
context: context,
builder: (ctx) => StatefulBuilder(
builder: (ctx, setS) => AlertDialog(
title: Text('Assign ${t.patientName}'),
content: DropdownButtonFormField<int>(
value: chosen,
decoration: const InputDecoration(
labelText: 'Doctor', border: OutlineInputBorder()),
items: docs
.map((d) => DropdownMenuItem<int>(
value: d['id'] as int, child: Text(d['name'] as String)))
.toList(),
onChanged: (v) => setS(() => chosen = v),
),
actions: [
TextButton(
onPressed: () => Navigator.pop(ctx, false),
child: const Text('Cancel')),
ElevatedButton(
onPressed: () => Navigator.pop(ctx, true),
child: const Text('Assign')),
],
),
),
);
if (ok != true || chosen == null) return;
await DbService.instance.assignDoctor(t.id, chosen!);
if (context.mounted) _snack(context, 'Patient assigned to a doctor');
await reload();
} catch (e) {
if (context.mounted) _snack(context, friendlyError(e));
}
}

Future<void> _complete(BuildContext context, QueueTicket t,
Future<void> Function() reload) async {
final ctrl = TextEditingController();
final notes = await showDialog<String>(
context: context,
builder: (ctx) => AlertDialog(
title: const Text('Complete consultation'),
content: TextField(
controller: ctrl,
maxLines: 3,
decoration: const InputDecoration(
labelText: 'Consultation notes', border: OutlineInputBorder()),
),
actions: [
TextButton(
onPressed: () => Navigator.pop(ctx),
child: const Text('Cancel')),
ElevatedButton(
onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
child: const Text('Complete')),
],
),
);
if (notes == null) return;
try {
await DbService.instance.completeTicket(t.id, notes);
if (context.mounted) _snack(context, 'Consultation completed');
await reload();
} catch (e) {
if (context.mounted) _snack(context, friendlyError(e));
}
}

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(title: const Text('Reception')),
body: DataLoader<List<QueueTicket>>(
load: () => DbService.instance.tickets(),
builder: (context, all, reload) {
final waiting = all.where((t) => t.status == 'Waiting').toList();
final serving =
all.where((t) => t.status == 'In Consultation').toList();
return RefreshIndicator(
onRefresh: reload,
child: ListView(
physics: const AlwaysScrollableScrollPhysics(),
padding: const EdgeInsets.all(16),
children: [
Text('Waiting for a doctor (${waiting.length})',
style: const TextStyle(
fontSize: 16, fontWeight: FontWeight.bold)),
const SizedBox(height: 8),
if (waiting.isEmpty)
const Padding(
padding: EdgeInsets.all(12),
child: Text('No patients waiting'),
),
...waiting.map((t) => Card(
child: ListTile(
leading: CircleAvatar(child: Text('${t.id}')),
title: Text(t.patientName),
subtitle: Text('${t.department} - ${t.reason}'),
trailing: ElevatedButton(
onPressed: () => _assign(context, t, reload),
child: const Text('Assign'),
),
),
)),
const SizedBox(height: 16),
Text('With a doctor (${serving.length})',
style: const TextStyle(
fontSize: 16, fontWeight: FontWeight.bold)),
const SizedBox(height: 8),
if (serving.isEmpty)
const Padding(
padding: EdgeInsets.all(12),
child: Text('No patient with a doctor'),
),
...serving.map((t) => Card(
child: ListTile(
leading: CircleAvatar(child: Text('${t.id}')),
title: Text(t.patientName),
subtitle: Text(
'${t.doctorName ?? 'Doctor not set'}\n${t.patientPhone}'),
isThreeLine: true,
trailing: Row(
mainAxisSize: MainAxisSize.min,
children: [
IconButton(
icon: const Icon(Icons.phone, color: Colors.green),
onPressed: () => launchUrl(
Uri(scheme: 'tel', path: t.patientPhone)),
),
IconButton(
icon: const Icon(Icons.check_circle,
color: Colors.amber),
onPressed: () => _complete(context, t, reload),
),
],
),
),
)),
],
),
);
},
),
);
}
}

