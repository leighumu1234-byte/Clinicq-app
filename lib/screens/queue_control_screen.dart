import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/queue_ticket.dart';
import '../services/db_service.dart';
import '../widgets/custom_button.dart';
import '../widgets/data_loader.dart';

class QueueControlScreen extends StatelessWidget {
const QueueControlScreen({super.key});

void _snack(BuildContext context, String msg) {
ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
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
appBar: AppBar(title: const Text('Queue Control')),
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
CustomButton(
label: 'Call Next Patient',
icon: Icons.campaign,
onPressed: () async {
try {
final t = await DbService.instance.callNext();
if (context.mounted) {
_snack(
context,
t == null
? 'No patients waiting'
: 'Calling #${t.id} ${t.patientName}');
}
await reload();
} catch (e) {
if (context.mounted) _snack(context, friendlyError(e));
}
},
),
const SizedBox(height: 12),
Text('Patients waiting: ${waiting.length}'),
const SizedBox(height: 12),
if (serving.isEmpty)
const Padding(
padding: EdgeInsets.only(top: 40),
child: Center(child: Text('No patient in consultation')),
),
...serving.map((t) => Card(
child: ListTile(
leading: CircleAvatar(child: Text('${t.id}')),
title: Text(t.patientName),
subtitle: Text('${t.department}\n${t.patientPhone}'),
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
color: Colors.teal),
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

