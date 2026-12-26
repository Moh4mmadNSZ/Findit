# FindIt

**FindIt** is a Flutter lost-and-found application for university communities. Students and staff can report items they have lost or found, search existing reports, inspect details, and mark an item as recovered once it has been handed over.

> University project — built with Flutter and Dart, persisted locally with SQLite.

## Problem & Goals

Campus communities lose everyday belongings (wallets, ID cards, keys, phones, umbrellas…) and there is often no single, simple place to report or look for them. FindIt aims to:

- Give every lost/found item a clear, searchable report.
- Keep the barrier to reporting as low as possible (a few fields, optional photo).
- Work offline on the device — no server, no account required.
- Present a polished, bilingual (Persian/English) interface with correct RTL and LTR layouts.

## Features

- **Browse reports** with live search over title and description.
- **Filters** for report type (Lost / Found), category, and status (Active / Recovered) that combine with each other and with search.
- **Create / edit reports**: title, type, category, description, location, relevant date, optional photo — with meaningful validation (required fields, length limits, no future dates).
- **Report details** screen with all metadata, timestamps, photo, and actions.
- **Manage reports** stored on the device: edit, delete (with confirmation), and mark as recovered.
- **Local persistence** via SQLite — data survives app restarts.
- **Persian and English** UI with a persisted language switcher, RTL/LTR support, and the Vazirmatn font (SIL OFL 1.1).
- **Light and dark themes** with a Material 3 design driven by a teal brand color.

## Screenshots

_Screenshot gallery pending — real captures will be added here once available._

## Technology Stack

| Concern | Choice |
| --- | --- |
| Framework | Flutter 3.50 (Dart 3.14) |
| State management | Plain `StatefulWidget` + `setState` (no extra libraries) |
| Local database | SQLite via `sqflite` (Android) and `sqflite_common_ffi` (Linux desktop & tests) |
| Preferences | `shared_preferences` (language, theme mode) |
| Photos | `image_picker` (files copied into an app-managed directory; only the path is stored in SQLite) |
| Localization | `flutter_localizations` + `intl` (ARB files, generated `AppLocalizations`) |

## Architecture

The app is intentionally small and layered so every file has an obvious responsibility:

```
lib/
├── main.dart                     # Startup: settings → database → runApp
└── src/
    ├── app.dart                  # MaterialApp: localization, themes, home screen
    ├── models/
    │   ├── lost_item.dart        # Domain model + enums (ReportType, ItemCategory, ItemStatus)
    │   └── report_validator.dart # Pure validation rules (unit-testable)
    ├── data/
    │   ├── database_helper.dart  # SQLite file location, schema v2, migration, indexes
    │   └── report_repository.dart# All CRUD + combined search/filter queries (parameterized SQL)
    ├── services/
    │   ├── settings_service.dart # Persisted language & theme preferences
    │   └── image_storage.dart    # Optional photo picking and app-managed file storage
    ├── l10n/                     # app_en.arb / app_fa.arb translation sources
    ├── generated/                # Generated AppLocalizations (committed for reproducibility)
    └── ui/
        ├── theme.dart            # Colors, typography, light/dark Material 3 themes
        ├── formatting.dart       # Locale-aware date formatting
        ├── navigation.dart       # Central route helpers
        ├── widgets/              # AppLogo, ReportCard, EmptyState
        └── screens/              # Home (browse), Manage reports, Details, Create/Edit form
```

**Data flow:** a UI action → `ReportRepository` method → parameterized SQL → SQLite. Screens re-query the repository after every change, so the UI always reflects the database. Screens never write SQL themselves.

## Repository Structure

- `lib/` — application source (see tree above)
- `test/` — unit tests (model, validation), database tests (CRUD, migration), widget tests (form validation, home screen search/filters)
- `assets/fonts/` — bundled Vazirmatn font (SIL OFL 1.1, license included)
- `l10n.yaml` — localization generation config

## Prerequisites

- Flutter SDK 3.50 or newer (Dart 3.14+)
- For Android: an Android SDK (Android Studio or `flutter config --android-sdk`)
- For Linux desktop: a C/C++ toolchain (clang/gcc), CMake ≥ 4, Ninja, and GTK development headers

Check your setup with:

```bash
flutter doctor -v
```

## Installation & Running

```bash
git clone https://github.com/Moh4mmadNSZ/Findit.git
cd Findit
flutter pub get
flutter gen-l10n        # regenerate localization classes (already committed)
```

Run on an Android device/emulator:

```bash
flutter run
```

Run on Linux desktop:

```bash
flutter run -d linux
```

## Database & Persistence

- Reports are stored in a local SQLite database (`findit.db`) inside the application support directory — private to the app and never reset by sample data.
- The schema is versioned (currently **v2**). Upgrading from v1 adds the `status` and `updated_at` columns in place, preserving existing rows (covered by a migration test).
- All queries are parameterized; indexes exist on `type`, `status`, and `category`.
- Optional photos are copied into `<app support>/images/`; only the file path is stored in the database.

**Important limitation:** SQLite is local to the device. FindIt does **not** synchronize reports between students or devices, has no server, no real-time updates, and cannot verify that an item was actually returned to its owner. "Mark as recovered" only records the reporter's claim.

## Localization & Platforms

- **Languages:** Persian (fa) and English (en), switchable in the app bar; the choice persists across restarts. Persian renders RTL with the bundled Vazirmatn font; English renders LTR.
- **Platforms:** Android (primary) and Linux desktop (secondary). Both are configured in the project. The SQLite layer automatically uses `sqflite_common_ffi` on desktop.

## Testing

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter test --coverage   # optional
```

Tests use isolated temporary databases (FFI-backed) and never touch the real application data. Coverage includes model serialization, validation rules, search/filter logic, repository CRUD, schema migration, and widget-level form validation and home-screen filtering.

## Known Limitations

- No authentication or user accounts (version 1): "My reports" means "reports stored on this device".
- No network synchronization between devices.
- No verified ownership or hand-over workflow.
- Image picking depends on platform support; on platforms without a picker the app degrades gracefully (photos are optional everywhere).

## Development

Small, meaningful commits are preferred. Before sending changes, run the three commands under **Testing** and keep new user-facing strings in `lib/src/l10n/*.arb` rather than hardcoding them in widgets.

## Acknowledgments

With sincere gratitude to **استاد حمید حق‌شناس** for the educational guidance and for the motivation to build a practical, real-world application during the course.

---

_This project was developed as a university assignment. No license has been deliberately selected yet; all rights remain with the author._
