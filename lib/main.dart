import 'package:flutter/material.dart';

import 'screens/login_page.dart';

void main() {
  runApp(const LifeSaverApp());
}

class LifeSaverApp extends StatelessWidget {
  const LifeSaverApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LifeSaver',
      theme: ThemeData(primarySwatch: Colors.red, useMaterial3: true),
      home: const LoginPage(),
    );
  }
}
