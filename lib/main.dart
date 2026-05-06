import 'package:flutter/material.dart';
import 'home_screen.dart';

void main() {
  runApp(const DebtLedgerApp());
}

class DebtLedgerApp extends StatelessWidget {
  const DebtLedgerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DebtLedger',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1A237E),
          primary: const Color(0xFF1A237E),
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}