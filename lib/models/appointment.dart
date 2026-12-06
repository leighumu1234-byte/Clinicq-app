class Appointment {
final int id;
final String patientId;
final String patientName;
final String doctor;
final String department;
final String date;
final String time;
final String status;

Appointment({
required this.id,
required this.patientId,
required this.patientName,
required this.doctor,
required this.department,
required this.date,
required this.time,
required this.status,
});

factory Appointment.fromMap(Map<String, dynamic> m) => Appointment(
id: m['id'],
patientId: m['patient_id'],
patientName: m['profiles']?['full_name'] ?? '',
doctor: m['doctors']?['name'] ?? '',
department: m['doctors']?['departments']?['name'] ?? '',
date: m['appointment_date'],
time: m['appointment_time'],
status: m['status'],
);
}

