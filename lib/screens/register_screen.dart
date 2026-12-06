import 'package:flutter/material.dart';
import '../routes.dart';
import '../services/db_service.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

class RegisterScreen extends StatefulWidget {
const RegisterScreen({super.key});

@override
State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
final _formKey = GlobalKey<FormState>();
final _nameCtrl = TextEditingController();
final _emailCtrl = TextEditingController();
final _passCtrl = TextEditingController();
final _ageCtrl = TextEditingController();
final _phoneCtrl = TextEditingController();
String? _gender;
bool _loading = false;

@override
void dispose() {
_nameCtrl.dispose();
_emailCtrl.dispose();
_passCtrl.dispose();
_ageCtrl.dispose();
_phoneCtrl.dispose();
super.dispose();
}

Future<void> _submit() async {
if (!_formKey.currentState!.validate()) return;
setState(() => _loading = true);
try {
await DbService.instance.register(
email: _emailCtrl.text.trim(),
password: _passCtrl.text,
name: _nameCtrl.text.trim(),
age: int.parse(_ageCtrl.text),
phone: _phoneCtrl.text.trim(),
gender: _gender!,
);
if (!mounted) return;
if (supabase.auth.currentSession == null) {
ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
content: Text('Account created. Please confirm your email, then login.')));
Navigator.pushReplacementNamed(context, Routes.login);
} else {
Navigator.pushNamedAndRemoveUntil(context, Routes.home, (r) => false);
}
} catch (e) {
if (mounted) {
ScaffoldMessenger.of(context)
.showSnackBar(SnackBar(content: Text(friendlyError(e))));
}
} finally {
if (mounted) setState(() => _loading = false);
}
}

@override
Widget build(BuildContext context) {
return Scaffold(
appBar: AppBar(title: const Text('Register Patient')),
body: SingleChildScrollView(
padding: const EdgeInsets.all(20),
child: Form(
key: _formKey,
child: Column(
children: [
CustomTextField(
label: 'Full name',
icon: Icons.person,
controller: _nameCtrl,
validator: (v) =>
(v == null || v.trim().length < 3) ? 'Enter a valid name' : null,
),
CustomTextField(
label: 'Email',
icon: Icons.email,
controller: _emailCtrl,
keyboardType: TextInputType.emailAddress,
validator: (v) => (v == null || !v.contains('@'))
? 'Enter a valid email'
: null,
),
CustomTextField(
label: 'Password (min 6 characters)',
icon: Icons.lock,
controller: _passCtrl,
obscure: true,
validator: (v) => (v == null || v.length < 6)
? 'Password must be at least 6 characters'
: null,
),
CustomTextField(
label: 'Age',
icon: Icons.cake,
controller: _ageCtrl,
keyboardType: TextInputType.number,
validator: (v) {
final a = int.tryParse(v ?? '');
return (a == null || a < 0 || a > 120) ? 'Enter a valid age' : null;
},
),
CustomTextField(
label: 'Phone number',
icon: Icons.phone,
controller: _phoneCtrl,
keyboardType: TextInputType.phone,
validator: (v) =>
(v == null || v.trim().length < 8) ? 'Enter a valid phone' : null,
),
DropdownButtonFormField<String>(
value: _gender,
decoration: const InputDecoration(
labelText: 'Gender',
prefixIcon: Icon(Icons.wc),
border: OutlineInputBorder(),
),
items: const ['Male', 'Female']
.map((g) => DropdownMenuItem(value: g, child: Text(g)))
.toList(),
onChanged: (v) => setState(() => _gender = v),
validator: (v) => v == null ? 'Select gender' : null,
),
const SizedBox(height: 24),
_loading
? const CircularProgressIndicator()
: CustomButton(
label: 'Register', icon: Icons.check, onPressed: _submit),
],
),
),
),
);
}
}

