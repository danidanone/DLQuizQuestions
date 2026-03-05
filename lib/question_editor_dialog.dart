import 'package:flutter/material.dart';
import 'quiz_editor_screen.dart'; // Para el modelo Question

class QuestionEditorDialog extends StatefulWidget {
  final Question? question;

  const QuestionEditorDialog({super.key, this.question});

  @override
  State<QuestionEditorDialog> createState() => _QuestionEditorDialogState();
}

class _QuestionEditorDialogState extends State<QuestionEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  final _questionTextController = TextEditingController();
  final _pointsController = TextEditingController();

  String _selectedQuestionType = 'single_choice';
  List<TextEditingController> _optionControllers = [];
  Set<int> _correctAnswerIndices = {};
  bool _trueFalseCorrectAnswer = true;

  @override
  void initState() {
    super.initState();
    if (widget.question != null) {
      final q = widget.question!;
      _questionTextController.text = q.text;
      _pointsController.text = q.points.toString();
      _selectedQuestionType = q.type;
      _optionControllers = q.options.map((opt) => TextEditingController(text: opt)).toList();
      if (_selectedQuestionType == 'true_false') {
        _trueFalseCorrectAnswer = q.correctAnswers.first == 'Verdadero';
      } else {
        _correctAnswerIndices = q.correctAnswers.map((ans) => q.options.indexOf(ans)).where((i) => i != -1).toSet();
      }
    } else {
      _pointsController.text = '10';
      _optionControllers = [TextEditingController(), TextEditingController()];
    }
  }

  void _addOption() {
    setState(() {
      _optionControllers.add(TextEditingController());
    });
  }

  void _removeOption(int index) {
    setState(() {
      _optionControllers.removeAt(index);
      _correctAnswerIndices.remove(index);
    });
  }

  void _saveQuestion() {
    // Primero, validar el formulario
    if (!_formKey.currentState!.validate()) return;

    final text = _questionTextController.text.trim();
    final points = int.tryParse(_pointsController.text.trim()) ?? 0;
    List<String> options = [];
    List<String> correctAnswers = [];

    if (_selectedQuestionType == 'true_false') {
      options = ['Verdadero', 'Falso'];
      correctAnswers = [_trueFalseCorrectAnswer ? 'Verdadero' : 'Falso'];
    } else {
      options = _optionControllers.map((c) => c.text.trim()).toList();
      // Validar que las opciones no estén vacías
      if(options.any((opt) => opt.isEmpty)){
         ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Las opciones no pueden estar vacías.')),
        );
        return;
      }
      // Validar que se haya marcado una respuesta correcta
      if (_correctAnswerIndices.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Debes marcar al menos una respuesta correcta.')),
        );
        return;
      }
      correctAnswers = _correctAnswerIndices.map((i) => options[i]).toList();
    }

    final newQuestion = Question(
      id: widget.question?.id,
      text: text,
      type: _selectedQuestionType,
      options: options,
      correctAnswers: correctAnswers,
      points: points,
    );

    Navigator.of(context).pop(newQuestion);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.question == null ? 'Añadir Pregunta' : 'Editar Pregunta'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _questionTextController,
                decoration: const InputDecoration(labelText: 'Texto de la pregunta', border: OutlineInputBorder()),
                validator: (value) => (value?.trim().isEmpty ?? true) ? 'Este campo es obligatorio' : null,
              ),
              const SizedBox(height: 16),
              // SOLUCIÓN DEFINITIVA: Usar `initialValue` para el valor inicial.
              DropdownButtonFormField<String>(
                initialValue: _selectedQuestionType,
                decoration: const InputDecoration(labelText: 'Tipo de Pregunta', border: OutlineInputBorder()),
                items: const [
                  DropdownMenuItem(value: 'single_choice', child: Text('Opción Única')),
                  DropdownMenuItem(value: 'multiple_choice', child: Text('Opción Múltiple')),
                  DropdownMenuItem(value: 'true_false', child: Text('Verdadero / Falso')),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    _selectedQuestionType = value;
                    _correctAnswerIndices.clear();
                  });
                },
              ),
              const SizedBox(height: 16),
              if (_selectedQuestionType != 'true_false') ..._buildOptionsFields(),
              if (_selectedQuestionType == 'true_false') _buildTrueFalseSelector(),
              const SizedBox(height: 16),
              TextFormField(
                controller: _pointsController,
                decoration: const InputDecoration(labelText: 'Puntos', border: OutlineInputBorder()),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'Define los puntos';
                  if (int.tryParse(value.trim()) == null) return 'Debe ser un número entero';
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancelar')),
        ElevatedButton(onPressed: _saveQuestion, child: const Text('Guardar')),
      ],
    );
  }

  List<Widget> _buildOptionsFields() {
    return [
      const Text('Opciones de Respuesta', style: TextStyle(fontWeight: FontWeight.bold)),
      ...List.generate(_optionControllers.length, (i) {
        return Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _optionControllers[i],
                decoration: InputDecoration(labelText: 'Opción ${i + 1}'),
                validator: (value) => (value?.trim().isEmpty ?? true) ? 'Rellena esta opción' : null,
              ),
            ),
            if (_optionControllers.length > 2)
              IconButton(
                icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                onPressed: () => _removeOption(i),
              ),
          ],
        );
      }),
      if (_optionControllers.length < 6) // Limitar a 6 opciones
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Añadir opción'),
            onPressed: _addOption,
          ),
        ),
      const SizedBox(height: 8),
      _buildCorrectAnswerSelector(),
    ];
  }

  Widget _buildCorrectAnswerSelector() {
    // SOLUCIÓN DEFINITIVA: Usar ChoiceChips para selección única para evitar API obsoleta.
    if (_selectedQuestionType == 'single_choice') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 8.0, bottom: 4.0),
            child: Text('Marca la respuesta correcta:', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          Wrap(
            spacing: 8.0,
            children: List<Widget>.generate(_optionControllers.length, (i) {
              return ChoiceChip(
                label: Text('Opción ${i + 1}'),
                selected: _correctAnswerIndices.contains(i),
                onSelected: (bool selected) {
                  setState(() {
                    _correctAnswerIndices = selected ? {i} : {};
                  });
                },
              );
            }),
          ),
        ],
      );
    } else { // multiple_choice
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(padding: EdgeInsets.only(top: 8.0, bottom: 8.0), child: Text('Marca la(s) respuesta(s) correcta(s):', style: TextStyle(fontWeight: FontWeight.bold))),
          ...List.generate(_optionControllers.length, (i) {
            return CheckboxListTile(
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              title: Text('Opción ${i + 1}'),
              value: _correctAnswerIndices.contains(i),
              onChanged: (bool? value) {
                setState(() {
                  if (value == true) {
                    _correctAnswerIndices.add(i);
                  } else {
                    _correctAnswerIndices.remove(i);
                  }
                });
              },
            );
          }),
        ],
      );
    }
  }

  Widget _buildTrueFalseSelector() {
    // SOLUCIÓN DEFINITIVA: Usar ChoiceChips para verdadero/falso.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8.0),
          child: Text('Selecciona la respuesta correcta:', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
        Wrap(
          spacing: 8.0,
          children: [
            ChoiceChip(
              label: const Text('Verdadero'),
              selected: _trueFalseCorrectAnswer,
              onSelected: (bool selected) {
                if(selected) setState(() => _trueFalseCorrectAnswer = true);
              },
            ),
            ChoiceChip(
              label: const Text('Falso'),
              selected: !_trueFalseCorrectAnswer,
              onSelected: (bool selected) {
                 if(selected) setState(() => _trueFalseCorrectAnswer = false);
              },
            ),
          ],
        ),
      ],
    );
  }

  @override
  void dispose() {
    _questionTextController.dispose();
    _pointsController.dispose();
    for (var controller in _optionControllers) {
      controller.dispose();
    }
    super.dispose();
  }
}
