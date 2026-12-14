import 'package:flutter/material.dart';

import 'screens/lista_screen.dart';

void main() => runApp(const CrudEstudiantesApp());

class CrudEstudiantesApp extends StatelessWidget {
  const CrudEstudiantesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CRUD de estudiantes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF38BDF8),
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      home: const ListaScreen(),
    );
  }
}
