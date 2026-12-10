# QR Attendance Checker

A Flutter mobile application that lets a teacher generate a QR code for a class session and lets students scan it to record their attendance. Data is stored in Cloud Firestore and updates in real time.

---

## Developer Information

| | |
|---|---|
| **Student Name** | Patalinghug, Kyle Andrei F. |
| **Course** | CSIT284 – Platform-based Development (Mobile) |
| **Section** | G01 |
| **Workstation Number** | WS-42 |

---

## Project Overview

**Problem.** Taking attendance by roll call or paper sign-in sheets wastes class time, is easy to get wrong, and makes it hard to see who was late or absent.

**Intended users.**
- **Teachers**, who start a class session and monitor who has checked in.
- **Students**, who mark their own attendance by scanning the session's QR code.

**Purpose.** QR Attendance Checker replaces manual attendance with a quick QR scan. Each session has its own QR code that expires, and each student can be recorded only once per session.

## Project Objectives

- Let a teacher start a timed class session and show a QR code for it.
- Let students record attendance by scanning the QR code with their student ID.
- Automatically mark students as **Present** or **Late**, and list unchecked students as **Absent**.
- Prevent invalid attendance: duplicate scans, expired or closed sessions, unknown student IDs and invalid QR codes.
- Store sessions and attendance in a cloud database so every device sees the same data in real time.
- Keep a history of past sessions with attendance counts.

## Features

- **Teacher screen:** start a new session, display its QR code, see the session status, and close the session manually.
- **Student screen:** enter a student ID, scan the QR code, and see the result of the scan.
- **QR code generation:** each QR code encodes the session ID and its creation and expiry times.
- **QR code scanning:** uses the device camera to read the code.
- **Present / Late detection:** scans after the late cutoff are marked Late.
- **Session expiry:** a QR code stops working after a set time or when the teacher closes the session.
- **Duplicate prevention:** one attendance record per student per session.
- **Roster validation:** only students on the class roster can check in.
- **Attendance list:** per-session list of Present, Late and Absent students.
- **Session history:** all previous sessions with the number of students who checked in.
- **Real-time updates:** the attendance list updates automatically when a student checks in.
- **Input validation and error messages:** empty student ID, invalid QR code, expired or closed session, and save failures are all reported to the user.

## Technology Stack

| Category | Technology |
|---|---|
| Framework | Flutter (Material 3) |
| Language | Dart |
| Database | Cloud Firestore |
| Firebase setup | `firebase_core` |
| QR generation | `qr_flutter` |
| QR scanning | `mobile_scanner` |
| State management | `ChangeNotifier` (a singleton `AttendanceService` with Firestore snapshot listeners) |

## Installation and Setup Instructions

**Requirements:** Flutter SDK (Dart `^3.13.0`), a code editor such as VS Code, and Google Chrome or an Android device or emulator.

1. **Clone the repository**
   ```bash
   git clone https://github.com/KyleAndreiii/CSIT284-Capstone-Patalinghug.git
   cd CSIT284-Capstone-Patalinghug
   ```
2. **Install dependencies**
   ```bash
   flutter pub get
   ```
3. **Configure Firebase**
   - The repository already contains `lib/firebase_options.dart` and `android/app/google-services.json` for the project's Firebase project, so you can run the app as-is.
   - To use your own Firebase project instead: create a project in the Firebase console, enable **Cloud Firestore**, then run `flutterfire configure` to regenerate `lib/firebase_options.dart`.
   - Make sure your Firestore security rules allow reads and writes for the `sessions` and `attendance` collections while testing.
4. **Run the app**
   ```bash
   flutter run
   ```
   To run in Chrome (no emulator needed):
   ```bash
   flutter run -d chrome
   ```
5. **Try it with two devices or windows.** Open the app in one window as the **Teacher** and in another as the **Student**. For two Chrome windows, use different ports:
   ```bash
   flutter run -d chrome --web-port 5000
   flutter run -d chrome --web-port 5001
   ```

**Sample student IDs** (from the class roster): `2023-00101`, `2023-00102`, `2023-00103`, `2023-00104`, `2023-00105`.

## Screenshots

> Add your screenshots to `docs/screenshots/` using these file names.

| Home | Teacher (QR code) |
|---|---|
| ![Home](docs/screenshots/home.png) | ![Teacher](docs/screenshots/teacher-qr.png) |

| Student scan result | Attendance list |
|---|---|
| ![Student](docs/screenshots/student-success.png) | ![Attendance list](docs/screenshots/attendance-list.png) |

| Session history | Error handling |
|---|---|
| ![History](docs/screenshots/session-history.png) | ![Error](docs/screenshots/student-error.png) |

## Application Architecture

### Project structure

```
lib/
├── main.dart                  # Firebase initialization and app entry point
├── firebase_options.dart      # Generated Firebase configuration
├── data/dummy_data.dart       # Class info, roster and timing settings
├── models/                    # ClassSession, AttendanceRecord, QrPayload, Student
├── services/
│   └── attendance_service.dart  # All Firestore reads/writes and attendance rules
├── screens/                   # Home, Teacher, Student, Scanner, Attendance List, Session History
├── widgets/                   # Reusable widgets (class info card, attendance tile)
└── utils/format.dart          # Date/time formatting
```

### Navigation flow

```
Home ──┬── Teacher ──── Attendance List
       ├── Student ──── Scanner
       └── Session History ──── Attendance List
```

### State management

`AttendanceService` is a singleton that extends `ChangeNotifier`. It subscribes to the Firestore `sessions` and `attendance` collections with `snapshots()` listeners, keeps an in-memory copy, and calls `notifyListeners()` on every change. Screens rebuild automatically, which is why the teacher's attendance list updates as soon as a student scans.

### Database structure (Cloud Firestore)

**`sessions/{sessionId}`** – for example `SES-1796922317449`

| Field | Type | Description |
|---|---|---|
| `className` | string | Name of the class |
| `section` | string | Section (e.g. `BSIT-3A`) |
| `createdAt` | timestamp | When the session started |
| `expiresAt` | timestamp | When the QR code stops working |
| `isActive` | boolean | `false` once the session is closed |

**`attendance/{sessionId}_{studentId}`** – for example `SES-1796922317449_2023-00101`

| Field | Type | Description |
|---|---|---|
| `sessionId` | string | The session the record belongs to |
| `studentId` | string | The student who checked in |
| `status` | string | `Present` or `Late` |
| `timestamp` | timestamp | When the student checked in |

Using `{sessionId}_{studentId}` as the document ID guarantees one record per student per session.

### How attendance is recorded

1. The teacher taps **Start Session**. A `sessions` document is created, and any previously active session is closed.
2. The app encodes the session as a QR payload: `ATTENDANCE|sessionId|createdAtMillis|expiresAtMillis`.
3. The student enters a student ID and scans the QR code. The payload is parsed; anything that doesn't match this format is rejected as an invalid QR code.
4. `markAttendance` runs a **Firestore transaction** that checks the roster, whether the session is active, whether it has expired, and whether the student has already checked in. If everything passes, it writes the attendance record as Present, or Late if the scan is after the late cutoff.

### Timing settings

Defined in `lib/data/dummy_data.dart`:

- A session expires **30 minutes** after it starts.
- A student is marked **Late** if they scan more than **15 minutes** after the session starts.

## Known Limitations

- **One class and section only.** The class name, section and timing settings are fixed in code.
- **Hardcoded roster.** The five-student roster is stored in `dummy_data.dart`, not in the database.
- **No login or accounts.** Anyone who opens the app can use the Teacher screen, and a student can type any roster ID.
- **No report export** (for example CSV or PDF).
- **Time checks use the device clock** of the student's device.
- **Firestore rules are open for development.** They would need to be tightened for real use.
- **QR scanning on Chrome** requires a webcam and camera permission; on a phone it uses the device camera.

## Future Improvements

- Firebase Authentication with separate teacher and student accounts.
- Manage the class roster, multiple classes and sections from inside the app.
- Tighter Firestore security rules, and server-side validation of attendance.
- Export attendance reports (CSV or PDF) and show analytics such as attendance rate per student.
- Notifications or reminders when a session starts.
- Rotating or one-time QR codes, and location checks, to prevent sharing the code with absent classmates.
- Offline support and automated tests.

---

*CSIT284 Capstone Project – Patalinghug, Kyle Andrei F.*
