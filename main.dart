import 'package:flutter/material.dart';
import 'screens/auth_screen.dart';

void main() {
  runApp(const TarefasApp());
}

class TarefasApp extends StatelessWidget {
  const TarefasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calendário de Tarefas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5B21B6),
          primary: const Color(0xFF5B21B6),
          secondary: const Color(0xFFDB2777),
        ),
      ),
      home: const AuthScreen(),
    );
  }
}
