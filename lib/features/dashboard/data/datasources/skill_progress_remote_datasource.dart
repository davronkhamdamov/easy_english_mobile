import 'dart:convert';

import '../../../../core/network/api_client.dart';
import '../../domain/entities/skill_progress.dart';

class SkillProgressRemoteDataSource {
  SkillProgressRemoteDataSource({ApiClient? client})
    : _client = client ?? ApiClient();

  final ApiClient _client;

  Future<SkillProgress> recordBand(ProgressSkill skill, double band) async {
    final response = await _client.post('/api/v1/dashboard/skill-band/', {
      'skill': skill.name,
      'band': band,
    });
    if (response.statusCode != 200) {
      throw Exception('The assessed band could not be saved.');
    }
    return SkillProgress.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }
}
