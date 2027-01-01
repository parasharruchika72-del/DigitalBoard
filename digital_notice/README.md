# Digital Notice Board (Flutter + Serverpod)

A lightweight, full-stack Digital Notice Board built with **Flutter** and **Serverpod 4.2.0** (PostgreSQL).

## Project Structure

- `digital_notice_server/` — Serverpod backend, PostgreSQL models, migrations, and endpoints
- `digital_notice_client/` — Generated Serverpod Dart client
- `digital_notice_flutter/` — Responsive Flutter frontend

## Features

- **Authentication & Roles**: User registration, login, logout, profile editing, and role-based access control (`admin` and `user`) using salted SHA-256 password hashing and HMAC-SHA256 bearer tokens.
- **Admin Notice Management**: Create, edit, delete, publish/unpublish, and pin/unpin notices; set publishing date and optional expiry date; create categories.
- **User Experience**: Home dashboard (published count, pinned notices, recent announcements, categories), searchable & filterable All Notices screen, Notice Details screen, and Profile screen.

## Models

- `UserProfile` (`user_profile`)
- `Notice` (`notice`)
- `NoticeCategory` (`notice_category`)

## Default Seeded Credentials

On first startup, the server seeds 5 default categories (`General`, `Academic`, `Exams`, `Events`, `Urgent`) and a default admin account:

- **Email**: `admin@digitalboard.local`
- **Password**: `Admin@123`

## Running Locally on Windows

### 1. Apply Database Migrations

From `digital_notice_server/`:

```powershell
dart bin/main.dart --apply-migrations --role=maintenance
```

*(Serverpod 4.2.0 uses its embedded PostgreSQL database configured in `config/development.yaml`.)*

### 2. Start the Serverpod Backend

From `digital_notice_server/`:

```powershell
dart bin/main.dart
```

The API server runs on `http://localhost:8080/`.

### 3. Run the Flutter Frontend

From `digital_notice_flutter/`:

- **Web (Edge / Chrome)** — works out of the box on Windows:
  ```powershell
  flutter run -d edge
  ```
- **Windows Desktop** — requires Windows Developer Mode enabled (`start ms-settings:developers` for symlink support):
  ```powershell
  flutter run -d windows
  ```

### 4. Code Generation & Migrations

After modifying `.spy.yaml` models or endpoints in `digital_notice_server/`:

```powershell
serverpod generate
serverpod create-migration
```

## Verification

- Backend analysis: `dart analyze lib` in `digital_notice_server/`
- Frontend analysis: `flutter analyze lib` in `digital_notice_flutter/`
- Live E2E test (with server running on `localhost:8080`): `flutter test test/e2e_live_test.dart` in `digital_notice_flutter/`
