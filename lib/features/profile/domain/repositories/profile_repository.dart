import 'dart:typed_data';

import '../../data/models/user_profile_model.dart';
import '../entities/feedback_category.dart';

abstract class ProfileRepository {
  Future<UserProfileModel> fetchProfile();
  Future<UserProfileModel> createProfile({
    required String fullName,
    String? bio,
    String? avatarUrl,
    String role = 'student',
  });
  Future<UserProfileModel> updateProfile({
    String? fullName,
    String? bio,
    String? avatarUrl,
  });
  Future<UserProfileModel> editProfile({
    String? fullName,
    Uint8List? avatarImage,
  });
  Future<void> submitFeedback({
    required FeedbackCategory category,
    required String title,
    required String message,
    required String idempotencyKey,
  });
}
