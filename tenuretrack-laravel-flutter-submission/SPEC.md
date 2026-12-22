# TenureTrack — Employee Management System Specification

## 1. Purpose & Scope
TenureTrack is a specification-driven, full-stack Employee Management application designed with a **PHP / Laravel 12 REST API** backend, a **Flutter (Material 3)** cross-platform frontend, and a **SQLite / MySQL** relational database.

The core business requirement is displaying all employees in the organization and **highlighting in green** every employee who satisfies **both** conditions:
1. Currently **active** (`is_active === true`)
2. Has completed **more than 5 years** with the organization (`hire_date` is strictly more than 5 calendar years before the current date).

---

## 2. Domain Model & Business Rules

### 2.1 `Employee` Entity
| Field | Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `id` | `BIGINT / INTEGER` | Primary Key, Auto-Increment | Unique employee identifier |
| `employee_code` | `VARCHAR(20)` | Unique, Not Null | Human-readable staff ID (e.g. `EMP-1001`) |
| `full_name` | `VARCHAR(120)` | Not Null | Employee full legal/display name |
| `email` | `VARCHAR(160)` | Unique, Not Null, Email | Work email address |
| `department` | `VARCHAR(80)` | Not Null | Organizational unit (Engineering, Operations, Design, Finance, People) |
| `role_title` | `VARCHAR(100)` | Not Null | Job title |
| `hire_date` | `DATE` | Not Null, `<= today` | Date employee joined the organization (`YYYY-MM-DD`) |
| `is_active` | `BOOLEAN` | Not Null, Default `true` | Active employment flag |
| `created_at` | `TIMESTAMP` | Nullable | Record creation timestamp |
| `updated_at` | `TIMESTAMP` | Nullable | Record update timestamp |

### 2.2 Tenure & Green Highlight Rule (Normative)
Let `today` be the current calendar date (`YYYY-MM-DD`) and `fiveYearsAgo = today.minusYears(5)` (using calendar year arithmetic so leap years are handled accurately).

An employee has completed **more than 5 years** if and only if:
```
hire_date < fiveYearsAgo
```
(Equivalently, `Carbon::parse($hireDate)->diffInDays($today)` after 5 full calendar years have elapsed, i.e., `Carbon::parse($hireDate)->addYears(5)->isPast()` while excluding exact 5-year anniversary day `hire_date == fiveYearsAgo` unless strictly past).

Using Laravel Carbon:
```php
public function getHasOverFiveYearsAttribute(): bool
{
    return $this->hire_date->copy()->addYears(5)->lt(now()->startOfDay());
}

public function getIsHighlightedGreenAttribute(): bool
{
    return (bool) $this->is_active && $this->has_over_five_years;
}
```
And in Dart (Flutter client verification & offline fallback):
```dart
bool get hasOverFiveYears {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final fiveYearMark = DateTime(hireDate.year + 5, hireDate.month, hireDate.day);
  return fiveYearMark.isBefore(today);
}

bool get isHighlightedGreen => isActive && hasOverFiveYears;
```

### 2.3 Boundary Cases
- **Active, 5 years + 1 day** -> `isHighlightedGreen = true` (Highlighted Green)
- **Active, exactly 5.00 years today** -> `isHighlightedGreen = false` (Not strictly *more than* 5 years)
- **Inactive, 8 years** -> `isHighlightedGreen = false` (Must be active)
- **Active, 3 years** -> `isHighlightedGreen = false`

---

## 3. REST API Contract (Laravel `/api/v1` or `/api`)

### `GET /api/employees`
Returns all employees ordered by `hire_date ASC` (longest tenure first) or optional query filters:
- Query params: `?status=all|active|inactive|highlighted`, `?search=<term>`, `?department=<name>`
- Response (`200 OK`):
```json
{
  "data": [
    {
      "id": 1,
      "employee_code": "EMP-1001",
      "full_name": "Elena Rostova",
      "email": "elena.rostova@acme.io",
      "department": "Engineering",
      "role_title": "Principal Systems Architect",
      "hire_date": "2018-04-12",
      "is_active": true,
      "years_of_service": 8.68,
      "tenure_label": "8 yrs 8 mos",
      "has_over_five_years": true,
      "is_highlighted_green": true
    }
  ],
  "meta": {
    "total": 10,
    "active_count": 8,
    "highlighted_green_count": 4
  }
}
```

### `POST /api/employees`
Validates payload via `StoreEmployeeRequest`, creates record, returns `201 Created` with `EmployeeResource`.

### `GET /api/employees/{id}`
Returns single `EmployeeResource` (`200 OK`) or `404 Not Found`.

### `PUT / PATCH /api/employees/{id}`
Validates payload via `UpdateEmployeeRequest`, updates employee (e.g. toggling `is_active` or editing `hire_date`), returns `200 OK` with updated `EmployeeResource`.

### `DELETE /api/employees/{id}`
Deletes record, returns `204 No Content`.

---

## 4. Flutter UI Specification

### 4.1 Directory View (`EmployeeDirectoryScreen`)
- **Top AppBar**: Title `"Employee Directory"`, refresh action, and summary strip showing Total / Active / 5+ Yr Active counts.
- **Filter Chips / Segmented Bar**: `All`, `Active > 5 Yrs`, `Active <= 5 Yrs`, `Inactive` + live search bar.
- **Employee Cards**:
  - When `employee.isHighlightedGreen == true`:
    - Surface background: `#ECFDF5` (light emerald green)
    - Border: `1.5px solid #16A34A` (emerald-600)
    - Text badge: `"Active · 5+ Years"` in `#14532D` on `#BBF7D0`
  - When `employee.isHighlightedGreen == false`:
    - Surface background: `#FFFFFF` (or `#F8FAFC` if inactive)
    - Border: `1px solid #E2E8F0`
    - Text badge: `"Active"` or `"Inactive"` (never signaling state by color alone)
- **Create / Edit Bottom Sheet**: Allows adding a new employee or toggling active status and immediately reflecting the green highlight recalculation.

---

## 5. Verification Plan
1. **Laravel Feature Tests (`EmployeeApiTest`)**:
   - Lists all employees and verifies `is_highlighted_green` is `true` ONLY when `is_active === true` and `hire_date` is strictly more than 5 years ago.
   - Verifies boundary condition (exact 5-year anniversary returns `false`; 5 years + 1 day returns `true`).
   - Verifies inactive employees with > 5 years tenure return `is_highlighted_green === false`.
   - Verifies CRUD validation (`422` on future `hire_date` or duplicate `email`).
2. **Flutter Unit & Widget Tests (`employee_test.dart`)**:
   - Verifies `Employee.isHighlightedGreen` domain logic across all 4 matrix states.
   - Verifies `EmployeeCard` renders green highlight container color (`Color(0xFFECFDF5)`) and `"Active · 5+ Years"` label for qualifying employees, and standard surface for others.
