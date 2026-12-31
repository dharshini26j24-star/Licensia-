# LICENSIA — Creative Commons & Legal Awareness Platform

<p align="center">
  <img src="assets/icon.png" alt="LICENSIA App Icon" width="110" />
</p>

> **Platform:** Android APK & Web Portal (Single Shared Flutter Codebase)  
> **Application ID:** `com.licensia.app`  
> **Latest Release:** `v1.0.0+1` — [`apk/licensia-release.apk`](apk/licensia-release.apk)  
> **Live Web Portal (CI/CD):** GitHub Pages (`deploy.yml`) & Firebase Hosting (`firebase/firebase.json`)  
> **Languages:** English (`EN`) & Tamil (`தமிழ்`)  
> **Status:** Production-Ready — Verified with `flutter analyze` (0 issues) & 42/42 Automated Tests

---

## Overview

**LICENSIA** is a modern, cross-platform Flutter application (Android APK + Responsive Web Portal) built with Material 3 to make **Copyright**, **Creative Commons (CC 4.0) Licensing**, **TASL Attribution**, and **Digital Legal Awareness** simple, visual, and accessible for students, educators, researchers, content creators, and developers.

From one unified codebase, learners can study illustrated Beginner/Intermediate/Advanced modules, compare all six Creative Commons licenses interactively, generate compliant TASL credit lines, practice with Multiple-Choice / True-False / Scenario-Based quizzes, measure Pre-Test to Post-Test knowledge gains, search a verified Knowledge Centre with automatic legal-advice escalation, listen via Text-to-Speech in English or Tamil, download lessons for offline reading, and synchronize progress seamlessly across devices via Firebase.

---

## Key Features

| Module | Capabilities |
| :--- | :--- |
| **Material 3 Responsive UI** | White & blue design system (`#1565C0` / `#1E88E5`), light/dark & WCAG AAA high-contrast themes, smooth fade-slide animations, and adaptive Mobile (`NavigationBar`), Tablet (`NavigationRail`), and Desktop (extended `NavigationRail`) layouts. |
| **Welcome & Firebase Auth** | Branded onboarding screen (`Get Started`, `Login`, `Explore`), Firebase Authentication with registration, email verification, password reset, strong password validation, logout, and anonymous guest mode. |
| **Dynamic Dashboard & Profile** | Personalized KPI tiles, curriculum progress tracker, daily legal tips, Creative Commons badge explorer, popular topics, editable profile, preferred language, quiz history, and bookmarks. |
| **Creative Commons Guides & Comparison** | Illustrated 7-concept visual introduction (Copyright, CC, Ownership, Permissions, Restrictions, Licensing, Public Domain), detailed learning pages for all 6 CC 4.0 licenses (`CC BY`, `CC BY-SA`, `CC BY-ND`, `CC BY-NC`, `CC BY-NC-SA`, `CC BY-NC-ND`), and a filterable interactive comparison matrix. |
| **License Chooser & TASL Generator** | Interactive calculator recommending the right CC 4.0 license from commercial/adaptation/ShareAlike preferences and generating ready-to-copy TASL attribution notices. |
| **Real-Life Examples** | 7 practical media case studies (Photographs, Videos, Music, Educational Resources, Research Papers, Social Media, Digital Artwork) with Correct TASL vs. Common Mistake breakdowns. |
| **3-Tier Learning Modules** | 6 structured Beginner, Intermediate, and Advanced modules (12 lessons) with illustrations, key takeaways, practical examples, pro tips, and persistent completion tracking. |
| **Interactive Quizzes & Pre/Post Assessments** | Multiple-Choice, True/False, Scenario-Based, and Mixed quizzes with automatic scoring, instant explanations, and full answer review—plus parallel 10-question Pre-Test & Post-Test assessments displaying improvement percentages and weak domains. |
| **Smart Recommendations** | Adaptive engine analyzing missed answers, weak assessment domains (`< 80%`), quiz scores, and incomplete lessons to suggest targeted lessons and dynamic Smart Practice Drills. |
| **Knowledge Search Assistant** | Offline-verified searchable Knowledge Centre covering Legal Terms, License Info, and Educational Q&A with automatic escalation banners clarifying when professional legal counsel is required. |
| **English & Tamil Localization** | Instant global `EN | தமிழ்` switcher translating navigation, buttons, lessons, quizzes, and notifications with persistent preference sync. |
| **Voice & Accessibility** | Cross-platform Text-to-Speech (`en-US` & `ta-IN`), adjustable font scaling (`85%–150%`), WCAG AAA high-contrast themes, screen-reader `Semantics` announcements, and voice-friendly command navigation. |
| **Offline Learning & Auto-Sync** | Download individual or all modules (English + Tamil bundles) for offline reading; queues offline progress and automatically syncs with Cloud Firestore when internet returns. |
| **Bookmarks, Favorites & Notes** | Bookmark licenses, star favorite lessons, write/search/edit/copy personal study notes, and sync saved content across Android & Web devices. |
| **Notifications & Reminders** | User-controlled Daily Legal Tips, Lesson Reminders (custom time picker), Unfinished Learning alerts, and Quiz notifications with live unread AppBar badge. |
| **Firebase Backend & Security Rules** | Full CRUD across 7 Firestore collections (`users`, `lessons`, `licences`, `quizzes`, `results`, `bookmarks`, `learning_progress`), Firebase Storage, Cloud Functions v2, and strict Firestore/Storage Security Rules. |
| **Secure Role-Based Admin Dashboard** | Separate `/admin` portal protected by RBAC (`admin: true` claim or admin credentials) to manage users, lessons, licences, learning materials, quiz questions, and view platform analytics. |
| **Analytics & Progress Reports** | Visual Quiz Score Trend line chart, Pre-Test vs. Post-Test growth chart, Topic-Wise mastery bars, total study time, exportable report summary, and Admin Analytics leaderboard. |

---

## Technical Flow

### End-to-End Application & Data Flow

```mermaid
flowchart TD
    User["Learner / Creator / Administrator"] --> Platform["Flutter Single Codebase (Android APK + Web Portal)"]

    Platform --> Shell["ResponsiveShell (Mobile NavBar / Tablet Rail / Desktop Extended Rail)"]
    Shell --> A11y["Accessibility & Localization Layer (EN/TA + Font Scale + WCAG High Contrast + TTS)"]

    A11y --> Onboarding["Welcome & Firebase Auth (Register / Login / Verify / Guest)"]
    A11y --> Learning["Learning Experience (Dashboard, CC Intro, 6 Licenses, Comparison, Real-Life Examples, Modules, Chooser)"]
    A11y --> Evaluation["Evaluation & AI-Style Guidance (Quizzes, Pre/Post Tests, Smart Recommendations, Knowledge Search)"]
    A11y --> Productivity["Productivity (Offline Downloads, Bookmarks & Notes, Notifications, Progress Analytics)"]
    A11y --> Admin["Secure Admin Portal (/admin — RBAC Guard)"]

    Learning --> LocalStore["Local Persistence (SharedPreferences + Offline Lesson JSON Bundles)"]
    Evaluation --> LocalStore
    Productivity --> LocalStore
    Admin --> LocalStore

    LocalStore --> SyncEngine["OfflineSyncService (Connectivity Monitor + Pending Sync Queue)"]
    SyncEngine -->|"Internet Online"| Firebase["Firebase Cloud Backend"]

    subgraph Firebase ["Firebase Cloud Platform"]
        Auth["Firebase Authentication (Email/Pass, Guest, Admin Custom Claims)"]
        Firestore["Cloud Firestore (7 Collections + Security Rules)"]
        Storage["Firebase Storage (Avatars, Notes Exports, Lesson Media)"]
        Functions["Cloud Functions v2 (Improvement Calc, Result Triggers, Recommendations, Daily Tips)"]
    end

    Firestore --> Analytics["Learner & Admin Analytics Charts"]
```

### Offline-First Synchronization Sequence

```mermaid
sequenceDiagram
    participant Learner
    participant App as LICENSIA App
    participant Local as Local Storage
    participant Net as Connectivity Monitor
    participant FB as Firebase (Firestore & Functions)

    Learner->>App: Download Module for Offline Reading
    App->>Local: Persist English & Tamil Lesson Bundle
    Learner->>App: Complete Lesson / Submit Quiz (Offline)
    App->>Local: Save Progress + Increment Pending Sync Queue
    Net-->>App: Internet Restored (Wi-Fi / Mobile / Web)
    App->>FB: Auto-Sync Progress, Results, Bookmarks & Notes
    FB-->>FB: Firestore Rules Validate Owner UID & Score Bounds
    FB-->>FB: Cloud Function Updates User Aggregate Stats
    FB-->>App: Sync Confirmed (Reset Pending Queue & Update Timestamp)
```

---

## Architecture & Project Structure

```text
greatest/
├── .github/workflows/
│   └── deploy.yml                    # CI/CD: analyze, test, build Web Portal & APK, deploy Pages
├── apk/
│   └── licensia-release.apk          # Production Android Release APK
├── assets/
│   ├── icon.png                      # Branded LICENSIA Launcher Icon (512x512)
│   └── screenshots/                  # Application screenshots
├── Source-Code/
│   ├── android/                      # Android config (applicationId: com.licensia.app, splash, icons)
│   ├── web/                          # Web Portal shell (index.html splash, manifest.json, icons)
│   ├── firebase/
│   │   ├── firebase.json             # Hosting, Firestore, Storage, Functions config
│   │   ├── firestore.rules           # Production security rules for all 7 collections
│   │   ├── firestore.indexes.json    # Composite query indexes
│   │   ├── storage.rules             # Owner-scoped media & export rules
│   │   └── functions/                # Node.js 20 Cloud Functions v2 backend
│   ├── lib/
│   │   ├── core/                     # AppConfig, AppLocalizations (EN/TA), FirebaseBootstrap
│   │   ├── models/                   # Typed models (UserProfile, LearningModule, Quiz, Assessment, Note, etc.)
│   │   ├── providers/                # AppState navigation & theme controller
│   │   ├── routes/                   # Centralized AppRoutes (22 named routes)
│   │   ├── screens/                  # All 20+ production screens (zero placeholders)
│   │   ├── services/                 # Auth, Firestore CRUD, Storage, Functions, OfflineSync, Voice, A11y, Analytics, Admin
│   │   ├── theme/                    # Material 3 White/Blue + WCAG AAA High-Contrast themes
│   │   ├── utils/                    # InputValidators & sanitization helpers
│   │   └── widgets/                  # Reusable cards, charts, ResponsiveShell, LanguageSwitcher, SpeakButton
│   └── test/
│       ├── widget_test.dart          # Core shell, localization, a11y, offline, notes, notifications, Firebase, Admin, Analytics tests
│       ├── unit_security_test.dart   # Validation, XSS sanitization, URL safety, RBAC & recommendation unit tests
│       └── responsive_navigation_test.dart # Mobile (390px), Tablet (768px), Desktop (1440px) & all 22 routes tests
└── README.md
```

---

## Technology Stack

| Layer | Technologies |
| :--- | :--- |
| **Framework & Language** | Flutter `3.50+`, Dart `3.14+` |
| **UI & Design** | Material 3, Custom `CustomPainter` Analytics Charts, Responsive Breakpoints (`<600`, `600–1023`, `>=1024`) |
| **Backend & Cloud** | Firebase Authentication, Cloud Firestore, Firebase Storage, Cloud Functions v2, Firebase Hosting |
| **Offline & Device APIs** | `shared_preferences`, `connectivity_plus`, `flutter_tts` (Android & Web Speech API) |
| **Security & Validation** | Role-Based Access Control (RBAC), Firestore & Storage Security Rules, `InputValidators` sanitization |
| **Testing & CI/CD** | `flutter_test` (42 unit, security & multi-viewport widget tests), `flutter analyze`, GitHub Actions |

---

## Screenshots & Responsive Layouts

| Layout | Breakpoint | Navigation Pattern | Verification |
| :--- | :--- | :--- | :--- |
| **Mobile (Android APK / Mobile Browser)** | `< 600px` (`390×844`) | Bottom `NavigationBar` + Compact AppBar | Verified across all 22 routes (0 overflows) |
| **Tablet** | `600px – 1023px` (`768×1024`) | Compact `NavigationRail` + Multi-column cards | Verified with automated widget tests |
| **Desktop / Web Portal** | `>= 1024px` (`1440×900`) | Extended `NavigationRail` + `DataTable` & Split views | Verified with automated widget tests |

> Add device/browser captures inside [`assets/screenshots/`](assets/screenshots/) to showcase live screens directly in this section.

---

## Setup Instructions

### Prerequisites
- Flutter SDK (`3.24+` / `3.50+`, channel `stable`)
- Dart SDK (`3.5+`)
- Android SDK & JDK 17+ (for Android APK builds)
- Chrome (for Web Portal testing)
- Firebase CLI (`npm install -g firebase-tools`) for cloud deployment

### Local Installation & Run

```bash
# 1. Clone the repository
git clone https://github.com/dharshini26j24-star/Licensia-.git
cd Licensia-/Source-Code

# 2. Install Flutter packages
flutter pub get

# 3. (Optional) Regenerate Android & Web launcher icons from assets/icon.png
dart run flutter_launcher_icons

# 4. Run static analysis and all 42 automated tests
flutter analyze
flutter test

# 5. Run on Web (Chrome) or connected Android device
flutter run -d chrome
flutter run -d android
```

---

## Android APK Installation

A pre-built release APK is generated at [`apk/licensia-release.apk`](apk/licensia-release.apk).

### Option 1: Direct Install on Android Phone
1. Download `apk/licensia-release.apk` onto your Android device (`Android 6.0 / API 23` or higher).
2. Enable **Install unknown apps** for your browser or file manager when prompted.
3. Tap `licensia-release.apk` → **Install** → open **LICENSIA**.

### Option 2: Install via ADB (USB Debugging)
```bash
adb install -r apk/licensia-release.apk
```

### Rebuild Release APK from Source
```bash
cd Source-Code
flutter build apk --release
cp build/app/outputs/flutter-apk/app-release.apk ../apk/licensia-release.apk
```

---

## Web Portal & Firebase Deployment Commands

### 1. Build Production Flutter Web Portal
```bash
cd Source-Code
flutter build web --release
```
Production static assets are emitted to `Source-Code/build/web/`.

### 2. Configure Firebase Project (One-Time)
```bash
firebase login
dart pub global activate flutterfire_cli
cd Source-Code
flutterfire configure
```

### 3. Deploy Web Portal, Security Rules & Cloud Functions to Firebase
```bash
# Install Cloud Functions dependencies
cd Source-Code/firebase/functions
npm install

# Deploy Hosting (Web Portal), Firestore Rules/Indexes, Storage Rules & Functions
cd ..
firebase deploy --only hosting,firestore:rules,firestore:indexes,storage,functions
```

### 4. Automated GitHub Pages Deployment
Pushing to `main` automatically runs [`.github/workflows/deploy.yml`](.github/workflows/deploy.yml) to verify tests, build the release APK artifact, and deploy the Flutter Web Portal to GitHub Pages.

---

## Security & Testing Summary

- **Firestore Security Rules ([`firestore.rules`](Source-Code/firebase/firestore.rules)):** Owner-scoped read/write on `users`, `results`, `bookmarks`, and `learning_progress`; score bounds & string-length validation; admin-only writes on curated `lessons`, `licences`, and `quizzes`; default deny.
- **Storage Security Rules ([`storage.rules`](Source-Code/firebase/storage.rules)):** Owner-scoped avatars (`<= 5 MB`, `image/*`) and notes exports (`<= 2 MB`, `application/json`).
- **Admin RBAC:** Separate `/admin` route guarded by Firebase custom claim (`admin: true`) or authorized administrator credentials (`admin@licensia.app`).
- **Automated Verification:**
  - `flutter analyze` → **0 issues**
  - `flutter test` → **42 / 42 tests passed** across unit, security, RBAC, offline sync, localization, accessibility, and multi-viewport responsive route suites.

---

## License

Built for educational legal awareness & Creative Commons licensing literacy. See individual Creative Commons 4.0 license terms inside the app for content reuse guidance.
