import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tenure_track/models/employee.dart';
import 'package:tenure_track/widgets/employee_card.dart';

void main() {
  group('Employee green highlight business rule', () {
    test('highlights active employee with > 5 calendar years', () {
      final ref = DateTime(2026, 12, 18);
      final emp = Employee(
        id: 1,
        employeeCode: 'EMP-1001',
        fullName: 'Elena Rostova',
        email: 'elena@tenuretrack.io',
        department: 'Engineering',
        roleTitle: 'Principal Architect',
        hireDate: DateTime(2021, 12, 17), // 5 years + 1 day
        isActive: true,
      );

      expect(emp.hasOverFiveYearsAt(ref), isTrue);
    });

    test('does not highlight active employee at exact 5-year mark', () {
      final ref = DateTime(2026, 12, 18);
      final emp = Employee(
        id: 2,
        employeeCode: 'EMP-1002',
        fullName: 'Hannah Lindqvist',
        email: 'hannah@tenuretrack.io',
        department: 'People',
        roleTitle: 'People Lead',
        hireDate: DateTime(2021, 12, 18), // exactly 5 years
        isActive: true,
      );

      expect(emp.hasOverFiveYearsAt(ref), isFalse);
    });

    test('does not highlight inactive employee with > 5 years', () {
      final emp = Employee(
        id: 3,
        employeeCode: 'EMP-1004',
        fullName: 'David Kim',
        email: 'david@tenuretrack.io',
        department: 'Finance',
        roleTitle: 'Controller',
        hireDate: DateTime(2018, 1, 10),
        isActive: false,
      );

      expect(emp.isHighlightedGreen, isFalse);
    });
  });

  testWidgets('EmployeeCard renders green surface for qualifying employee',
      (WidgetTester tester) async {
    final activeVeteran = Employee(
      id: 10,
      employeeCode: 'EMP-1010',
      fullName: 'Tariq Al-Mansoor',
      email: 'tariq@tenuretrack.io',
      department: 'Finance',
      roleTitle: 'VP Treasury',
      hireDate: DateTime(2017, 6, 1),
      isActive: true,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EmployeeCard(employee: activeVeteran),
        ),
      ),
    );

    expect(find.text('Active · 5+ Years'), findsOneWidget);
    final container = tester.widget<Container>(
      find.byKey(const ValueKey('employee-card-10')),
    );
    final decoration = container.decoration as BoxDecoration;
    expect(decoration.color, const Color(0xFFECFDF5));
  });
}
