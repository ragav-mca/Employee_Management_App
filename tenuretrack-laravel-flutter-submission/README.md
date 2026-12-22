# TenureTrack — Employee Management (Laravel + Flutter)

A specification-driven full-stack Employee Management application built with **PHP / Laravel 12** (backend), **Flutter 3** (frontend), and **SQLite / MySQL**.

Employees who are **active** and have completed **more than 5 years** with the organization are automatically highlighted in **green** across both the API payload (`is_highlighted_green`) and the Flutter UI.

---

## Repository Structure

```text
.
├── SPEC.md                          # Functional & technical specification
├── README.md                        # Setup and run instructions
├── laravel-backend/                 # PHP / Laravel 12 REST API
│   ├── composer.json
│   ├── routes/api.php
│   ├── app/
│   │   ├── Http/Controllers/Api/EmployeeController.php
│   │   ├── Http/Requests/StoreEmployeeRequest.php
│   │   ├── Http/Requests/UpdateEmployeeRequest.php
│   │   ├── Http/Resources/EmployeeResource.php
│   │   └── Models/Employee.php
│   ├── database/
│   │   ├── factories/EmployeeFactory.php
│   │   ├── migrations/2026_01_01_000001_create_employees_table.php
│   │   └── seeders/EmployeeSeeder.php
│   └── tests/Feature/EmployeeApiTest.php
└── flutter-app/                     # Flutter Material 3 client
    ├── pubspec.yaml
    ├── lib/
    │   ├── main.dart
    │   ├── models/employee.dart
    │   ├── services/employee_api_service.dart
    │   ├── screens/employee_directory_screen.dart
    │   └── widgets/
    │       ├── employee_card.dart
    │       └── employee_form_sheet.dart
    └── test/employee_test.dart
```

---

## Quick Start

### 1. Run the Laravel Backend

Prerequisites: PHP 8.2+, Composer, and SQLite (or MySQL).

```bash
cd laravel-backend

# Install dependencies (or copy these files into a fresh `laravel new` project)
composer install
cp .env.example .env
php artisan key:generate

# Create SQLite database file (for zero-config local setup)
touch database/database.sqlite
# Ensure .env has: DB_CONNECTION=sqlite

# Run migrations and seed sample employees (includes <5 yrs, >5 yrs active, >5 yrs inactive)
php artisan migrate --seed

# Run automated feature tests
php artisan test

# Start the API server on port 8000
php artisan serve --port=8000
```

Verify the API endpoint:
```bash
curl http://127.0.0.1:8000/api/employees
```

---

### 2. Run the Flutter Frontend

Prerequisites: Flutter SDK 3.22+ and Dart 3.4+.

```bash
cd flutter-app

# Fetch packages
flutter pub get

# Run unit & widget tests
flutter test

# Run on Android Emulator (uses 10.0.2.2 to reach host localhost:8000)
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api

# Run on iOS Simulator, macOS, or Web
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000/api
```

---

## Key Design Decisions

1. **Single Source of Truth for Tenure (`SPEC.md §2.2`)**: Both the Laravel `Employee` Eloquent model and the Flutter `Employee` Dart model enforce the exact rule: `is_active && hire_date + 5 years < today`.
2. **Accessible Green Highlighting**: Qualifying employees (`Active` + `> 5 years`) receive a green surface highlight (`#ECFDF5` background, `#16A34A` border) **and** an explicit `"Active · 5+ Years"` label so status is never conveyed by color alone.
3. **Zero-Config Database**: Defaults to SQLite for instant local evaluation while remaining 100% compatible with MySQL or PostgreSQL via Laravel's `.env` configuration.
