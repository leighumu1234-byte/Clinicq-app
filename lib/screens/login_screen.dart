import 'package:flutter/material.dart';
import '../routes.dart';
import '../services/db_service.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

class LoginScreen extends StatefulWidget {
const LoginScreen({super.key});

@override
State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
final _formKey = GlobalKey<FormState>();
final _emailCtrl = TextEditingController();
final _passCtrl = TextEditingController();
bool _loading = false;

@override
void dispose() {
_emailCtrl.dispose();
_passCtrl.dispose();
super.dispose();
}

Future<void> _login() async {
if (!_formKey.currentState!.validate()) return;
setState(() => _loading = true);
try {
await DbService.instance.login(_emailCtrl.text.trim(), _passCtrl.text);
if (mounted) Navigator.pushReplacementNamed(context, Routes.home);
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
appBar: AppBar(title: const Text('Login')),
body: SingleChildScrollView(
padding: const EdgeInsets.all(20),
child: Form(
key: _formKey,
child: Column(
children: [
const SizedBox(height: 20),
const Icon(Icons.local_hospital, size: 72, color: Colors.teal),
const SizedBox(height: 24),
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
label: 'Password',
icon: Icons.lock,
controller: _passCtrl,
obscure: true,
validator: (v) => (v == null || v.length < 6)
? 'Password must be at least 6 characters'
: null,
),
_loading
? const CircularProgressIndicator()
: CustomButton(
label: 'Login', icon: Icons.login, onPressed: _login),
TextButton(
onPressed: () => Navigator.pushNamed(context, Routes.register),
child: const Text('New patient? Register here'),
),
],
),
),
),
);
}
}

