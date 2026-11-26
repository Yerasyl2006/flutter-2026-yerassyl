# Users — a Flutter REST client

Users is a directory for people who want to browse a sample contact list, filter it by city, and reopen previously loaded contacts offline.

| Contact list | Connection error |
|---|---|
| <img src="docs/list.png" alt="Users directory with two demo contacts" width="240"> | <img src="docs/error.png" alt="No connection message and Retry button" width="240"> |

## Run it

```sh
flutter pub get
flutter run --dart-define=USE_FAKES=true
flutter run --dart-define-from-file=env/prod.json
```

In the demo sign-in, enter an email and a password of at least eight characters. To create the local production configuration, save the following JSON as `env/prod.json`: `{"ENV":"prod","API_HOST":"jsonplaceholder.typicode.com"}`.

The local signed ARM64 APK from Practice 14 is version `1.0.1+2`. Attach the standalone ARM64 APK to tag `v1.0.1` with the release title **Users 1.0.1+2** when the repository is ready.

## Architecture

- `lib/features/` holds screens, state models and feature-specific data code.
- `lib/core/api/` handles HTTP timeouts and typed errors. The users repository builds request URLs with `Uri.https`.
- `UserRepository` lets the same `UsersModel` run against HTTP or a local fake.
- User settings use shared preferences, the demo token uses secure storage, and the directory cache is stored locally and scoped by API host.
- `test/` contains 16 tests across model parsing, HTTP error mapping, state and widgets in the Practice 14 source.

## Team

| Area | Owner | Reviewer |
|---|---|---|
| Directory, authentication and settings | To confirm | To confirm |
| Tests and Android release | To confirm | To confirm |

## Decisions

The application wires its dependencies in `lib/main.dart`, so the screen can use the same state model in online and offline demonstrations. The cache is scoped by host, so changing to a staging or unavailable endpoint keeps its data separate from production.
