class AnalysisData {
  final String id;
  final List<StreakItem> streaks;
  final List<CategoryItem> categories;

  AnalysisData({
    required this.id,
    required this.streaks,
    required this.categories,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      // Streaks and categories are stored separately
    };
  }

  factory AnalysisData.fromMap(Map<String, dynamic> map) {
    return AnalysisData(
      id: map['id'],
      streaks: [],
      categories: [],
    );
  }
}

class StreakItem {
  final String id;
  final String analysisDataId; // Foreign key
  final String imagePath;
  final String title;
  final String subtitle;
  final int streakCount;
  final String category;

  StreakItem({
    required this.id,
    required this.analysisDataId,
    required this.imagePath,
    required this.title,
    required this.subtitle,
    required this.streakCount,
    required this.category,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'analysisDataId': analysisDataId,
      'imagePath': imagePath,
      'title': title,
      'subtitle': subtitle,
      'streakCount': streakCount,
      'category': category,
    };
  }

  factory StreakItem.fromMap(Map<String, dynamic> map) {
    return StreakItem(
      id: (map['id'] ?? '').toString(),
      analysisDataId: (map['analysisDataId'] ?? '').toString(),
      imagePath: (map['imagePath'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      subtitle: (map['subtitle'] ?? '').toString(),
      streakCount: int.tryParse(map['streakCount']?.toString() ?? '') ?? 0,
      category: (map['category'] ?? '').toString(),
    );
  }
}

class CategoryItem {
  final String id;
  final String analysisDataId; // Foreign key
  final String imagePath;
  final String iconColorHex;
  final String label;
  final String status;
  final String statusColorHex;
  final int filledDots;
  final double progress;
  final String accentColorHex;

  CategoryItem({
    required this.id,
    required this.analysisDataId,
    required this.imagePath,
    required this.iconColorHex,
    required this.label,
    required this.status,
    required this.statusColorHex,
    required this.filledDots,
    required this.progress,
    required this.accentColorHex,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'analysisDataId': analysisDataId,
      'imagePath': imagePath,
      'iconColorHex': iconColorHex,
      'label': label,
      'status': status,
      'statusColorHex': statusColorHex,
      'filledDots': filledDots,
      'progress': progress,
      'accentColorHex': accentColorHex,
    };
  }

  factory CategoryItem.fromMap(Map<String, dynamic> map) {
    return CategoryItem(
      id: (map['id'] ?? '').toString(),
      analysisDataId: (map['analysisDataId'] ?? '').toString(),
      imagePath: (map['imagePath'] ?? '').toString(),
      iconColorHex: (map['iconColorHex'] ?? '#FF20C997').toString(),
      label: (map['label'] ?? '').toString(),
      status: (map['status'] ?? '').toString(),
      statusColorHex: (map['statusColorHex'] ?? '#FF20C997').toString(),
      filledDots: int.tryParse(map['filledDots']?.toString() ?? '') ?? 0,
      progress: map['progress']?.toDouble() ?? 0.0,
      accentColorHex: (map['accentColorHex'] ?? '#FF20C997').toString(),
    );
  }
}
