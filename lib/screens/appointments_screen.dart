import 'package:flutter/material.dart';
import '../models/appointment.dart';
import '../services/db_service.dart';
import '../widgets/data_loader.dart';

class AppointmentsTab extends StatefulWidget {
const AppointmentsTab({super.key});

@override
State<AppointmentsTab> createState() => _AppointmentsTabState();
}

class _AppointmentsTabState extends State<AppointmentsTab> {
String _search = '';
String _filter = 'All';

@override
Widget build(BuildContext context) {
final me = DbService.instance.currentPatient;
return DataLoader<List<Appointment>>(
load: () => DbService.instance.appointments(),
builder: (context, all, reload) {
final mine = me?.role == 'receptionist'

? all
: all.where((a) => a.patientId == me?.id).toList();
final q = _search.toLowerCase();
final list = mine.where((a) {
final okFilter = _filter == 'All' || a.status == _filter;
final okSearch = q.isEmpty ||
a.doctor.toLowerCase().contains(q) ||
a.department.toLowerCase().contains(q) ||
a.patientName.toLowerCase().contains(q) ||
a.date.contains(q);
return okFilter && okSearch;
}).toList();

return Column(
children: [
Padding(
padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
child: TextField(
onChanged: (v) => setState(() => _search = v),
decoration: const InputDecoration(
hintText: 'Search doctor, department or date',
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
children: ['All', 'Booked', 'Cancelled', 'Completed']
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
Expanded(
child: RefreshIndicator(
onRefresh: reload,
child: list.isEmpty
? ListView(
physics: const AlwaysScrollableScrollPhysics(),
children: const [
SizedBox(height: 100),
Center(child: Text('No appointments found')),
],
)
: ListView.builder(
physics: const AlwaysScrollableScrollPhysics(),
padding: const EdgeInsets.all(12),
itemCount: list.length,
itemBuilder: (context, i) {
final a = list[i];
return Card(
child: ListTile(
leading:
const Icon(Icons.event, color: Colors.teal),
title: Text('${a.doctor} - ${a.department}'),
subtitle: Text(
'${a.patientName}\n${a.date} at ${a.time}\n${a.status}'),
isThreeLine: true,
trailing: PopupMenuButton<String>(
onSelected: (v) async {
try {
if (v == 'delete') {
await DbService.instance
.deleteAppointment(a.id);
} else {
await DbService.instance
.setAppointmentStatus(a.id, v);
}
await reload();
} catch (e) {
if (context.mounted) {
ScaffoldMessenger.of(context)
.showSnackBar(SnackBar(
content: Text(friendlyError(e))));
}
}
},
itemBuilder: (_) => const [
PopupMenuItem(
value: 'Cancelled',
child: Text('Cancel appointment')),
PopupMenuItem(
value: 'Completed',
child: Text('Mark completed')),
PopupMenuItem(
value: 'delete', child: Text('Delete')),
],
),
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

