# Blueprint: Aplicación de Administración de Kahoot

## Visión General

Esta aplicación permite a un administrador crear, ver, editar y gestionar cuestionarios interactivos (tipo Kahoot). La aplicación se conecta a una base de datos Firebase (Firestore) para almacenar y recuperar todos los datos de los cuestionarios y las preguntas.

## Características Implementadas

*   **Versión 0.1:**
    *   **Conexión con Firebase:** Configuración inicial del proyecto Flutter para conectar con un proyecto de Firebase, incluyendo la generación del fichero `firebase_options.dart`.
    *   **Inicialización de Firebase:** El código de la aplicación inicializa Firebase al arrancar.
    *   **Lista de Cuestionarios (Lectura):** Una pantalla principal que muestra una lista de cuestionarios en tiempo real desde la colección `quizzes` en Firestore.
    *   **Creación de Cuestionarios (Básico):** Funcionalidad para crear un nuevo cuestionario con solo un título a través de una pantalla dedicada y guardarlo en Firestore.
    *   **Navegación Básica:** Navegación entre la lista de cuestionarios y la pantalla de creación.

## Plan de Desarrollo Actual (Versión 0.2)

**Objetivo:** Reestructurar la navegación y construir el editor de cuestionarios y preguntas, basándonos en la petición detallada del usuario.

### 1. Reestructuración de la Pantalla Principal

*   **Crear `main_menu_screen.dart`:** Se creará una nueva pantalla de inicio que servirá como menú principal.
*   **Diseño del Menú:** Esta pantalla tendrá dos botones grandes y claros:
    *   **"Crear Cuestionario"**
    *   **"Modificar Cuestionarios"**
*   **Actualizar `main.dart`:** Se modificará el `MaterialApp` para que `MainMenuScreen` sea la nueva `home` de la aplicación.

### 2. Flujo de Creación y Modificación

*   **Unificar Editor:** Se creará una única pantalla `quiz_editor_screen.dart` que servirá tanto para crear un cuestionario desde cero como para modificar uno existente. La pantalla recibirá un cuestionario existente como parámetro para modo edición, o `null` para modo creación.
*   **Navegación:**
    *   El botón "Crear Cuestionario" navegará a `QuizEditorScreen` en modo creación.
    *   El botón "Modificar Cuestionarios" navegará a `QuizListScreen` (la lista que ya tenemos).
    *   Desde `QuizListScreen`, al pulsar un cuestionario, se navegará a `QuizEditorScreen` en modo edición, pasándole los datos del cuestionario seleccionado.

### 3. Diseño del Editor de Cuestionarios (`QuizEditorScreen`)

*   **Campos del Cuestionario:**
    *   Un `TextField` para el título del cuestionario.
    *   (Futuro) Un `TextField` para la duración total o por pregunta.
*   **Lista de Preguntas:**
    *   Un `ListView` o `Column` que mostrará las preguntas ya añadidas al cuestionario.
    *   Cada elemento de la lista mostrará un resumen de la pregunta (ej: "Pregunta 1: ¿De qué color...? (Opción Múltiple)") y botones para **Editar** o **Eliminar** esa pregunta.
*   **Botón de Añadir Pregunta:** Un `FloatingActionButton` o `ElevatedButton` para abrir el editor de preguntas.

### 4. Editor de Preguntas (`question_editor_dialog`)

*   **Formulario (Dialog o Pantalla Nueva):** Al "Añadir" o "Editar" una pregunta, se abrirá un formulario con los siguientes campos:
    *   **Tipo de Pregunta:** Un `DropdownButton` para seleccionar el tipo: `Verdadero/Falso`, `Opción Única`, `Opción Múltiple`.
    *   **Texto de la Pregunta:** Un `TextField` para el enunciado.
    *   **Opciones de Respuesta:**
        *   Para `Opción Única` y `Opción Múltiple`, se generará dinámicamente una lista de `TextFields` para las posibles respuestas.
        *   Un botón para "Añadir opción".
    *   **Respuesta(s) Correcta(s):**
        *   `Radio` buttons para `Opción Única`.
        *   `Checkbox` para `Opción Múltiple`.
        *   Un `Switch` para `Verdadero/Falso`.
    *   **Puntos:** Un `TextField` que solo acepte números para la puntuación de la pregunta.
*   **Guardado:** Un botón "Guardar Pregunta" que añadirá/actualizará la pregunta en el estado local del editor del cuestionario.

### 5. Estructura de Datos en Firestore

Se adoptará una estructura de subcolecciones para almacenar las preguntas dentro de cada cuestionario.

```json
/quizzes/{quizId}  (Colección)
  {
    "title": "Cuestionario sobre Ciencia",
    "createdAt": "Timestamp",
    "creatorId": "user123"
  }

  /quizzes/{quizId}/questions/{questionId}  (Sub-colección)
  {
    "text": "¿Cuál es el símbolo químico del agua?",
    "type": "single_choice", // "true_false", "multiple_choice"
    "points": 10,
    "options": ["H2O", "O2", "CO2"],
    "correctAnswers": ["H2O"] // Array para consistencia
  }
```
