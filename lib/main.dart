import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config.dart';
import 'routes.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/check_in_screen.dart';
import 'screens/book_appointment_screen.dart';
import 'screens/queue_control_screen.dart';
import 'screens/report_screen.dart';

Future<void> main() async {
WidgetsFlutterBinding.ensureInitialized();
await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
runApp(const ClinicQApp());
}

class ClinicQApp extends StatelessWidget {
const ClinicQApp({super.key});

@override
Widget build(BuildContext context) {
return MaterialApp(
title: 'ClinicQ',
debugShowCheckedModeBanner: false,
theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
initialRoute: Routes.splash,
routes: {
Routes.splash: (_) => const SplashScreen(),
Routes.login: (_) => const LoginScreen(),
Routes.register: (_) => const RegisterScreen(),
Routes.home: (_) => const HomeScreen(),
Routes.joinQueue: (_) => const CheckInScreen(),
Routes.book: (_) => const BookAppointmentScreen(),
Routes.queueControl: (_) => const QueueControlScreen(),
Routes.report: (_) => const ReportScreen(),
},
);
}
}
