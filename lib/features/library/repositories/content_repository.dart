import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/services/supabase_service.dart';
import '../../../../core/services/storage_service.dart';
import '../models/content_item.dart';
import '../models/content_type.dart';

class ContentRepository {
  final SupabaseClient _client;
  final StorageService _storage = StorageService();

  ContentRepository([SupabaseClient? client])
    : _client = client ?? SupabaseService().client;

  Future<List<ContentItem>> getContent({
    required String subjectId,
    required ContentType type,
  }) async {
    try {
      final response = await _client
          .from('content')
          .select()
          .eq('subject_id', subjectId)
          .eq('type', type.name)
          .order('order_index', ascending: true);

      final items = (response as List<dynamic>)
          .map((data) => ContentItem.fromMap(data as Map<String, dynamic>))
          .toList();

      await _storage.saveContent(subjectId, type.name, items);
      return items;
    } catch (e) {
      final cached = await _storage.getContent(subjectId, type.name);
      if (cached.isNotEmpty) return cached;
      rethrow;
    }
  }
}
