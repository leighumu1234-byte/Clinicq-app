class QueueTicket {
final int id;
final String patientId;
final String patientName;
final String patientPhone;
final int departmentId;
final String department;
final int? doctorId;
final String? doctorName;
final String reason;
final String status;
final String? notes;

QueueTicket({
required this.id,
required this.patientId,
required this.patientName,
required this.patientPhone,
required this.departmentId,
required this.department,
this.doctorId,
this.doctorName,
required this.reason,
required this.status,
this.notes,
});

factory QueueTicket.fromMap(Map<String, dynamic> m) => QueueTicket(
id: m['id'],
patientId: m['patient_id'],
patientName: m['profiles']?['full_name'] ?? '',
patientPhone: m['profiles']?['phone'] ?? '',
departmentId: m['department_id'],
department: m['departments']?['name'] ?? '',
doctorId: m['doctor_id'],
doctorName: m['doctors']?['name'],
reason: m['reason'],
status: m['status'],
notes: m['notes'],
);
}

