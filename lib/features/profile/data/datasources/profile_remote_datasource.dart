import 'dart:convert';
import 'dart:typed_data';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/feedback_category.dart';
import '../models/user_profile_model.dart';

class ProfileRemoteDatasource {
  final ApiClient _client;

  ProfileRemoteDatasource({ApiClient? client})
    : _client = client ?? ApiClient();

  Future<UserProfileModel> editProfile({
    String? fullName,
    Uint8List? avatarImage,
  }) async {
    final response = await _client.patch('/api/v1/user/profile', {
      'full_name': ?fullName,
      if (avatarImage != null) 'avatar_image': base64Encode(avatarImage),
    });
    if (response.statusCode != 200) {
      throw StateError('Profile edit failed (${response.statusCode}).');
    }
    return UserProfileModel.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<void> submitFeedback({
    required FeedbackCategory category,
    required String title,
    required String message,
    required String idempotencyKey,
  }) async {
    final response = await _client.post('/api/v1/feedback/', {
      'category': category.name,
      'title': title,
      'message': message,
    }, idempotencyKey: idempotencyKey);
    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception('Feedback submission failed (${response.statusCode})');
    }
  }

  /// Get Current User Profile (GET /api/v1/user/profile)
  Future<UserProfileModel> fetchProfile() async {
    final response = await _client.get('/api/v1/user/profile');
    if (response.statusCode == 200) {
      return UserProfileModel.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    } else {
      throw Exception(
        'Failed to fetch profile (${response.statusCode}): ${response.body}',
      );
    }
  }

  /// Create / Setup Initial Profile (POST /api/v1/user/profile)
  Future<UserProfileModel> createProfile({
    required String fullName,
    String? bio,
    String? avatarUrl,
    String role = 'student',
  }) async {
    final response = await _client.post('/api/v1/user/profile', {
      'full_name': fullName,
      'bio': ?bio,
      'avatar_url': ?avatarUrl,
      'role': role,
    });

    if (response.statusCode == 201 || response.statusCode == 200) {
      return UserProfileModel.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    } else {
      throw Exception(
        'Failed to create profile (${response.statusCode}): ${response.body}',
      );
    }
  }

  /// Update Profile (PUT /api/v1/user/profile)
  Future<UserProfileModel> updateProfile({
    String? fullName,
    String? bio,
    String? avatarUrl,
  }) async {
    final body = <String, dynamic>{
      'full_name': ?fullName,
      'bio': ?bio,
      'avatar_url': ?avatarUrl,
    };

    final response = await _client.put('/api/v1/user/profile', body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return UserProfileModel.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    } else {
      throw Exception(
        'Failed to update profile (${response.statusCode}): ${response.body}',
      );
    }
  }
}
