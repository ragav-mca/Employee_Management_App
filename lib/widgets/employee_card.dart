import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/employee.dart';

class EmployeeCard extends StatelessWidget {
  final Employee employee;
  final VoidCallback? onToggleActive;
  final VoidCallback? onEdit;

  const EmployeeCard({
    super.key,
    required this.employee,
    this.onToggleActive,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final isHighlighted = employee.isHighlightedGreen;
    final formattedDate = DateFormat('MMM d, y').format(employee.hireDate);

    // Spec §4.1: Green surface + border when active AND > 5 years tenure.
    final backgroundColor = isHighlighted
        ? const Color(0xFFECFDF5)
        : (employee.isActive ? Colors.white : const Color(0xFFF8FAFC));
    final borderColor = isHighlighted
        ? const Color(0xFF16A34A)
        : const Color(0xFFE2E8F0);
    final borderWidth = isHighlighted ? 1.5 : 1.0;

    return Container(
      key: ValueKey('employee-card-${employee.id}'),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: borderWidth),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      employee.fullName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${employee.roleTitle} · ${employee.department}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _StatusLabel(
                isActive: employee.isActive,
                isHighlightedGreen: isHighlighted,
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${employee.employeeCode} · Joined $formattedDate (${employee.tenureLabel})',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isHighlighted ? FontWeight.w600 : FontWeight.w400,
                    color: isHighlighted
                        ? const Color(0xFF14532D)
                        : const Color(0xFF64748B),
                  ),
                ),
              ),
              if (onToggleActive != null)
                TextButton(
                  onPressed: onToggleActive,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    foregroundColor: const Color(0xFF0F172A),
                  ),
                  child: Text(employee.isActive ? 'Deactivate' : 'Activate'),
                ),
              if (onEdit != null)
                IconButton(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  tooltip: 'Edit employee',
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusLabel extends StatelessWidget {
  final bool isActive;
  final bool isHighlightedGreen;

  const _StatusLabel({
    required this.isActive,
    required this.isHighlightedGreen,
  });

  @override
  Widget build(BuildContext context) {
    final String text;
    final Color bg;
    final Color fg;

    if (isHighlightedGreen) {
      text = 'Active · 5+ Years';
      bg = const Color(0xFFBBF7D0);
      fg = const Color(0xFF14532D);
    } else if (isActive) {
      text = 'Active';
      bg = const Color(0xFFF1F5F9);
      fg = const Color(0xFF334155);
    } else {
      text = 'Inactive';
      bg = const Color(0xFFF1F5F9);
      fg = const Color(0xFF64748B);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}
