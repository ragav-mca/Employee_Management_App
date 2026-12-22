import 'package:flutter/material.dart';
import '../models/employee.dart';
import '../services/employee_api_service.dart';
import '../widgets/employee_card.dart';
import '../widgets/employee_form_sheet.dart';

enum DirectoryFilter { all, highlighted, active, inactive }

class EmployeeDirectoryScreen extends StatefulWidget {
  final EmployeeApiService apiService;

  const EmployeeDirectoryScreen({
    super.key,
    required this.apiService,
  });

  @override
  State<EmployeeDirectoryScreen> createState() =>
      _EmployeeDirectoryScreenState();
}

class _EmployeeDirectoryScreenState extends State<EmployeeDirectoryScreen> {
  List<Employee> _employees = [];
  bool _loading = true;
  String? _error;
  String _search = '';
  DirectoryFilter _filter = DirectoryFilter.all;

  @override
  void initState() {
    super.initState();
    _loadEmployees();
  }

  Future<void> _loadEmployees() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await widget.apiService.fetchEmployees();
      if (mounted) {
        setState(() {
          _employees = list;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  List<Employee> get _filteredEmployees {
    return _employees.where((e) {
      final q = _search.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          e.fullName.toLowerCase().contains(q) ||
          e.employeeCode.toLowerCase().contains(q) ||
          e.department.toLowerCase().contains(q) ||
          e.roleTitle.toLowerCase().contains(q);

      if (!matchesQuery) return false;

      switch (_filter) {
        case DirectoryFilter.all:
          return true;
        case DirectoryFilter.highlighted:
          return e.isHighlightedGreen;
        case DirectoryFilter.active:
          return e.isActive;
        case DirectoryFilter.inactive:
          return !e.isActive;
      }
    }).toList();
  }

  Future<void> _toggleActive(Employee employee) async {
    await widget.apiService.updateEmployee(employee.id, {
      'is_active': !employee.isActive,
    });
    await _loadEmployees();
  }

  void _openForm([Employee? existing]) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => EmployeeFormSheet(
        existing: existing,
        onSubmit: (draft) async {
          if (existing == null) {
            await widget.apiService.createEmployee(draft);
          } else {
            await widget.apiService.updateEmployee(existing.id, draft.toPayload());
          }
          await _loadEmployees();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final highlightedCount =
        _employees.where((e) => e.isHighlightedGreen).length;
    final activeCount = _employees.where((e) => e.isActive).length;
    final visible = _filteredEmployees;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Employee Directory',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        actions: [
          IconButton(
            onPressed: _loadEmployees,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh directory',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add Employee'),
      ),
      body: Column(
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_employees.length} Total · $activeCount Active · $highlightedCount Active > 5 Years (Highlighted Green)',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF475569),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search by name, code, role, or department',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onChanged: (v) => setState(() => _search = v),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterTab(
                        label: 'All',
                        selected: _filter == DirectoryFilter.all,
                        onTap: () =>
                            setState(() => _filter = DirectoryFilter.all),
                      ),
                      const SizedBox(width: 8),
                      _FilterTab(
                        label: 'Active > 5 Yrs',
                        selected: _filter == DirectoryFilter.highlighted,
                        onTap: () => setState(
                            () => _filter = DirectoryFilter.highlighted),
                      ),
                      const SizedBox(width: 8),
                      _FilterTab(
                        label: 'Active',
                        selected: _filter == DirectoryFilter.active,
                        onTap: () =>
                            setState(() => _filter = DirectoryFilter.active),
                      ),
                      const SizedBox(width: 8),
                      _FilterTab(
                        label: 'Inactive',
                        selected: _filter == DirectoryFilter.inactive,
                        onTap: () =>
                            setState(() => _filter = DirectoryFilter.inactive),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),
          Expanded(
            child: _buildBody(visible),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(List<Employee> visible) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFFDC2626)),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _loadEmployees,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }
    if (visible.isEmpty) {
      return const Center(
        child: Text('No employees match the current filter.'),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadEmployees,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        itemCount: visible.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final employee = visible[index];
          return EmployeeCard(
            employee: employee,
            onToggleActive: () => _toggleActive(employee),
            onEdit: () => _openForm(employee),
          );
        },
      ),
    );
  }
}

class _FilterTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}
