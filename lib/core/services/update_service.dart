import 'package:package_info_plus/package_info_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UpdateInfo {
  final bool isAvailable;
  final String latestVersion;
  final String apkUrl;
  final String currentVersion;

  UpdateInfo({
    required this.isAvailable,
    required this.latestVersion,
    required this.apkUrl,
    required this.currentVersion,
  });
}

class UpdateService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<UpdateInfo> checkUpdate() async {
    try {
      // 1. Get Local Version
      final packageInfo = await PackageInfo.fromPlatform();
      final currentVersion = packageInfo.version;

      // 2. Get Remote Version & URL
      final response = await _client.from('app_meta').select();

      String latestVersion = currentVersion;
      String apkUrl = '';

      // Parse the key-value rows
      // expected format: [ {key: 'latest_version', value: '1.2.0'}, {key: 'apk_url', value: 'http...'} ]
      final data = response as List<dynamic>;
      for (var row in data) {
        if (row['key'] == 'latest_version') {
          latestVersion = row['value'] as String;
        } else if (row['key'] == 'apk_url') {
          apkUrl = row['value'] as String;
        }
      }

      // 3. Compare
      final bool available = _isNewer(currentVersion, latestVersion);

      return UpdateInfo(
        isAvailable: available,
        latestVersion: latestVersion,
        apkUrl: apkUrl,
        currentVersion: currentVersion,
      );
    } catch (e) {
      // Fail silently for updates (don't annoy user if offline/error)
      print('Update check failed: $e');
      return UpdateInfo(
        isAvailable: false,
        latestVersion: '',
        apkUrl: '',
        currentVersion: '',
      );
    }
  }

  bool _isNewer(String current, String latest) {
    if (current == latest) return false;

    try {
      final cParts = current.split('.').map(int.parse).toList();
      final lParts = latest.split('.').map(int.parse).toList();

      for (int i = 0; i < lParts.length; i++) {
        // If current doesn't have this part (e.g. 1.0 vs 1.0.1), newer wins
        if (i >= cParts.length) return true;

        if (lParts[i] > cParts[i]) return true;
        if (lParts[i] < cParts[i]) return false;
      }
      return false; // Actually equal
    } catch (e) {
      return false; // Fallback
    }
  }
}
