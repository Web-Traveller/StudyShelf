import 'content_type.dart';

class ContentItem {
  final String id;
  final String subjectId;
  final ContentType type;
  final String title;
  final int? unit;
  final int? year;
  final String driveUrl;
  final int orderIndex;
  final DateTime createdAt;

  const ContentItem({
    required this.id,
    required this.subjectId,
    required this.type,
    required this.title,
    this.unit,
    this.year,
    required this.driveUrl,
    required this.orderIndex,
    required this.createdAt,
  });

  factory ContentItem.fromMap(Map<String, dynamic> map) {
    return ContentItem(
      id: map['id']?.toString() ?? '',
      subjectId: map['subject_id']?.toString() ?? '',
      type: ContentType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => ContentType.notes,
      ),
      title: map['title']?.toString() ?? 'Untitled',
      unit: map['unit'] != null ? int.tryParse(map['unit'].toString()) : null,
      year: map['year'] != null ? int.tryParse(map['year'].toString()) : null,
      driveUrl: map['drive_url']?.toString() ?? '',
      orderIndex: int.tryParse(map['order_index']?.toString() ?? '') ?? 0,
      createdAt:
          DateTime.tryParse(map['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}
