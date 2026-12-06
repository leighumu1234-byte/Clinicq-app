import 'package:flutter/material.dart';
import '../services/db_service.dart';
import '../widgets/custom_button.dart';
import '../widgets/data_loader.dart';

class BookAppointmentScreen extends StatefulWidget {
const BookAppointmentScreen({super.key});

@override
State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
final _formKey = GlobalKey<FormState>();
final _dateCtrl = TextEditingController();
int? _doctorId;
String? _time;
DateTime? _date;
bool _saving = false;

@override
void dispose() {
_dateCtrl.dispose();
super.dispose();
}

Future<void> _pickDate() async {
final d = await showDatePicker(
context: context,
initialDate: DateTime.now(),
firstDate: DateTime.now(),
lastDate: DateTime.now().add(const Duration(days: 365)),
);
if (d != null) {
_date = d;
_dateCtrl.text = '${d.day}/${d.month}/${d.year}';
}
}

Future<void> _submit() async {
if (!_formKey.currentState!.validate()) return;
setState(() => _saving = true);
try {
await DbService.instance.bookAppointment(_doctorId!, _date!, _time!);
if (!mounted) return;
ScaffoldMessenger.of(context)
.showSnackBar(const SnackBar(content: Text('Appointment booked')));
Navigator.pop(context);
} catch (e) {
if (mounted) {
ScaffoldMessenger.of(context)
.showSnackBar(SnackBar(content: Text(friendlyError(e))));
}
} finally {
if (mounted) setState(() => _saving = false);
}
}

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(title: const Text('Book Appointment')),
body: DataLoader<List<Map<String, dynamic>>>(
load: () => DbService.instance.doctors(),
builder: (context, docs, reload) => SingleChildScrollView(
padding: const EdgeInsets.all(20),
child: Form(
key: _formKey,
child: Column(
children: [
DropdownButtonFormField<int>(
value: _doctorId,
decoration: const InputDecoration(
labelText: 'Doctor',
prefixIcon: Icon(Icons.medical_services),
border: OutlineInputBorder(),
),
items: docs.map((d) {
final dept = d['departments']?['name'] ?? '';
return DropdownMenuItem<int>(
value: d['id'] as int,
child: Text('${d['name']} ($dept)'),
);
}).toList(),
onChanged: (v) => setState(() => _doctorId = v),
validator: (v) => v == null ? 'Select a doctor' : null,
),
const SizedBox(height: 16),
TextFormField(
controller: _dateCtrl,
readOnly: true,
onTap: _pickDate,
decoration: const InputDecoration(
labelText: 'Date',
prefixIcon: Icon(Icons.calendar_today),
border: OutlineInputBorder(),
),
validator: (v) =>
(v == null || v.isEmpty) ? 'Select a date' : null,
),
const SizedBox(height: 16),
DropdownButtonFormField<String>(
value: _time,
decoration: const InputDecoration(
labelText: 'Time',
prefixIcon: Icon(Icons.access_time),
border: OutlineInputBorder(),
),
items: const [
'09:00 AM',
'10:00 AM',
'11:00 AM',
'02:00 PM',
'03:00 PM'
].map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
onChanged: (v) => setState(() => _time = v),
validator: (v) => v == null ? 'Select a time' : null,
),
const SizedBox(height: 24),
_saving
? const CircularProgressIndicator()
: CustomButton(
label: 'Book Appointment',
icon: Icons.event_available,
onPressed: _submit),
],
),
),
),
),
);
}
}

