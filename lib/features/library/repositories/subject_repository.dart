import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/services/supabase_service.dart';
import '../../../../core/services/storage_service.dart';
import '../models/subject.dart';
import '../models/content_item.dart';

class SubjectRepository {
  final SupabaseClient _client;
  final StorageService _storage = StorageService();

  SubjectRepository([SupabaseClient? client])
    : _client = client ?? SupabaseService().client;

  Future<List<Subject>> getSubjects() async {
    try {
      final response = await _client
          .from('subjects')
          .select()
          .order('order_index', ascending: true);

      var subjects = (response as List<dynamic>)
          .map((data) => Subject.fromMap(data as Map<String, dynamic>))
          .where(
            (s) => s.id != '00000000-0000-0000-0000-000000000000',
          ) // Exclude Global
          .toList();

      // Fetch Labs for specific subjects (NLP, DE)
      // This is an optimization: we only fetch labs if we really need them.
      // Alternatively, we could fetch ALL content and filter locally, but that's heavier.
      for (var i = 0; i < subjects.length; i++) {
        final subject = subjects[i];
        if (subject.shortCode == 'NLP' || subject.shortCode == 'DE') {
          // Fetch labs for this subject
          try {
            final labsResponse = await _client
                .from('content')
                .select()
                .eq('subject_id', subject.id)
                .eq('type', 'lab')
                .order('order_index', ascending: true);

            final labs = (labsResponse as List<dynamic>)
                .map(
                  (data) => ContentItem.fromMap(data as Map<String, dynamic>),
                )
                .toList();

            // Update subject with labs
            subjects[i] = subject.copyWith(labs: labs);
          } catch (e) {
            print('Error fetching labs for ${subject.shortCode}: $e');
            // Continue without labs if fetch fails
          }
        }
      }

      // Cache the result
      await _storage.saveSubjects(subjects);
      return subjects;
    } catch (e) {
      // If network fails, try cache
      final cached = await _storage.getSubjects();
      if (cached.isNotEmpty) return cached;
      rethrow;
    }
  }
} // End Class
