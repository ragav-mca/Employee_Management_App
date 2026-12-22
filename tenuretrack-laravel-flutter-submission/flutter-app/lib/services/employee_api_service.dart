import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/employee.dart';

class EmployeeApiException implements Exception {
  final String message;
  final int? statusCode;

  EmployeeApiException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

class EmployeeApiService {
  final String baseUrl;
  final http.Client _client;

  EmployeeApiService({
    String? baseUrl,
    http.Client? client,
  })  : baseUrl = baseUrl ??
            const String.fromEnvironment(
              'API_BASE_URL',
              defaultValue: 'http://10.0.2.2:8000/api',
            ),
        _client = client ?? http.Client();

  Map<String, String> get _headers => const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  Future<List<Employee>> fetchEmployees({
    String? search,
    String? status,
  }) async {
    final queryParams = <String, String>{};
    if (search != null && search.trim().isNotEmpty) {
      queryParams['search'] = search.trim();
    }
    if (status != null && status != 'all') {
      queryParams['status'] = status;
    }

    final uri = Uri.parse('$baseUrl/employees')
        .replace(queryParameters: queryParams.isEmpty ? null : queryParams);

    final response = await _client.get(uri, headers: _headers);
    if (response.statusCode != 200) {
      throw EmployeeApiException(
        'Failed to load employees (${response.statusCode})',
        response.statusCode,
      );
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final list = decoded['data'] as List<dynamic>;
    return list
        .map((item) => Employee.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Employee> createEmployee(Employee draft) async {
    final uri = Uri.parse('$baseUrl/employees');
    final response = await _client.post(
      uri,
      headers: _headers,
      body: jsonEncode(draft.toPayload()),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw EmployeeApiException(
        _extractError(response.body, 'Unable to create employee'),
        response.statusCode,
      );
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return Employee.fromJson(decoded['data'] as Map<String, dynamic>);
  }

  Future<Employee> updateEmployee(int id, Map<String, dynamic> patch) async {
    final uri = Uri.parse('$baseUrl/employees/$id');
    final response = await _client.patch(
      uri,
      headers: _headers,
      body: jsonEncode(patch),
    );

    if (response.statusCode != 200) {
      throw EmployeeApiException(
        _extractError(response.body, 'Unable to update employee'),
        response.statusCode,
      );
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    return Employee.fromJson(decoded['data'] as Map<String, dynamic>);
  }

  Future<void> deleteEmployee(int id) async {
    final uri = Uri.parse('$baseUrl/employees/$id');
    final response = await _client.delete(uri, headers: _headers);
    if (response.statusCode != 204 && response.statusCode != 200) {
      throw EmployeeApiException(
        'Unable to delete employee (${response.statusCode})',
        response.statusCode,
      );
    }
  }

  String _extractError(String body, String fallback) {
    try {
      final json = jsonDecode(body) as Map<String, dynamic>;
      if (json['message'] is String) return json['message'] as String;
    } catch (_) {}
    return fallback;
  }
}
