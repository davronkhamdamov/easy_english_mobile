import '../../../speaking/domain/entities/speaking_prompt.dart';
import '../../../text_lab/domain/entities/ielts_test_models.dart';
import '../../../writing/domain/entities/writing_prompt.dart';

typedef ListeningExercise = ({IeltsArticleTestData test, String audioUrl});

class IeltsPracticeTest {
  final String id;
  final String title;
  final String category;
  final String description;
  final List<IeltsArticleTestData> reading;
  final List<ListeningExercise> listening;
  final List<WritingPrompt> writing;
  final List<SpeakingPrompt> speaking;

  const IeltsPracticeTest({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    this.reading = const [],
    this.listening = const [],
    this.writing = const [],
    this.speaking = const [],
  });

  List<String> get skills => [
    if (reading.isNotEmpty) 'Reading',
    if (listening.isNotEmpty) 'Listening',
    if (writing.isNotEmpty) 'Writing',
    if (speaking.isNotEmpty) 'Speaking',
  ];

  bool get isSingleReadingExercise => reading.length == 1 && skills.length == 1;

  String get summary {
    if (isSingleReadingExercise) {
      final exercise = reading.single;
      final count = exercise.questions.length;
      return '${exercise.recommendedMinutes} mins • $count ${count == 1 ? 'Question' : 'Questions'}';
    }
    return '${skills.length} ${skills.length == 1 ? 'skill' : 'skills'}';
  }
}
