import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'question_editor_dialog.dart';

// Modelo local para manejar las preguntas en la UI
class Question {
  String? id;
  String text;
  String type;
  List<String> options;
  List<String> correctAnswers;
  int points;

  Question({
    this.id,
    required this.text,
    required this.type,
    required this.options,
    required this.correctAnswers,
    required this.points,
  });

  // Convertir un objeto Question a un Map para Firestore
  Map<String, dynamic> toMap() {
    return {
      'text': text,
      'type': type,
      'options': options,
      'correctAnswers': correctAnswers,
      'points': points,
    };
  }

  // Crear un objeto Question desde un DocumentSnapshot de Firestore
  factory Question.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Question(
      id: doc.id,
      text: data['text'] ?? '',
      type: data['type'] ?? 'single_choice',
      options: List<String>.from(data['options'] ?? []),
      correctAnswers: List<String>.from(data['correctAnswers'] ?? []),
      points: data['points'] ?? 0,
    );
  }
}

class QuizEditorScreen extends StatefulWidget {
  final DocumentSnapshot? quizDocument;

  const QuizEditorScreen({super.key, this.quizDocument});

  @override
  State<QuizEditorScreen> createState() => _QuizEditorScreenState();
}

class _QuizEditorScreenState extends State<QuizEditorScreen> {
  final _titleController = TextEditingController();
  final List<Question> _questions = [];
  bool _isLoading = false;

  bool get _isEditing => widget.quizDocument != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final data = widget.quizDocument!.data() as Map<String, dynamic>;
      _titleController.text = data['title'] ?? '';
      _loadQuestions();
    }
  }

  Future<void> _loadQuestions() async {
    if (!_isEditing) return;
    setState(() => _isLoading = true);
    try {
      final questionsSnapshot = await widget.quizDocument!.reference.collection('questions').get();
      final loadedQuestions = questionsSnapshot.docs.map((doc) => Question.fromSnapshot(doc)).toList();
      setState(() {
        _questions.clear();
        _questions.addAll(loadedQuestions);
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al cargar las preguntas: $e')));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _saveQuiz() async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('El título no puede estar vacío.')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final firestore = FirebaseFirestore.instance;
      DocumentReference quizRef;

      if (_isEditing) {
        quizRef = widget.quizDocument!.reference;
        await quizRef.update({'title': _titleController.text.trim()});
      } else {
        quizRef = await firestore.collection('quizzes').add({
          'title': _titleController.text.trim(),
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      final batch = firestore.batch();
      final oldQuestions = await quizRef.collection('questions').get();
      for (final doc in oldQuestions.docs) {
        batch.delete(doc.reference);
      }
      for (final question in _questions) {
        final newQuestionRef = quizRef.collection('questions').doc();
        batch.set(newQuestionRef, question.toMap());
      }

      await batch.commit();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cuestionario guardado con éxito.')));
      Navigator.of(context).pop();

    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al guardar el cuestionario: $e')));
    } finally {
      if (mounted) {
         setState(() => _isLoading = false);
      }
    }
  }

  void _addOrEditQuestion({Question? question, int? index}) async {
    final result = await showDialog<Question>(
      context: context,
      builder: (context) => QuestionEditorDialog(question: question),
    );

    if (result != null) {
      setState(() {
        if (index != null) {
          _questions[index] = result;
        } else {
          _questions.add(result);
        }
      });
    }
  }
  
  void _deleteQuestion(int index) {
    setState(() {
      _questions.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Cuestionario' : 'Crear Cuestionario'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _isLoading ? null : _saveQuiz, 
            tooltip: 'Guardar Cuestionario',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _titleController,
                    decoration: const InputDecoration(labelText: 'Título del Cuestionario', border: OutlineInputBorder()),
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                   Row(
                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                     children: [
                       const Text('Preguntas', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                       Text('Total: ${_questions.length}', style: const TextStyle(fontSize: 16, color: Colors.grey)),
                     ],
                   ),
                  const Divider(),
                  _questions.isEmpty
                      ? const Center(
                          child: Padding(padding: EdgeInsets.all(32.0), child: Text('Aún no hay preguntas. ¡Añade una!', style: TextStyle(color: Colors.grey), textAlign: TextAlign.center)),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _questions.length,
                          itemBuilder: (context, index) {
                            final question = _questions[index];
                            return Card(
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              child: ListTile(
                                leading: CircleAvatar(child: Text('${index + 1}')),
                                title: Text(question.text, maxLines: 2, overflow: TextOverflow.ellipsis),
                                subtitle: Text('Tipo: ${question.type}, Puntos: ${question.points}'),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _addOrEditQuestion(question: question, index: index)),
                                    IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteQuestion(index)),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addOrEditQuestion(),
        label: const Text('Añadir Pregunta'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}
