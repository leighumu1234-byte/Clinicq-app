# ClinicQ - Clinic Queue Management

ClinicQ is a Flutter mobile and web app that helps a clinic manage patient queues
and appointments. It is connected to a Supabase (PostgreSQL) database.

Course: PROG 202 Software Engineering, Limkokwing University of Creative Technology, Sierra Leone
Project: Final Project

## Problem
Clinics that use paper or verbal queues have long, disorganised waiting. Patients
cannot see how many people are ahead of them, and staff lose track of who has been
seen. ClinicQ puts registration, queueing and appointments in one system.

## Users
- **Patient:** registers, checks in, sees only their own ticket and appointments.
- **Receptionist:** sees all tickets, assigns each waiting patient to a doctor, and reads the daily report.

## Features
- Register, login, logout and persistent session (Supabase Auth)
- User profile view and edit
- Check in to a department and join the queue
- Private queue tab: a patient sees only their own ticket, how many patients are ahead,
and an "It's your turn" message with the doctor's name
- Receptionist screen to assign a doctor, call the patient by phone and complete the consultation with notes
- Book, cancel, complete and delete appointments, with search and filters
- Receptionist Daily Report
- Loading indicators, empty states, input validation, and clear error messages
for network and database failures

## Tech stack
- Flutter (Dart)
- Supabase: Auth, PostgreSQL, Row Level Security
- Packages: supabase_flutter, url_launcher

## Database design
Tables: profiles, departments, doctors, queue_tickets, appointments

- profiles.id references auth.users(id)
- doctors.department_id references departments(id)
- queue_tickets.patient_id references profiles(id)
- queue_tickets.department_id references departments(id)
- queue_tickets.doctor_id references doctors(id)
- appointments.patient_id references profiles(id)
- appointments.doctor_id references doctors(id)

Constraints include primary keys, foreign keys, NOT NULL, UNIQUE (phone, department
name), and CHECK rules (age range, gender, role, ticket status, appointment status).

## Security
Row Level Security is on for every table. A patient can read only their own profile,
queue tickets and appointments. Only the receptionist can see all records and assign
doctors. Users cannot change their own role.

## Project structure
```
lib/
main.dart
config.dart
routes.dart
models/ patient, queue_ticket, appointment
services/ db_service.dart (all Supabase calls)
widgets/ custom_button, custom_text_field, dashboard_card, data_loader
screens/ splash, login, register, home, check_in, waiting_queue,
queue_control (Reception), book_appointment, appointments, report, profile
```

## How to run
1. Install Flutter and run `flutter doctor`
2. Clone the repository and open the folder
3. Run `flutter pub get`
4. Open `lib/config.dart` and set your Supabase URL and anon key
5. Run `flutter run -d chrome`

## Author
Alpha Abubakarr Leigh, Student ID: 905006066

