import 'dart:convert';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/exam_enums.dart';
import '../models/mock_exam_paper_model.dart';
import '../models/mock_exam_result_model.dart';
import '../models/mock_exam_section_model.dart';

abstract class MockExamRemoteDatasource {
  Future<List<MockExamPaperModel>> getAvailableExams({
    String? type,
    ExamType? examType,
  });
  Future<MockExamPaperModel> getExamPaperById(String paperId);
  Future<MockExamSectionModel> getExamSkillSection({
    required String paperId,
    required String skill,
    required ExamType examType,
  });
  Future<MockExamResultModel> submitExamAnswers({
    required String paperId,
    required Map<String, String> userAnswers,
    required int timeSpentSeconds,
  });
  Future<MockExamResultModel> submitExamResult(MockExamResultModel resultModel);
  Future<List<MockExamResultModel>> getExamResultsHistory({String? userId});
}

class MockExamRemoteDatasourceImpl implements MockExamRemoteDatasource {
  final ApiClient apiClient;

  MockExamRemoteDatasourceImpl({required this.apiClient});

  @override
  Future<List<MockExamPaperModel>> getAvailableExams({
    String? type,
    ExamType? examType,
  }) async {
    final query = <String, String>{
      'exam_type': examType == ExamType.generalTraining
          ? 'general_training'
          : 'academic',
    };
    if (type == 'reading' || type == 'listening') {
      query['module'] = type!;
    } else if (type != null &&
        type != 'all' &&
        type != 'full' &&
        type != 'academic') {
      query['module'] = type;
    }
    final path =
        '/api/v1/mock-exam/papers?${Uri(queryParameters: query).query}';
    final response = await apiClient.get(path);

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = jsonDecode(response.body) as List<dynamic>;
      return jsonList
          .map(
            (json) => MockExamPaperModel.fromJson(json as Map<String, dynamic>),
          )
          .toList();
    } else {
      throw Exception('Failed to fetch mock exams: ${response.statusCode}');
    }
  }

  @override
  Future<MockExamPaperModel> getExamPaperById(String paperId) async {
    final response = await apiClient.get('/api/v1/mock-exam/$paperId');

    if (response.statusCode == 200) {
      final jsonMap = jsonDecode(response.body) as Map<String, dynamic>;
      return MockExamPaperModel.fromJson(jsonMap);
    } else {
      throw Exception(
        'Failed to fetch mock exam paper: ${response.statusCode}',
      );
    }
  }

  @override
  Future<MockExamSectionModel> getExamSkillSection({
    required String paperId,
    required String skill,
    required ExamType examType,
  }) async {
    final examTypeFilter = examType == ExamType.generalTraining
        ? 'general_training'
        : 'academic';
    final response = await apiClient.get(
      '/api/v1/mock-exam/$paperId/skills/$skill/?exam_type=$examTypeFilter',
    );
    if (response.statusCode == 200) {
      return MockExamSectionModel.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }
    throw Exception('Failed to fetch $skill content: ${response.statusCode}');
  }

  @override
  Future<MockExamResultModel> submitExamAnswers({
    required String paperId,
    required Map<String, String> userAnswers,
    required int timeSpentSeconds,
  }) async {
    final body = {
      'exam_paper_id': paperId,
      'user_answers': userAnswers,
      'time_taken_seconds': timeSpentSeconds,
    };
    final response = await apiClient.post('/api/v1/mock-exam/submit/', body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      final jsonMap = jsonDecode(response.body) as Map<String, dynamic>;
      return MockExamResultModel.fromJson(jsonMap);
    } else {
      throw Exception('Failed to submit exam answers: ${response.statusCode}');
    }
  }

  @override
  Future<MockExamResultModel> submitExamResult(
    MockExamResultModel resultModel,
  ) async {
    return submitExamAnswers(
      paperId: resultModel.examPaperId,
      userAnswers: resultModel.userAnswers,
      timeSpentSeconds: resultModel.timeTakenSeconds,
    );
  }

  @override
  Future<List<MockExamResultModel>> getExamResultsHistory({
    String? userId,
  }) async {
    final path = userId != null && userId.isNotEmpty
        ? '/api/v1/mock-results?user_id=$userId'
        : '/api/v1/mock-results';
    final response = await apiClient.get(path);

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = jsonDecode(response.body) as List<dynamic>;
      return jsonList
          .map(
            (json) =>
                MockExamResultModel.fromJson(json as Map<String, dynamic>),
          )
          .toList();
    } else {
      throw Exception('Failed to fetch exam history: ${response.statusCode}');
    }
  }
}
