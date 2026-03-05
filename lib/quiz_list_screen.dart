import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'quiz_editor_screen.dart'; // Importar la pantalla de edición

class QuizListScreen extends StatefulWidget {
  const QuizListScreen({super.key});

  @override
  State<QuizListScreen> createState() => _QuizListScreenState();
}

class _QuizListScreenState extends State<QuizListScreen> {
  Future<void> _addMathQuiz() async {
    // 1. Crear el documento del cuestionario
    final newQuiz = await FirebaseFirestore.instance.collection('quizzes').add({
      'title': 'Mates Fáciles',
      'createdAt': FieldValue.serverTimestamp(),
    });

    // 2. Añadir la primera pregunta (opción múltiple)
    await newQuiz.collection('questions').add({
      'text': '1 + 1',
      'type': 'multiple_choice',
      'options': ['1', '2', '3', '4'],
      'correctAnswer': '2',
    });

    // 3. Añadir la segunda pregunta (verdadero/falso)
    await newQuiz.collection('questions').add({
      'text': '2 + 2 = 5',
      'type': 'true_false',
      'correctAnswer': false,
    });

    if (!mounted) return; // Comprobar si el widget sigue montado

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Cuestionario "Mates Fáciles" creado.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cuestionarios'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('quizzes').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('No hay cuestionarios. ¡Crea uno desde el menú principal!'),
            );
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Error al cargar los datos'));
          }

          final quizzes = snapshot.data!.docs;

          return ListView.builder(
            itemCount: quizzes.length,
            itemBuilder: (context, index) {
              final quizDocument = quizzes[index];
              final quizTitle = (quizDocument.data() as Map<String, dynamic>)['title'] ?? 'Cuestionario sin título';

              return ListTile(
                title: Text(quizTitle),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  // Navegar a la pantalla de edición, pasando el documento del cuestionario
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => QuizEditorScreen(quizDocument: quizDocument),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
