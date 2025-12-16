import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/library/models/subject.dart';
import '../../features/library/models/content_item.dart';

class StorageService {
  static const String _keySubjects = 'cached_subjects';
  static const String _keyContentPrefix = 'cached_content_';

  Future<void> saveSubjects(List<Subject> subjects) async {
    final prefs = await SharedPreferences.getInstance();
    final String data = jsonEncode(
      subjects
          .map(
            (e) => {
              'id': e.id,
              'short_code': e.shortCode,
              'subject_code': e.subjectCode,
              'name': e.name,
              'order_index': e.orderIndex,
            },
          )
          .toList(),
    );
    await prefs.setString(_keySubjects, data);
  }

  Future<List<Subject>> getSubjects() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString(_keySubjects);
    if (data == null) return [];

    final List<dynamic> jsonList = jsonDecode(data);
    return jsonList.map((e) => Subject.fromMap(e)).toList();
  }

  Future<void> saveContent(
    String subjectId,
    String type,
    List<ContentItem> items,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_keyContentPrefix${subjectId}_$type';

    final String data = jsonEncode(
      items
          .map(
            (e) => {
              'id': e.id,
              'subject_id': e.subjectId,
              'type': e.type.name,
              'title': e.title,
              'unit': e.unit,
              'year': e.year,
              'drive_url': e.driveUrl,
              'order_index': e.orderIndex,
              'created_at': e.createdAt.toIso8601String(),
            },
          )
          .toList(),
    );

    await prefs.setString(key, data);
  }

  Future<List<ContentItem>> getContent(String subjectId, String type) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_keyContentPrefix${subjectId}_$type';
    final String? data = prefs.getString(key);
    if (data == null) return [];

    final List<dynamic> jsonList = jsonDecode(data);
    return jsonList.map((e) => ContentItem.fromMap(e)).toList();
  }
}
