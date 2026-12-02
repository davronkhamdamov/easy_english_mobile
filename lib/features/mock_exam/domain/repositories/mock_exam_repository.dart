import '../entities/exam_enums.dart';
import '../entities/mock_exam_paper.dart';
import '../entities/mock_exam_result.dart';
import '../entities/mock_exam_section.dart';

abstract class MockExamRepository {
  Future<List<MockExamPaper>> getAvailableExams({ExamType? examType, String? type});
  Future<MockExamPaper> getExamPaperById(String paperId);
  Future<MockExamSection> getExamSkillSection({
    required String paperId,
    required String skill,
    required ExamType examType,
  });
  Future<MockExamResult> submitExamResult(MockExamResult result);
  Future<MockExamResult> submitExamAnswers({
    required String paperId,
    required Map<String, String> userAnswers,
    required int timeSpentSeconds,
  });
  Future<List<MockExamResult>> getExamResultsHistory({String? userId});
}
