import 'package:flutter/material.dart';
import 'styles.dart';
import 'screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(SteelGoApp());
}

class SteelGoApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SteelGo',
      debugShowCheckedModeBanner: false,
      theme: AppStyles.themeData,
      home: LoginScreen(),
    );
  }
}
