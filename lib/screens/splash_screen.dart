import 'package:flutter/material.dart';
import '../routes.dart';
import '../services/db_service.dart';

class SplashScreen extends StatefulWidget {
const SplashScreen({super.key});

@override
State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
@override
void initState() {
super.initState();
_start();
}

Future<void> _start() async {
await Future.delayed(const Duration(seconds: 2));
String route = Routes.login;
try {
if (supabase.auth.currentSession != null) {
await DbService.instance.loadProfile();
route = Routes.home;
}
} catch (_) {}
if (mounted) Navigator.pushReplacementNamed(context, route);
}

@override
Widget build(BuildContext context) {
return const Scaffold(
backgroundColor: Colors.teal,
body: Center(
child: Column(
mainAxisSize: MainAxisSize.min,
children: [
Icon(Icons.local_hospital, size: 90, color: Colors.white),
SizedBox(height: 16),
Text('ClinicQ',
style: TextStyle(
fontSize: 32,
color: Colors.white,
fontWeight: FontWeight.bold)),
Text('Clinic Queue Management',
style: TextStyle(color: Colors.white70)),
SizedBox(height: 24),
CircularProgressIndicator(color: Colors.white),
],
),
),
);
}
}

