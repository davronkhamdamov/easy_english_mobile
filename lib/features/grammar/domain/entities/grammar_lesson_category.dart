class GrammarLessonCategory {
  final String id;
  final String name;
  final String description;
  final String iconName;
  final int orderIndex;

  const GrammarLessonCategory({
    required this.id,
    required this.name,
    this.description = '',
    this.iconName = 'book',
    this.orderIndex = 1,
  });

  factory GrammarLessonCategory.fromJson(Map<String, dynamic> json) => GrammarLessonCategory(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        description: json['description'] as String? ?? '',
        iconName: json['icon_name'] as String? ?? 'book',
        orderIndex: (json['order_index'] as num?)?.toInt() ?? 1,
      );
}
