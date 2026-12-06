import 'package:flutter/material.dart';
import '../services/db_service.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/data_loader.dart';

class CheckInScreen extends StatefulWidget {
const CheckInScreen({super.key});

@override
State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
final _formKey = GlobalKey<FormState>();
final _reasonCtrl = TextEditingController();
int? _departmentId;
bool _saving = false;

@override
void dispose() {
_reasonCtrl.dispose();
super.dispose();
}

Future<void> _submit() async {
if (!_formKey.currentState!.validate()) return;
setState(() => _saving = true);
try {
await DbService.instance.checkIn(_departmentId!, _reasonCtrl.text.trim());
if (!mounted) return;
ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
content: Text('Checked in. Open the Queue tab to see your place.')));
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
appBar: AppBar(title: const Text('Check In')),
body: DataLoader<List<Map<String, dynamic>>>(
load: () => DbService.instance.departments(),
builder: (context, depts, reload) => SingleChildScrollView(
padding: const EdgeInsets.all(20),
child: Form(
key: _formKey,
child: Column(
children: [
DropdownButtonFormField<int>(
value: _departmentId,
decoration: const InputDecoration(
labelText: 'Department',
prefixIcon: Icon(Icons.local_hospital),
border: OutlineInputBorder(),
),
items: depts
.map((d) => DropdownMenuItem<int>(
value: d['id'] as int, child: Text(d['name'] as String)))
.toList(),
onChanged: (v) => setState(() => _departmentId = v),
validator: (v) => v == null ? 'Select a department' : null,
),
const SizedBox(height: 16),
CustomTextField(
label: 'Reason for visit',
icon: Icons.edit_note,
controller: _reasonCtrl,
validator: (v) =>
(v == null || v.trim().length < 3) ? 'Enter a reason' : null,
),
_saving
? const CircularProgressIndicator()
: CustomButton(
label: 'Join Queue',
icon: Icons.how_to_reg,
onPressed: _submit),
],
),
),
),
),
);
}
}

