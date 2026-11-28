import 'package:flutter/material.dart';
import 'injection.dart';
import 'city_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupDependencies();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'City Info via API Ninjas',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.green),
      home: const CityPage(),
    );
  }
}