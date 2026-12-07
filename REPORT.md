# Mobile Computing Final Project — Detailed Report

## Project Title: Smart Campus App

---

## 1. Introduction

**Smart Campus App** is a Flutter-based mobile application designed to centralize essential university student services in a single, accessible, offline-capable platform. Students frequently juggle multiple disconnected tools for checking their weekly class timetables, following urgent faculty announcements, updating their personal records, and looking up campus/university information.

Smart Campus App solves this problem by integrating modern cloud services (**Firebase Authentication**, **Cloud Firestore**, and **Firebase Realtime Database**), local offline persistence (**Hive** and **SharedPreferences**), and live external data (**REST API** via `http`) into a clean, responsive Material 3 interface built with **Clean Architecture** and **BLoC/Cubit** state management.

---

## 2. Implementation Details

### 2.1 Flutter UI, Navigation & Accessibility
- **Screens (6 total):**
  1. **Login / Register Screen** (`lib/features/auth/presentation/pages/login_page.dart`)
  2. **Home Dashboard** (`lib/features/home/presentation/pages/home_page.dart`)
  3. **Offline Schedule & Admin Approval Screen** (`lib/features/schedule/presentation/pages/schedule_page.dart`)
  4. **Live Campus Announcements Screen** (`lib/features/announcements/presentation/pages/announcements_page.dart`)
  5. **Campus Information Screen** (`lib/features/campus/presentation/pages/campus_page.dart`)
  6. **Student Profile Screen** (`lib/features/profile/presentation/pages/profile_page.dart`)
- **Navigation:** `AuthGate` listens to authentication state and transitions between `LoginPage` and `AppShell`. Inside `AppShell`, a 5-tab `AppBottomNavBar` backed by an `IndexedStack` preserves tab state across Home, Schedule, Updates, Campus, and Profile. Named routes (`AppRoutes.login`, `AppRoutes.home`) are registered in `MaterialApp`.
- **Accessibility:** High-contrast Light and Dark themes are defined in `AppTheme`. Every screen uses scrollable containers (`SingleChildScrollView` / `ListView`), flexible wrapping (`Wrap` / `Expanded`), and responsive quick-access layouts that adapt vertically when device text scaling increases (verified via automated widget tests at `1.6×` font scale).

### 2.2 Firebase Authentication & Security Restrictions
- Implemented in `lib/features/auth/data/services/auth_service.dart`, `auth_validators.dart`, and `auth_cubit.dart`.
- Supports **Register**, **Sign In**, and **Sign Out** with email and password via `FirebaseAuth.instance`.
- **Session Persistence:** `AuthCubit` subscribes to `FirebaseAuth.instance.authStateChanges()`, keeping users signed in automatically after closing and reopening the app.
- **Validation Restrictions:**
  - **University Domain Restriction:** All login and registration emails must end with `@alexu.eg`.
  - **Password Complexity Rules:** Passwords must be at least 8 characters long and contain at least 1 uppercase letter (`A-Z`), 1 lowercase letter (`a-z`), and 1 digit (`0-9`), with a live interactive checklist during registration.
  - **Clear Error Handling:** Maps Firebase error codes (`invalid-credential`, `wrong-password`, `user-not-found`, `email-already-in-use`, `weak-password`, `too-many-requests`, `network-request-failed`) into readable error banners.

### 2.3 Firebase Firestore (User Profile)
- Implemented in `lib/features/profile/data/datasources/profile_remote_datasource.dart` and `user_profile_model.dart`.
- Upon registration, a document is created at `users/{uid}` containing `name`, `email`, `photoUrl`, `role`, and `createdAt` (`FieldValue.serverTimestamp()`).
- **Profile Image Without Paid Storage:** Profile pictures are stored as URLs in `photoUrl` and rendered using `Image.network` inside `UserAvatar`. If `photoUrl` is empty, invalid, or fails to load, `UserAvatar` automatically falls back to the student's **initials**.
- **Profile Editing:** Students can edit their full name and photo URL via `EditProfileSheet`, which updates Firestore `users/{uid}` and refreshes the UI across all screens (Home, Updates, Campus, Schedule, and Profile).

### 2.4 Firebase Realtime Database (Campus Announcements)
- Implemented in `lib/features/announcements/data/services/announcements_service.dart`, `announcement_model.dart`, `announcements_page.dart`, and `announcement_sheet.dart`.
- Stores announcements under `/announcements` with fields `title`, `body`, and `timestamp` (`ServerValue.timestamp`).
- **Live Updates:** Uses `StreamBuilder` subscribed to `FirebaseDatabase.instance.ref('announcements').onValue`. Any announcement added, edited, or deleted (from inside the app or directly in the Firebase Console) updates the UI instantly without manual refresh, both in the **Updates** tab and the **Home** dashboard's *Latest updates* section.
- Security rules are documented in `database.rules.json`.

### 2.5 Offline Schedule (Hive & SharedPreferences) + Admin Course Approval Lock
- Implemented in `lib/features/schedule/` and `lib/core/theme/theme_cubit.dart`.
- **Hive Local Storage:** Opens three local Hive boxes on startup (`registered_classes`, `schedule_classes`, `schedule_settings`). Students can browse the course catalog, register courses (with prerequisite and time-conflict checks), add assignment/project deadlines, reschedule lectures/labs, and unregister courses **completely offline (Airplane Mode)**.
- **Admin Account & Course Lock:**
  - Signing in with `admin@alexu.eg` activates **Admin Approval Mode**.
  - Newly registered courses start with status `Pending admin approval`.
  - When Admin taps **Accept & Lock**, the course status is persisted as `accepted`. Once accepted, the course displays an **Accepted · Locked** badge and its Edit/Unregister controls are disabled and blocked for student accounts (only Admin can unlock it again).
- **SharedPreferences:** `ThemeCubit` saves the user's light/dark theme preference under `'theme_mode'` in `SharedPreferences` and restores it immediately in `main()` before `runApp()`.

### 2.6 External REST API (Campus Information)
- Implemented in `lib/features/campus/` and `lib/core/network/api_client.dart`.
- Fetches live higher-education institution records in Egypt from `http://universities.hipolabs.com/search?country=Egypt` using the `http` package with a 15-second timeout.
- Parses the JSON array into `CampusModel` / `CampusEntity` instances (`name`, `country`, `stateProvince`, `domains`, `webPages`).
- Displays `AppLoadingView` while fetching and `AppErrorView` with a clear network error message and **Try again** action when offline or if the server fails.

---

## 3. Technology Justifications

| Technology | Justification |
| :--- | :--- |
| **Flutter & Dart** | Single codebase for Android/iOS/Web with high-performance Material 3 UI, built-in accessibility (`TextScaler`), and strong typing. |
| **BLoC / Cubit (`flutter_bloc`)** | Predictable unidirectional state management with clean separation between UI, business logic, and data sources. |
| **Firebase Authentication** | Managed, secure email/password authentication with built-in token refresh, automatic session persistence, and standardized error codes. |
| **Cloud Firestore** | Document-oriented NoSQL database ideal for structured user profiles (`users/{uid}`) with flexible schema updates and offline caching. Storing `photoUrl` avoids Firebase Storage billing requirements. |
| **Firebase Realtime Database** | Low-latency WebSocket synchronization (`onValue` streams) makes it ideal for live campus announcements that must appear instantly across all connected devices. |
| **Hive** | Lightweight, pure-Dart NoSQL key-value store with zero native dependencies and fast synchronous reads, guaranteeing the class schedule works reliably in **Airplane Mode**. |
| **SharedPreferences** | Best-practice lightweight persistence for simple key-value user settings such as `theme_mode`, restored synchronously before rendering the first frame. |
| **HTTP Package (`http`) + Universities REST API** | Lightweight, official Dart HTTP client paired with a free, keyless public JSON API (`universities.hipolabs.com`) that reliably demonstrates async fetching, JSON model parsing, loading indicators, and offline error handling. |

---

## 4. Screenshots

> *Add screenshots captured from your device/emulator in `assets/screenshots/` and link them below:*

| Screen | Screenshot |
| :--- | :--- |
| **1. Login & Register (`@alexu.eg` + Password Rules)** | `assets/screenshots/01_login.png` |
| **2. Home Dashboard (Light & Dark Mode)** | `assets/screenshots/02_home.png` |
| **3. Offline Schedule (Airplane Mode + Admin Lock)** | `assets/screenshots/03_schedule.png` |
| **4. Live Campus Announcements (Realtime DB)** | `assets/screenshots/04_announcements.png` |
| **5. Campus Information (External REST API)** | `assets/screenshots/05_campus_info.png` |
| **6. Student Profile (Firestore + Photo URL / Initials)** | `assets/screenshots/06_profile.png` |
