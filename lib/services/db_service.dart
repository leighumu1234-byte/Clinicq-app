import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/appointment.dart';
import '../models/patient.dart';
import '../models/queue_ticket.dart';

final supabase = Supabase.instance.client;

String friendlyError(Object e) {
if (e is AuthException) {
if (e.message.contains('Database error saving new user')) {
return 'That phone number or email is already registered.';
}
return e.message;
}
if (e is PostgrestException) return 'Database error: ${e.message}';
final s = e.toString().toLowerCase();
if (s.contains('socket') ||
s.contains('host lookup') ||
s.contains('clientexception') ||
s.contains('network')) {
return 'Network error. Please check your internet connection.';
}
return 'Something went wrong. Please try again.';
}

class DbService {
DbService._();
static final DbService instance = DbService._();

Patient? currentPatient;

// ---------- AUTH ----------
Future<void> register({
required String email,
required String password,
required String name,
required int age,
required String phone,
required String gender,
}) async {
await supabase.auth.signUp(
email: email,
password: password,
data: {'full_name': name, 'age': age, 'phone': phone, 'gender': gender},
);
if (supabase.auth.currentSession != null) await loadProfile();
}

Future<void> login(String email, String password) async {
await supabase.auth.signInWithPassword(email: email, password: password);
await loadProfile();
}

Future<void> logout() async {
await supabase.auth.signOut();
currentPatient = null;
}

Future<Patient?> loadProfile() async {
final u = supabase.auth.currentUser;
if (u == null) return null;
final m = await supabase.from('profiles').select().eq('id', u.id).single();
currentPatient = Patient.fromMap(m);
return currentPatient;
}

Future<void> updateProfile(String name, int age, String phone) async {
await supabase.from('profiles').update({
'full_name': name,
'age': age,
'phone': phone,
}).eq('id', supabase.auth.currentUser!.id);
await loadProfile();
}

// ---------- LOOKUPS ----------
Future<List<Map<String, dynamic>>> departments() async =>
await supabase.from('departments').select().order('name');

Future<List<Map<String, dynamic>>> doctors() async => await supabase
.from('doctors')
.select('id, name, departments(name)')
.order('name');

Future<List<Map<String, dynamic>>> doctorsForDepartment(
int departmentId) async =>
await supabase
.from('doctors')
.select('id, name')
.eq('department_id', departmentId)
.order('name');

// ---------- QUEUE ----------
Future<List<QueueTicket>> tickets() async {
final data = await supabase
.from('queue_tickets')
.select('*, profiles(full_name, phone), departments(name), doctors(name)')
.order('created_at');
return data.map((e) => QueueTicket.fromMap(e)).toList();
}

Future<void> checkIn(int departmentId, String reason) async {
await supabase.from('queue_tickets').insert({
'patient_id': supabase.auth.currentUser!.id,
'department_id': departmentId,
'reason': reason,
});
}

Future<void> assignDoctor(int ticketId, int doctorId) async {
await supabase.from('queue_tickets').update({
'doctor_id': doctorId,
'status': 'In Consultation',
}).eq('id', ticketId);
}

Future<void> completeTicket(int id, String notes) async {
await supabase
.from('queue_tickets')
.update({'status': 'Completed', 'notes': notes}).eq('id', id);
}

Future<void> deleteTicket(int id) async {
await supabase.from('queue_tickets').delete().eq('id', id);
}

Future<int> ahead(int ticketId) async {
final r = await supabase.rpc('queue_ahead', params: {'ticket_id': ticketId});
return (r as num).toInt();
}

// ---------- APPOINTMENTS ----------
Future<List<Appointment>> appointments() async {
final data = await supabase
.from('appointments')
.select('*, profiles(full_name), doctors(name, departments(name))')
.order('appointment_date');
return data.map((e) => Appointment.fromMap(e)).toList();
}

Future<void> bookAppointment(int doctorId, DateTime date, String time) async {
await supabase.from('appointments').insert({
'patient_id': supabase.auth.currentUser!.id,
'doctor_id': doctorId,
'appointment_date': date.toIso8601String().split('T').first,
'appointment_time': time,
});
}

Future<void> setAppointmentStatus(int id, String status) async {
await supabase.from('appointments').update({'status': status}).eq('id', id);
}

Future<void> deleteAppointment(int id) async {
await supabase.from('appointments').delete().eq('id', id);
}

// ---------- REPORT ----------
Future<Map<String, int>> report() async {
final p = await supabase.from('profiles').select('id');
final t = await supabase.from('queue_tickets').select('status');
final a = await supabase.from('appointments').select('id');
return {
'Registered': p.length,
'Checked in': t.length,
'Waiting': t.where((x) => x['status'] == 'Waiting').length,
'Completed': t.where((x) => x['status'] == 'Completed').length,
'Appointments': a.length,
};
}
}

