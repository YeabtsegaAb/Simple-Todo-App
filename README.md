# Plain Todo (Flutter)

A minimal two-screen to-do app built with Flutter.

## Features

- Home screen lists tasks, newest first.
- Add a task with a required title and optional description.
- Mark tasks complete or incomplete; completed titles are crossed out.
- Open a separate details screen by tapping a task.
- Light/dark theme toggle.
- Small list animation when a task's completion state changes.

## Packages

- `go_router` — navigation between the home and task details screens.
- `flutter_riverpod` — app theme and to-do list state management.

## Run locally (web / localhost)

1. Install the Flutter SDK and Google Chrome.
2. In this project folder, run:

   ```bash
   flutter pub get
   flutter run -d chrome
   ```

Flutter starts a local development server and opens the app in Chrome. The terminal prints the local URL (usually `http://localhost:<port>`). You can also run `flutter run -d web-server --web-port 8080` and open `http://localhost:8080` yourself.

If web support is not enabled, run `flutter config --enable-web`, then `flutter devices` to confirm that Chrome is available.

## State and storage

Tasks are held in Riverpod in-memory state. They reset when the app is restarted; persistent storage was intentionally left out to keep this assignment small.

## AI usage

AI assistance (ChatGPT) was used to help draft the initial app structure, Riverpod state logic, GoRouter routes, and this README. The implementation was kept intentionally small and reviewed as a learning example. I am responsible for understanding, testing, and explaining the submitted code.
