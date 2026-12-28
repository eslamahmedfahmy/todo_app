# todo_app

A Flutter to-do app that keeps three lists, new, done and archived, in a local SQLite database.

[![CI](https://github.com/eslamahmedfahmy/todo_app/actions/workflows/flutter.yml/badge.svg)](https://github.com/eslamahmedfahmy/todo_app/actions/workflows/flutter.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

<p>
  <img src="docs/screenshots/new_tasks.png" width="240" alt="New tasks">
</p>

_Screenshot from the app's own web build, see Verification below._

## Features

- Add a task with a title, a time and a date, using the Material time and date pickers.
- Three lists behind the bottom navigation: new tasks, done tasks and archived tasks.
- Mark a task done, move it to the archive, or delete it from the card.
- Swipe a task away to delete it.
- Tasks are stored in SQLite on the device, so the lists are still there after a restart.
- State handled with BLoC / Cubit.

## Tech stack

| Area | Technology |
| --- | --- |
| Framework | Flutter, Dart |
| State management | bloc, flutter_bloc (Cubit) |
| Storage | sqflite (SQLite) |
| UI | Material, intl (date formatting), conditional_builder_null_safety |

## Project structure

```
lib/
├── layout/            # HomeLayout: app bar, bottom navigation, add-task sheet
├── modules/           # new_tasks, done_tasks, archive_tasks screens
└── shared/
    ├── components/    # shared form field, buttons and the task card
    └── cubit/         # AppCubit: database access and app state
```

## Getting started

```bash
git clone https://github.com/eslamahmedfahmy/todo_app.git
cd todo_app
flutter pub get
flutter run
```

## Tests

```bash
flutter test
flutter analyze
```

One test opens a real SQLite database through `sqflite_common_ffi` and checks that a task title containing quotes is stored exactly as typed; it used to break the INSERT.

## Verification

- `flutter analyze`: no issues.
- `flutter test`: 1 of 1 passes.
- CI (`.github/workflows/flutter.yml`) runs analyze, test and a debug APK build on every push and pull request.
- The screenshot above is a real capture of the web build (`flutter build web --release`), served locally and opened in headless Chrome at 390x844. SQLite has no native web implementation, so the build used for the capture wired in `sqflite_common_ffi_web` (SQLite compiled to WebAssembly) and the tasks were inserted through the app's own database layer. Neither of those changes is in this repository.
- Not verified: iOS and desktop builds, and a run on a physical Android device. The Android build is checked by CI only.

## Author

**Eslam Fahmy** · [LinkedIn](https://www.linkedin.com/in/eslamfahmy1)

## License

[MIT](LICENSE)
