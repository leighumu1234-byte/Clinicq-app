import 'package:flutter/material.dart';
import '../models/queue_ticket.dart';
import '../services/db_service.dart';
import '../widgets/data_loader.dart';

class WaitingQueueTab extends StatefulWidget {
const WaitingQueueTab({super.key});

@override
State<WaitingQueueTab> createState() => _WaitingQueueTabState();
}

class _WaitingQueueTabState extends State<WaitingQueueTab> {
String _search = '';
String _filter = 'All';

@override
Widget build(BuildContext context) {
final me = DbService.instance.currentPatient;
final isRec = me?.role == 'receptionist';
return DataLoader<List<QueueTicket>>(
load: () => DbService.instance.tickets(),
builder: (context, all, reload) {
final called = all
.where((t) => t.patientId == me?.id && t.status == 'In Consultation')
.toList();
final q = _search.toLowerCase();
final list = all.where((t) {
final okFilter = _filter == 'All' || t.status == _filter;
final okSearch = q.isEmpty ||
t.patientName.toLowerCase().contains(q) ||
t.department.toLowerCase().contains(q) ||
t.reason.toLowerCase().contains(q);
return okFilter && okSearch;
}).toList();

return Column(
children: [
Padding(
padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
child: TextField(
onChanged: (v) => setState(() => _search = v),
decoration: const InputDecoration(
hintText: 'Search department or reason',
prefixIcon: Icon(Icons.search),
border: OutlineInputBorder(),
),
),
),
SizedBox(
height: 48,
child: ListView(
scrollDirection: Axis.horizontal,
padding: const EdgeInsets.symmetric(horizontal: 8),
children: ['All', 'Waiting', 'In Consultation', 'Completed']
.map((f) => Padding(
padding: const EdgeInsets.symmetric(horizontal: 4),
child: ChoiceChip(
label: Text(f),
selected: _filter == f,
onSelected: (_) => setState(() => _filter = f),
),
))
.toList(),
),
),
if (called.isNotEmpty)
Card(
color: Colors.green,
child: ListTile(
leading: const Icon(Icons.notifications_active,
color: Colors.white),
title: const Text("It's your turn!",
style: TextStyle(
color: Colors.white, fontWeight: FontWeight.bold)),
subtitle: Text(
'Please go to ${called.first.doctorName ?? 'the consultation room'}',
style: const TextStyle(color: Colors.white70)),
),
),
Expanded(
child: RefreshIndicator(
onRefresh: reload,
child: list.isEmpty
? ListView(
physics: const AlwaysScrollableScrollPhysics(),
children: [
const SizedBox(height: 100),
Center(
child: Text(isRec
? 'No matching records'
: 'You are not in the queue')),
],
)
: ListView.builder(
physics: const AlwaysScrollableScrollPhysics(),
padding: const EdgeInsets.all(12),
itemCount: list.length,
itemBuilder: (context, i) {
final t = list[i];
final mine = t.patientId == me?.id;
return Card(
child: ListTile(
leading: CircleAvatar(child: Text('${t.id}')),
title: Text(t.patientName),
subtitle: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text('${t.department} - ${t.reason}'),
Text(t.status),
if (t.doctorName != null)
Text('Doctor: ${t.doctorName}'),
if (mine && t.status == 'Waiting')
_AheadText(t.id),
],
),
trailing: (mine && t.status == 'Waiting')
? IconButton(
icon: const Icon(Icons.exit_to_app,
color: Colors.red),
tooltip: 'Leave queue',
onPressed: () async {
try {
await DbService.instance
.deleteTicket(t.id);
await reload();
} catch (e) {
if (context.mounted) {
ScaffoldMessenger.of(context)
.showSnackBar(SnackBar(
content: Text(
friendlyError(e))));
}
}
},
)
: null,
),
);
},
),
),
),
],
);
},
);
}
}

class _AheadText extends StatefulWidget {
final int ticketId;
const _AheadText(this.ticketId);

@override
State<_AheadText> createState() => _AheadTextState();
}

class _AheadTextState extends State<_AheadText> {
String _text = '';

@override
void initState() {
super.initState();
_load();
}

Future<void> _load() async {
try {
final n = await DbService.instance.ahead(widget.ticketId);
if (mounted) {
setState(() => _text = n == 0 ? 'You are next' : 'Patients ahead of you: $n');
}
} catch (_) {}
}

@override
Widget build(BuildContext context) => _text.isEmpty
? const SizedBox.shrink()
: Text(_text, style: const TextStyle(fontWeight: FontWeight.bold));
}

