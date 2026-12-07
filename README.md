# Smart Campus App

A cross-platform **Flutter** mobile application built for the **Mobile Computing Final Project**. Smart Campus App helps university students manage their class schedules (fully offline), follow real-time campus announcements, browse live university information from an external REST API, and securely manage their personal profiles.

---

## Features & Mandatory Requirements

1. **Flutter UI & Navigation**
   - 6 accessible screens: **Login / Register**, **Home**, **Offline Schedule**, **Campus Updates (Announcements)**, **Campus Info**, and **Profile**.
   - Bottom navigation bar (`IndexedStack`) + named routes (`AppRoutes`) + `AuthGate`.
   - High-contrast **Light & Dark themes** and responsive layouts tested at **1.6× device font scaling** without overflow.

2. **Firebase Authentication & Security Restrictions**
   - Email & password **Registration**, **Login**, and **Logout** via `firebase_auth`.
   - Automatic session persistence across app restarts (`FirebaseAuth.instance.authStateChanges()`).
   - Strict university email domain restriction: **emails must end with `@alexu.eg`**.
   - Password complexity rules enforced with a live checklist: **minimum 8 characters, at least 1 uppercase letter, 1 lowercase letter, and 1 digit**.
   - Clear, user-friendly error messages for invalid credentials, duplicate emails, weak passwords, and network failures.

3. **Firebase Firestore (User Profile)**
   - Automatically creates a document at `users/{uid}` upon registration with fields: `name`, `email`, `photoUrl`, `role`, and `createdAt`.
   - Displays profile images via `Image.network` with graceful **initials fallback** (`UserAvatar`) when `photoUrl` is empty or fails to load (no paid Firebase Storage required).
   - Profile screen allows viewing and updating `name` and `photoUrl`, synced directly to Firestore.

4. **Firebase Realtime Database (Campus Announcements)**
   - Stores announcements (`title`, `body`, `timestamp`) under the `/announcements` node.
   - Real-time `StreamBuilder` (`onValue`) updates both the **Updates** tab and **Home** feed instantly without manual refresh when announcements are added, edited, or deleted from the app or Firebase Console.
   - Includes validated database rules in `database.rules.json`.

5. **Offline Schedule (Hive & SharedPreferences) + Admin Approval Lock**
   - Class catalog, course registration, weekly timetable, deadlines, and schedule edits stored locally in **Hive** (`registered_classes`, `schedule_classes`, `schedule_settings`) — works **100% offline / Airplane Mode**.
   - **Admin Approval Workflow:** Signing in as the Admin account (`admin@alexu.eg`) allows reviewing and accepting student course registrations/changes. Once a course is **Accepted & Locked** by Admin, students cannot edit or drop that course.
   - **SharedPreferences** persists the selected theme mode (`theme_mode`: light/dark) and restores it on app restart.

6. **External REST API (Campus Information)**
   - Fetches live Egyptian universities data from `http://universities.hipolabs.com/search?country=Egypt` using the `http` package.
   - Parses JSON into strongly typed `CampusModel` / `CampusEntity` classes.
   - Displays loading indicator while fetching and clear error feedback with a **Try again** button on network failure.

---

## Project Architecture (Clean Architecture + BLoC/Cubit)

```text
lib/
├── core/
│   ├── di/                # Dependency injection container
│   ├── errors/            # Exceptions & Failures
│   ├── network/           # ApiClient & REST endpoints
│   ├── routes/            # Named routes (AppRoutes)
│   ├── theme/             # Light/Dark AppTheme & ThemeCubit (SharedPreferences)
│   └── widgets/           # Reusable UI components (AppTopBar, UserAvatar, AppCard, etc.)
├── features/
│   ├── auth/              # Firebase Auth, @alexu.eg & password validators, Login/Register UI
│   ├── home/              # Dashboard integrating Hive schedule, live announcements & profile
│   ├── schedule/          # Offline Hive schedule + Admin approval/lock workflow
│   ├── announcements/     # Firebase Realtime Database live feed & CRUD sheet
│   ├── campus/            # External REST API (http) + JSON model parsing
│   └── profile/           # Firestore users/{uid} profile view & edit sheet
└── main.dart              # Firebase/Hive/SharedPreferences init, AuthGate & AppShell
```

---

## Getting Started

### Prerequisites
- Flutter SDK (`^3.13.5`)
- Android Studio / Xcode / Emulator
- A Firebase project with **Authentication (Email/Password)**, **Cloud Firestore**, and **Realtime Database** enabled.

### Setup & Run
1. Install dependencies:
   ```bash
   flutter pub get
   ```
2. Place your Firebase Android config file at:
   ```text
   android/app/google-services.json
   ```
3. (Optional) Apply `database.rules.json` in **Firebase Console → Realtime Database → Rules**.
4. Run the application:
   ```bash
   flutter run
   ```
5. Run static analysis & automated tests:
   ```bash
   dart analyze lib test
   flutter test
   ```

---

## Demo & Admin Accounts

- **Student account:** Register any `@alexu.eg` email (e.g., `student@alexu.eg`) with a password meeting complexity rules (e.g., `Student123`).
- **Admin account:** Register or sign in with `admin@alexu.eg` (e.g., `Admin1234`) to enter **Admin Approval Mode** on the Schedule screen and accept/lock student courses.

---

## Documentation
- See [REPORT.md](REPORT.md) for the full project report (Introduction, Implementation Details, Technology Justifications, and Screenshots).
