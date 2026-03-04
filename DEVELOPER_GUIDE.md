# 🛠️ Panduan Pengembangan Aplikasi Browser Ujian Online

## Struktur Kode

### Models (`lib/models/`)

Mendefinisikan struktur data aplikasi.

**question.dart**

```dart
class Question {
  - id: String
  - examId: String
  - number: int
  - text: String (soal)
  - type: QuestionType (multipleChoice, essay, trueOrFalse)
  - options: List<String> (pilihan untuk multiple choice)
  - correctAnswer: String (jawaban benar)
}
```

**exam.dart**

```dart
class Exam {
  - id: String
  - title: String
  - description: String
  - durationInMinutes: int
  - totalQuestions: int
  - questions: List<Question>
  - isPublished: bool
  - createdAt: DateTime
}
```

**exam_session.dart**

```dart
class ExamSession {
  - id: String
  - examId: String
  - studentId: String
  - studentName: String
  - answers: Map<String, String> (questionId -> answer)
  - startTime: DateTime
  - endTime: DateTime
  - score: int (persentase)
  - isSubmitted: bool
  - isCompleted: bool
}
```

### Services (`lib/services/`)

Menangani logika bisnis dan pengambilan data.

**exam_service.dart**

- `getSampleExams()`: Mengembalikan daftar ujian demo
- `getExamById(String examId)`: Mencari ujian berdasarkan ID
- `getAllExams()`: Mengembalikan semua ujian

### Providers (`lib/providers/`)

Mengelola state aplikasi menggunakan Provider package.

**exam_session_provider.dart**

```dart
class ExamSessionProvider extends ChangeNotifier {
  // Current state
  - currentSession: ExamSession?
  - currentExam: Exam?
  - currentQuestionIndex: int
  - timeRemainingInSeconds: int

  // Methods
  - startExam(Exam, studentId, studentName)
  - answerQuestion(questionId, answer)
  - nextQuestion()
  - previousQuestion()
  - goToQuestion(index)
  - updateTimeRemaining(seconds)
  - submitExam()
  - resetExam()
}
```

### Screens (`lib/screens/`)

Komponen UI utama aplikasi.

**home_screen.dart**

- Input peserta (ID dan Nama)
- Gradient background
- Validasi input

**exam_list_screen.dart**

- Greeting peserta
- List ujian tersedia
- Informasi durasi dan jumlah soal
- Status publikasi

**exam_taking_screen.dart**

- Timer countdown
- Progress indicator
- Question display
- Options/Answer widgets
- Navigation buttons
- Submit dialog

**results_screen.dart**

- Score display
- Pass/Fail status
- Statistics
- Answer review
- Navigation options

### Widgets (`lib/widgets/`)

Komponen UI reusable.

**timer_widget.dart**

- Menampilkan sisa waktu
- Alert visual untuk waktu kritis

**question_options_widget.dart**

- Multiple choice options
- Radio button selection
- Highlight selected option

**true_or_false_widget.dart**

- Tombol Benar/Salah
- Selection state

**essay_question_widget.dart**

- Text input untuk essay
- Real-time save jawaban

## Menambah Fitur

### 1. Menambah Tipe Soal Baru

**Step 1**: Update `QuestionType` enum di `models/question.dart`

```dart
enum QuestionType {
  multipleChoice,
  essay,
  trueOrFalse,
  shortAnswer,  // Baru
}
```

**Step 2**: Buat widget baru di `widgets/`

```dart
class ShortAnswerWidget extends StatefulWidget {
  // Implementasi widget untuk short answer
}
```

**Step 3**: Update `exam_taking_screen.dart` untuk menggunakan widget baru

```dart
if (currentQuestion.type == QuestionType.shortAnswer)
  ShortAnswerWidget(...)
```

### 2. Menambah Data Ujian

Edit `services/exam_service.dart`:

```dart
static List<Exam> getSampleExams() {
  return [
    // Ujian yang sudah ada...

    Exam(
      id: uuid.v4(),
      title: 'Ujian Baru',
      description: 'Deskripsi ujian',
      durationInMinutes: 60,
      totalQuestions: 10,
      isPublished: true,
      createdAt: DateTime.now(),
      questions: [
        Question(
          id: uuid.v4(),
          examId: 'exam_id',
          number: 1,
          text: 'Soal 1?',
          type: QuestionType.multipleChoice,
          options: ['A', 'B', 'C', 'D'],
          correctAnswer: 'A',
        ),
        // Soal lainnya...
      ],
    ),
  ];
}
```

### 3. Integrasi dengan Backend API

Ubah `exam_service.dart` untuk menggunakan HTTP:

```dart
import 'package:http/http.dart' as http;

class ExamService {
  static const String baseUrl = 'https://api.example.com';

  static Future<List<Exam>> getAllExamsAsync() async {
    final response = await http.get(
      Uri.parse('$baseUrl/exams'),
      headers: {'Authorization': 'Bearer token'},
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Exam.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load exams');
    }
  }
}
```

### 4. Menyimpan Jawaban ke Database

Update `exam_session_provider.dart`:

```dart
Future<void> submitExamAsync() async {
  if (_currentSession != null && _currentExam != null) {
    final score = _currentSession!.calculateScore(_currentExam!.questions);
    _currentSession = ExamSession(
      // ... dengan data yang diupdate
    );

    // Simpan ke backend
    await ExamService.submitExam(_currentSession!);
    notifyListeners();
  }
}
```

### 5. Menambah Fitur Login dengan Authentication

**Step 1**: Tambahkan library untuk authentication

```yaml
dependencies:
    firebase_auth: ^latest
    # atau
    http: ^latest
```

**Step 2**: Buat authentication provider

```dart
class AuthProvider extends ChangeNotifier {
  Future<bool> login(String studentId, String password) async {
    // Implementasi login logic
  }
}
```

**Step 3**: Update home_screen.dart untuk menggunakan authentication

## Testing

### Unit Tests

Buat file di `test/`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:bedaca/models/exam.dart';

void main() {
  group('Exam Model', () {
    test('Exam creation should work correctly', () {
      final exam = Exam(
        id: '1',
        title: 'Test Exam',
        // ...
      );
      expect(exam.id, '1');
      expect(exam.title, 'Test Exam');
    });
  });
}
```

### Widget Tests

```dart
testWidgets('Home screen displays input fields', (WidgetTester tester) async {
  await tester.pumpWidget(MyApp());

  expect(find.byType(TextField), findsWidgets);
  expect(find.byType(ElevatedButton), findsOneWidget);
});
```

## Performance Tips

1. **Lazy Loading**: Muat ujian hanya saat dibutuhkan

```dart
FutureBuilder<List<Exam>>(
  future: ExamService.getAllExamsAsync(),
  builder: (context, snapshot) {
    // Build UI based on snapshot
  },
)
```

2. **Image Optimization**: Gunakan cachedNetworkImage untuk images

```dart
dependencies:
  cached_network_image: ^3.2.0
```

3. **State Management**: Gunakan Provider untuk prevent unnecessary rebuilds

```dart
Consumer<ExamSessionProvider>(
  builder: (context, provider, child) {
    // Hanya rebuild jika provider berubah
  },
)
```

## Debugging

### Enable Debug Logging

```dart
import 'package:flutter/foundation.dart';

void main() {
  if (kDebugMode) {
    print('Debug mode enabled');
  }
  runApp(const MyApp());
}
```

### DevTools

```bash
flutter pub global activate devtools
devtools
flutter run --enable-software-gpu-decoding
```

## Deployment

### Android

```bash
flutter build apk --release
flutter build appbundle --release
```

### iOS

```bash
flutter build ios --release
```

### Web

```bash
flutter build web --release
```

## Guidelines untuk Kontributor

1. **Code Style**: Follow Dart code style guidelines
2. **Documentation**: Selalu dokumentasikan public methods
3. **Testing**: Tambahkan tests untuk fitur baru
4. **Commits**: Gunakan meaningful commit messages
5. **Pull Requests**: Jelaskan perubahan dan alasannya

---

**Happy Coding!** 🚀
