import 'content_item.dart';

class Subject {
  final String id;
  final String shortCode;
  final String subjectCode;
  final String name;
  final int orderIndex;
  final List<ContentItem> labs; // New field for Labs

  const Subject({
    required this.id,
    required this.shortCode,
    required this.subjectCode,
    required this.name,
    required this.orderIndex,
    this.labs = const [],
  });

  factory Subject.fromMap(Map<String, dynamic> map) {
    return Subject(
      id: map['id']?.toString() ?? '',
      shortCode: map['short_code']?.toString() ?? '',
      subjectCode: map['subject_code']?.toString() ?? '',
      name: map['name']?.toString() ?? 'Unnamed Subject',
      orderIndex: int.tryParse(map['order_index']?.toString() ?? '') ?? 0,
      // Labs will be populated separately, default empty
      labs: [],
    );
  }

  // Method to create a copy with new labs
  Subject copyWith({List<ContentItem>? labs}) {
    return Subject(
      id: id,
      shortCode: shortCode,
      subjectCode: subjectCode,
      name: name,
      orderIndex: orderIndex,
      labs: labs ?? this.labs,
    );
  }
}
