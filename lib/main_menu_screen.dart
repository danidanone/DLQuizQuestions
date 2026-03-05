import 'package:flutter/material.dart';
import 'quiz_list_screen.dart';
import 'quiz_editor_screen.dart'; // Importar el editor

class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel de Administrador'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            ElevatedButton.icon(
              icon: const Icon(Icons.add_circle_outline),
              label: const Text('Crear Cuestionario'),
              style: ElevatedButton.styleFrom(
                textStyle: const TextStyle(fontSize: 20),
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              ),
              onPressed: () {
                // Navegar a la pantalla de creación/edición en modo 'crear'
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const QuizEditorScreen()), // No se pasa documento, es para crear
                );
              },
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              icon: const Icon(Icons.edit_note),
              label: const Text('Modificar Cuestionarios'),
              style: ElevatedButton.styleFrom(
                textStyle: const TextStyle(fontSize: 20),
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
              ),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const QuizListScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
