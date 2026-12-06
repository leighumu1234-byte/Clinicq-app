import 'package:flutter/material.dart';
import '../routes.dart';
import '../services/db_service.dart';
import '../widgets/dashboard_card.dart';
import 'appointments_screen.dart';
import 'profile_screen.dart';
import 'waiting_queue_screen.dart';

class HomeScreen extends StatefulWidget {
const HomeScreen({super.key});

@override
State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
int _index = 0;
final _titles = ['ClinicQ', 'Waiting Queue', 'Appointments', 'Profile'];

Future<void> _open(String route) async {
await Navigator.pushNamed(context, route);
if (mounted) setState(() {});
}

Future<void> _logout() async {
await DbService.instance.logout();
if (mounted) {
Navigator.pushNamedAndRemoveUntil(context, Routes.login, (r) => false);
}
}

Widget _header(String name, bool isStaff) {
return Container(
padding: const EdgeInsets.all(12),
decoration: BoxDecoration(
color: Colors.teal.shade50,
borderRadius: BorderRadius.circular(12),
),
child: Row(
children: [
ClipRRect(
borderRadius: BorderRadius.circular(8),
child: Image.network(
'https://picsum.photos/id/237/120/120',
width: 60,
height: 60,
fit: BoxFit.cover,
errorBuilder: (_, __, ___) => const Icon(Icons.local_hospital,
size: 60, color: Colors.teal),
),
),
const SizedBox(width: 12),
Expanded(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text('Welcome, $name',
style: const TextStyle(
fontSize: 20, fontWeight: FontWeight.bold)),
if (isStaff)
const Text('Staff account',
style: TextStyle(color: Colors.teal)),
],
),
),
],
),
);
}

@override
Widget build(BuildContext context) {
final patient = DbService.instance.currentPatient;
final isStaff = patient?.role == 'staff';

final tabs = <Widget>[
Padding(
padding: const EdgeInsets.all(16),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
_header(patient?.name ?? 'Guest', isStaff),
const SizedBox(height: 16),
Expanded(
child: GridView.count(
crossAxisCount: 2,
mainAxisSpacing: 12,
crossAxisSpacing: 12,
children: [
DashboardCard(
icon: Icons.how_to_reg,
label: 'Check In',
onTap: () => _open(Routes.joinQueue)),
DashboardCard(
icon: Icons.people,
label: 'Waiting Queue',
onTap: () => setState(() => _index = 1)),
DashboardCard(
icon: Icons.event,
label: 'Book Appointment',
onTap: () => _open(Routes.book)),
if (isStaff)
DashboardCard(
icon: Icons.campaign,
label: 'Queue Control',
onTap: () => _open(Routes.queueControl)),
if (isStaff)
DashboardCard(
icon: Icons.bar_chart,
label: 'Daily Report',
onTap: () => _open(Routes.report)),
],
),
),
],
),
),
const WaitingQueueTab(),
const AppointmentsTab(),
const ProfileTab(),
];

return Scaffold(
appBar: AppBar(title: Text(_titles[_index])),
drawer: Drawer(
child: ListView(
children: [
DrawerHeader(
decoration: const BoxDecoration(color: Colors.teal),
child: Align(
alignment: Alignment.bottomLeft,
child: Text(patient?.name ?? 'ClinicQ',
style: const TextStyle(color: Colors.white, fontSize: 22)),
),
),
ListTile(
leading: const Icon(Icons.how_to_reg),
title: const Text('Check In'),
onTap: () {
Navigator.pop(context);
_open(Routes.joinQueue);
},
),
ListTile(
leading: const Icon(Icons.event),
title: const Text('Book Appointment'),
onTap: () {
Navigator.pop(context);
_open(Routes.book);
},
),
if (isStaff)
ListTile(
leading: const Icon(Icons.campaign),
title: const Text('Queue Control (Staff)'),
onTap: () {
Navigator.pop(context);
_open(Routes.queueControl);
},
),
if (isStaff)
ListTile(
leading: const Icon(Icons.bar_chart),
title: const Text('Daily Report'),
onTap: () {
Navigator.pop(context);
_open(Routes.report);
},
),
const Divider(),
ListTile(
leading: const Icon(Icons.logout),
title: const Text('Logout'),
onTap: _logout,
),
],
),
),
body: tabs[_index],
bottomNavigationBar: BottomNavigationBar(
currentIndex: _index,
type: BottomNavigationBarType.fixed,
onTap: (i) => setState(() => _index = i),
items: const [
BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Queue'),
BottomNavigationBarItem(
icon: Icon(Icons.event), label: 'Appointments'),
BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
],
),
);
}
}

