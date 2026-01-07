import 'package:flutter/material.dart';
import 'ui/screens/appScreens.dart';
import 'database/sample_data.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initialize the database and seed sample data only if empty.
  await SampleData.initializeApp();
  runApp(const SaveLuyApp());
}

class SaveLuyApp extends StatelessWidget {
  const SaveLuyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SaveLuy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF81C784),
          primary: const Color(0xFF81C784),
        ),
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
      ),
      // Root tab scaffold connects Home, Analysis, and Settings
      home: const AppScreens(),
    );
  }
}
