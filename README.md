# Mindoro

> Cross-platform study productivity app built with **Flutter**, **Riverpod**, and **Supabase**, featuring an interactive offline **Demo Mode** for instant exploration.

## Screenshots

### Authentication & Focus Workspace

| Sign In & Demo Mode | Home Dashboard (Midnight) | Active Focus & Linked Task |
| :---: | :---: | :---: |
| <img src="docs/screenshots/01_sign_in.png" width="230" alt="Sign In & Demo Mode" /> | <img src="docs/screenshots/02_home_dark.png" width="230" alt="Home Dashboard Dark" /> | <img src="docs/screenshots/03_pomodoro_active.png" width="230" alt="Active Pomodoro Timer" /> |

### Tasks, Customization, Light Theme & Onboarding

| Task Manager | Settings & Alarm Sound | Daylight Theme | Onboarding Flow |
| :---: | :---: | :---: | :---: |
| <img src="docs/screenshots/04_tasks.png" width="190" alt="Tasks Screen" /> | <img src="docs/screenshots/05_settings.png" width="190" alt="Settings Screen" /> | <img src="docs/screenshots/06_home_light.png" width="190" alt="Daylight Light Theme" /> | <img src="docs/screenshots/07_onboarding.png" width="190" alt="Onboarding Theme Step" /> |

---

## Key Features

- **Adaptive Pomodoro Timer**
  - Configurable Focus, Short Break, and Long Break cycles (`15 min` default long break).
  - Wall-clock target tracking (`WidgetsBindingObserver`) so the countdown stays accurate across backgrounding and screen locks.
  - Animated circular progress ring, pause blur overlay, and custom alarm sounds (`Bell`, `Chime`, `Digital`).
  - Task linking to automatically increment completed focus rounds on your active task.
- **Task Management & Daily Timeline**
  - Create, edit, color-tag, and swipe-to-delete tasks with expected Pomodoro round targets.
  - **Today's Flow** visual time-blocking timeline and 7-day focus session statistics.
- **Personalization & Themes**
  - 3 themes: **Midnight** (dark navy + indigo), **Daylight** (light), and **Neon Purple**.
  - 3-step animated onboarding flow (Profile preference, Theme preview, Study rhythm).
- **Dual Backend Architecture (Demo Mode + Live Supabase)**
  - **Built-in Interactive Demo Mode:** Runs out of the box with pre-populated tasks, session stats, live CRUD, audio previews, fast-forward phase simulation, and onboarding replay — zero backend setup required.
  - **Supabase Integration:** Clean repository abstractions wired to Supabase Auth (PKCE), PostgreSQL with Row-Level Security (`supabase/migrations/001_initial_schema.sql`), and Realtime subscriptions.

## Tech Stack

- **Framework:** Flutter (Dart 3.7+)
- **State Management & DI:** `flutter_riverpod`
- **Backend (optional live mode):** `supabase_flutter` (Auth, Postgres, Realtime)
- **UI & Animations:** Custom Glassmorphism (`BackdropFilter`), `flutter_animate`, `google_fonts`
- **Audio & Notifications:** `audioplayers`, `flutter_local_notifications`, `timezone`

## Quick Start (Instant Demo)

Clone and run directly without any API keys or backend setup:

```bash
flutter pub get
flutter run -d chrome   # or macos / android / ios
```

On the sign-in screen, click **Try Interactive Demo** to explore the full workspace immediately.

## Connecting a Live Supabase Backend (Optional)

1. Create a project in [Supabase](https://supabase.com) and run [`supabase/migrations/001_initial_schema.sql`](supabase/migrations/001_initial_schema.sql) in the SQL Editor.
2. Launch the app with `--dart-define`:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_SUPABASE_ANON_KEY
```

## Architecture

```text
lib/
├── app/                     # App root, navigation shell, themes, repository DI
├── core/                    # Config, unified auth user model, notifications & audio
└── features/
    ├── auth/                # Sign in, sign up, AuthRepository
    ├── demo/                # In-memory interactive demo repositories
    ├── home/                # Dashboard, stat cards, Today's Flow timeline
    ├── onboarding/          # 3-step animated onboarding
    ├── pomodoro/            # Timer state machine, settings, session history
    ├── profile/             # User profile & theme persistence
    ├── settings/            # Theme picker, Pomodoro config, alarm preview
    ├── splash/              # Animated splash screen
    └── tasks/               # Task CRUD, rounds tracking, color tagging
```

## Running Tests

```bash
flutter analyze
flutter test
```
