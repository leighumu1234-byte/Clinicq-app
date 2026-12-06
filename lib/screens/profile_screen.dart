import 'package:flutter/material.dart';
import '../routes.dart';
import '../services/db_service.dart';
import '../widgets/custom_button.dart';

class ProfileTab extends StatefulWidget {
const ProfileTab({super.key});

@override
State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
Widget _info(IconData icon, String value, String label) {
return Card(
child: ListTile(
leading: Icon(icon, color: Colors.teal),
title: Text(value),
subtitle: Text(label),
),
);
}

Future<void> _edit() async {
final p = DbService.instance.currentPatient!;
final name = TextEditingController(text: p.name);
final age = TextEditingController(text: '${p.age}');
final phone = TextEditingController(text: p.phone);
final key = GlobalKey<FormState>();

final ok = await showDialog<bool>(
context: context,
builder: (ctx) => AlertDialog(
title: const Text('Edit profile'),
content: SingleChildScrollView(
child: Form(
key: key,
child: Column(
mainAxisSize: MainAxisSize.min,
children: [
TextFormField(
controller: name,
decoration: const InputDecoration(labelText: 'Full name'),
validator: (v) => (v == null || v.trim().length < 3)
? 'Enter a valid name'
: null,
),
TextFormField(
controller: age,
keyboardType: TextInputType.number,
decoration: const InputDecoration(labelText: 'Age'),
validator: (v) {
final a = int.tryParse(v ?? '');
return (a == null || a < 0 || a > 120)
? 'Enter a valid age'
: null;
},
),
TextFormField(
controller: phone,
keyboardType: TextInputType.phone,
decoration: const InputDecoration(labelText: 'Phone'),
validator: (v) => (v == null || v.trim().length < 8)
? 'Enter a valid phone'
: null,
),
],
),
),
),
actions: [
TextButton(
onPressed: () => Navigator.pop(ctx, false),
child: const Text('Cancel')),
ElevatedButton(
onPressed: () {
if (key.currentState!.validate()) Navigator.pop(ctx, true);
},
child: const Text('Save')),
],
),
);

if (ok != true) return;
try {
await DbService.instance.updateProfile(
name.text.trim(), int.parse(age.text), phone.text.trim());
if (!mounted) return;
setState(() {});
ScaffoldMessenger.of(context)
.showSnackBar(const SnackBar(content: Text('Profile updated')));
} catch (e) {
if (mounted) {
ScaffoldMessenger.of(context)
.showSnackBar(SnackBar(content: Text(friendlyError(e))));
}
}
}

Future<void> _logout() async {
await DbService.instance.logout();
if (mounted) {
Navigator.pushNamedAndRemoveUntil(context, Routes.login, (r) => false);
}
}

@override
Widget build(BuildContext context) {
final p = DbService.instance.currentPatient;
if (p == null) return const Center(child: Text('No profile loaded'));
return ListView(
padding: const EdgeInsets.all(16),
children: [
const Center(
child: CircleAvatar(radius: 40, child: Icon(Icons.person, size: 40)),
),
const SizedBox(height: 16),
_info(Icons.badge, p.name, 'Name'),
_info(Icons.email, supabase.auth.currentUser?.email ?? '', 'Email'),
_info(Icons.cake, '${p.age}', 'Age'),
_info(Icons.phone, p.phone, 'Phone'),
_info(Icons.wc, p.gender, 'Gender'),
const SizedBox(height: 16),
CustomButton(label: 'Edit Profile', icon: Icons.edit, onPressed: _edit),
const SizedBox(height: 12),
CustomButton(label: 'Logout', icon: Icons.logout, onPressed: _logout),
],
);
}
}

