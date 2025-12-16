enum ContentType {
  notes,
  assignment,
  pyq,
  lab,
  book,
  syllabus,
  timetable,
  notice;

  factory ContentType.fromString(String value) {
    return ContentType.values.firstWhere(
      (e) => e.name == value,
      orElse: () => throw ArgumentError('Invalid ContentType: $value'),
    );
  }
}
