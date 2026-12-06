# ClinicQ - Clinic Queue Management

ClinicQ is a Flutter mobile and web app that helps a clinic manage patient queues
and appointments. It is connected to a Supabase (PostgreSQL) database.

Course: PROG 202 Software Engineering, Limkokwing University of Creative Technology, Sierra Leone
Project: Final Project

## Problem
Clinics that use paper or verbal queues have long, disorganised waiting. Patients
cannot see how many people are ahead of them, and staff lose track of who has been
seen. ClinicQ puts registration, queueing and appointments in one system.

## Features
- Register, login, logout and persistent session (Supabase Auth)
- User profile view and edit
- Check in to a department and join the waiting queue
- Waiting queue with search and status filters
- "It's your turn" banner when staff call a patient
- Book, cancel, complete and delete appointments, with search and filters
- Staff-only Queue Control (call next patient, call by phone, complete with notes)
- Staff-only Daily Report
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
- appointments.patient_id references profiles(id)
- appointments.doctor_id references doctors(id)

Constraints include primary keys, foreign keys, NOT NULL, UNIQUE (phone, department
name), and CHECK rules (age range, gender, role, ticket status, appointment status).
Row Level Security limits patients to their own records, and only staff can change
queue status.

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
queue_control, book_appointment, appointments, report, profile
```

## How to run
1. Install Flutter and run `flutter doctor`
2. Clone the repository and open the folder
3. Run `flutter pub get`
4. Open `lib/config.dart` and set your Supabase URL and anon key
5. Run `flutter run -d chrome`

## Author
Alpha Abubakarr Leigh, Student ID: 905006066

