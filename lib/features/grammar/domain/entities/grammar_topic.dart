import 'grammar_exercise.dart';
import 'grammar_rule.dart';

enum GrammarTopicStatus { completed, current, locked }

class GrammarPracticeProgress {
  final int percentage;
  final bool learned;
  final int correctUses;
  final int requiredUses;

  const GrammarPracticeProgress({
    required this.percentage,
    required this.learned,
    required this.correctUses,
    required this.requiredUses,
  });

  factory GrammarPracticeProgress.fromJson(Map<String, dynamic> json) {
    return GrammarPracticeProgress(
      percentage: json['progress_percent'] as int,
      learned: json['status'] == 'learned',
      correctUses: json['distinct_correct_uses'] as int,
      requiredUses: json['correct_uses_required'] as int,
    );
  }

  Map<String, dynamic> toJson() => {
    'progress_percent': percentage,
    'status': learned ? 'learned' : 'learning',
    'distinct_correct_uses': correctUses,
    'correct_uses_required': requiredUses,
  };
}

class GrammarTopic {
  final String id;
  final String type;
  final String title;
  final String description;
  final String category;
  final String cefrLevel;
  final String markdownContent;
  final bool isCompleted;
  final double progressPercent;
  final GrammarTopicStatus status;
  final double masteryPercentage;
  final GrammarPracticeProgress? chatGptProgress;
  final int orderIndex;
  final List<String> prerequisiteIds;
  final String iconName;
  final List<GrammarRule> rules;
  final List<GrammarExercise> exercises;

  const GrammarTopic({
    required this.id,
    this.type = 'grammar',
    required this.title,
    required this.description,
    required this.cefrLevel,
    this.category = 'General Grammar',
    this.markdownContent = '',
    this.isCompleted = false,
    this.progressPercent = 0.0,
    this.status = GrammarTopicStatus.locked,
    this.masteryPercentage = 0.0,
    this.chatGptProgress,
    this.orderIndex = 1,
    this.prerequisiteIds = const [],
    this.iconName = 'book',
    this.rules = const [],
    this.exercises = const [],
  });

  factory GrammarTopic.fromJson(Map<String, dynamic> json) {
    final isComp = json['is_completed'] as bool? ?? json['isCompleted'] as bool? ?? false;
    final pct = (json['progress_percent'] ?? json['progressPercent'] ?? json['mastery_percentage'] ?? json['masteryPercentage'] ?? 0) as num;
    final statusStr = json['status'] as String? ?? (isComp ? 'completed' : (pct > 0 ? 'current' : 'locked'));

    final practice = json['chatgpt_progress'];

    return GrammarTopic(
      id: json['id'] as String? ?? 'topic_1',
      type: json['type'] as String? ?? 'grammar',
      title: json['title'] as String? ?? 'Grammar Topic',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? 'General Grammar',
      cefrLevel: json['cefr_level'] as String? ?? json['cefrLevel'] as String? ?? 'A1',
      markdownContent: json['markdown_content'] as String? ?? json['markdownContent'] as String? ?? '',
      isCompleted: isComp,
      progressPercent: pct.toDouble(),
      status: _statusFromString(statusStr),
      masteryPercentage: pct.toDouble(),
      chatGptProgress: practice is Map<String, dynamic>
          ? GrammarPracticeProgress.fromJson(practice)
          : null,
      orderIndex: (json['order_index'] ?? json['orderIndex'] ?? 1) as int,
      prerequisiteIds: (json['prerequisite_ids'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      iconName: json['icon_name'] as String? ?? 'book',
      rules: (json['rules'] as List<dynamic>?)?.map((r) => GrammarRule.fromJson(r as Map<String, dynamic>)).toList() ?? [],
      exercises: (json['exercises'] as List<dynamic>?)?.map((e) => GrammarExercise.fromJson(e as Map<String, dynamic>)).toList() ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'title': title,
      'description': description,
      'category': category,
      'cefr_level': cefrLevel,
      'markdown_content': markdownContent,
      'is_completed': isCompleted,
      'progress_percent': progressPercent,
      'status': status.name,
      'mastery_percentage': masteryPercentage,
      if (chatGptProgress != null) 'chatgpt_progress': chatGptProgress!.toJson(),
      'order_index': orderIndex,
      'prerequisite_ids': prerequisiteIds,
      'icon_name': iconName,
      'rules': rules.map((r) => r.toJson()).toList(),
      'exercises': exercises.map((e) => e.toJson()).toList(),
    };
  }

  static GrammarTopicStatus _statusFromString(String val) {
    switch (val.toLowerCase()) {
      case 'completed':
      case 'mastered':
      case 'learnt':
      case 'learned':
        return GrammarTopicStatus.completed;
      case 'current':
      case 'in_progress':
      case 'unfinished':
        return GrammarTopicStatus.current;
      case 'new':
      case 'locked':
      default:
        return GrammarTopicStatus.locked;
    }
  }

  GrammarTopic copyWith({
    String? id,
    String? type,
    String? title,
    String? description,
    String? category,
    String? cefrLevel,
    String? markdownContent,
    bool? isCompleted,
    double? progressPercent,
    GrammarTopicStatus? status,
    double? masteryPercentage,
    GrammarPracticeProgress? chatGptProgress,
    int? orderIndex,
    List<String>? prerequisiteIds,
    String? iconName,
    List<GrammarRule>? rules,
    List<GrammarExercise>? exercises,
  }) {
    return GrammarTopic(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      cefrLevel: cefrLevel ?? this.cefrLevel,
      markdownContent: markdownContent ?? this.markdownContent,
      isCompleted: isCompleted ?? this.isCompleted,
      progressPercent: progressPercent ?? this.progressPercent,
      status: status ?? this.status,
      masteryPercentage: masteryPercentage ?? this.masteryPercentage,
      chatGptProgress: chatGptProgress ?? this.chatGptProgress,
      orderIndex: orderIndex ?? this.orderIndex,
      prerequisiteIds: prerequisiteIds ?? List.from(this.prerequisiteIds),
      iconName: iconName ?? this.iconName,
      rules: rules ?? List.from(this.rules),
      exercises: exercises ?? List.from(this.exercises),
    );
  }
}
