class Patient {
final String id;
final String name;
final int age;
final String phone;
final String gender;
final String role;

Patient({
required this.id,
required this.name,
required this.age,
required this.phone,
required this.gender,
required this.role,
});

factory Patient.fromMap(Map<String, dynamic> m) => Patient(
id: m['id'],
name: m['full_name'],
age: m['age'],
phone: m['phone'],
gender: m['gender'],
role: m['role'] ?? 'patient',
);
}

