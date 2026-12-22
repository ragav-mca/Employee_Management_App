import 'package:flutter/material.dart';
import 'screens/employee_directory_screen.dart';
import 'services/employee_api_service.dart';

void main() {
  runApp(TenureTrackApp(apiService: EmployeeApiService()));
}

class TenureTrackApp extends StatelessWidget {
  final EmployeeApiService apiService;

  const TenureTrackApp({
    super.key,
    required this.apiService,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TenureTrack — Employee Directory',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF16A34A),
          brightness: Brightness.light,
        ),
      ),
      home: EmployeeDirectoryScreen(apiService: apiService),
    );
  }
}
