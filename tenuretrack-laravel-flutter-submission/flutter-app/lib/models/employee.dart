class Employee {
  final int id;
  final String employeeCode;
  final String fullName;
  final String email;
  final String department;
  final String roleTitle;
  final DateTime hireDate;
  final bool isActive;
  final double? apiYearsOfService;
  final String? apiTenureLabel;
  final bool? apiIsHighlightedGreen;

  const Employee({
    required this.id,
    required this.employeeCode,
    required this.fullName,
    required this.email,
    required this.department,
    required this.roleTitle,
    required this.hireDate,
    required this.isActive,
    this.apiYearsOfService,
    this.apiTenureLabel,
    this.apiIsHighlightedGreen,
  });

  /// Spec §2.2: Strictly more than 5 calendar years since hireDate.
  bool hasOverFiveYearsAt([DateTime? referenceDate]) {
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final hire = DateTime(hireDate.year, hireDate.month, hireDate.day);
    final fiveYearMark = DateTime(hire.year + 5, hire.month, hire.day);
    return fiveYearMark.isBefore(today);
  }

  /// Spec §2.2: Active employee who has completed > 5 years with the organization.
  bool get isHighlightedGreen =>
      apiIsHighlightedGreen ?? (isActive && hasOverFiveYearsAt());

  String get tenureLabel {
    if (apiTenureLabel != null && apiTenureLabel!.isNotEmpty) {
      return apiTenureLabel!;
    }
    final now = DateTime.now();
    int years = now.year - hireDate.year;
    int months = now.month - hireDate.month;
    if (now.day < hireDate.day) {
      months -= 1;
    }
    if (months < 0) {
      years -= 1;
      months += 12;
    }
    if (years <= 0) {
      return '${months.clamp(0, 11)} mos';
    }
    return months > 0 ? '$years yrs $months mos' : '$years yrs';
  }

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: (json['id'] as num).toInt(),
      employeeCode: json['employee_code'] as String,
      fullName: json['full_name'] as String,
      email: json['email'] as String,
      department: json['department'] as String,
      roleTitle: json['role_title'] as String,
      hireDate: DateTime.parse(json['hire_date'] as String),
      isActive: json['is_active'] as bool,
      apiYearsOfService: (json['years_of_service'] as num?)?.toDouble(),
      apiTenureLabel: json['tenure_label'] as String?,
      apiIsHighlightedGreen: json['is_highlighted_green'] as bool?,
    );
  }

  Map<String, dynamic> toPayload() {
    final month = hireDate.month.toString().padLeft(2, '0');
    final day = hireDate.day.toString().padLeft(2, '0');
    return {
      'employee_code': employeeCode,
      'full_name': fullName,
      'email': email,
      'department': department,
      'role_title': roleTitle,
      'hire_date': '${hireDate.year}-$month-$day',
      'is_active': isActive,
    };
  }
}
