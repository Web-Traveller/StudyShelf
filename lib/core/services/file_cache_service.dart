import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import '../../features/library/models/content_item.dart';

class FileCacheService {
  final Dio _dio = Dio();

  // Known extensions to check for cache hits
  static const List<String> _knownExtensions = [
    '.pdf',
    '.jpg',
    '.jpeg',
    '.png',
    '.doc',
    '.docx',
    '.ppt',
    '.pptx',
    '.xls',
    '.xlsx',
    '.txt',
  ];

  /// Downloads a file or retrieves it from cache if it already exists.
  Future<File> getFile({
    required ContentItem contentItem,
    required String subjectName,
    int? orderIndex,
    String? unitOrYear,
    void Function(int received, int total)? onProgress,
    CancelToken? cancelToken,
  }) async {
    final docsDir = await getApplicationDocumentsDirectory();

    // Sanitize subject name
    final safeSubjectName = subjectName.replaceAll(
      RegExp(r'[<>:"/\\|?*]'),
      '_',
    );
    final subjectDir = Directory(
      path.join(docsDir.path, 'studyshelf', safeSubjectName),
    );

    if (!await subjectDir.exists()) {
      await subjectDir.create(recursive: true);
    }

    // Construct base filename (without extension)
    final String typeStr = contentItem.type.name;
    final String unitStr = unitOrYear != null
        ? '_${unitOrYear.replaceAll(RegExp(r'[<>:"/\\|?*]'), '')}'
        : '';
    final String orderStr = orderIndex != null ? '_$orderIndex' : '';
    final baseFileName = '$typeStr$unitStr${orderStr}_${contentItem.id}';

    // 1. Check if ANY valid file exists for this ID
    for (final ext in _knownExtensions) {
      final file = File(path.join(subjectDir.path, '$baseFileName$ext'));
      if (await file.exists()) {
        return file;
      }
    }

    // 2. Not found, download it
    final downloadUrl = _convertDriveUrl(contentItem.driveUrl);
    // Use a temporary name initially
    final tempPath = path.join(subjectDir.path, '$baseFileName.tmp');
    final tempFile = File(tempPath);

    try {
      final response = await _dio.download(
        downloadUrl,
        tempPath,
        onReceiveProgress: onProgress,
        cancelToken: cancelToken,
      );

      // 3. Determine correct extension
      String extension = ''; // Start empty
      final contentType = response.headers.value('content-type');

      if (contentType != null) {
        if (contentType.contains('image/jpeg')) {
          extension = '.jpg';
        } else if (contentType.contains('image/png'))
          extension = '.png';
        else if (contentType.contains('application/pdf'))
          extension = '.pdf';
        else if (contentType.contains('wordprocessingml'))
          extension = '.docx';
        else if (contentType.contains('presentationml'))
          extension = '.pptx';
        else if (contentType.contains('application/vnd.ms-powerpoint'))
          extension = '.ppt';
        else if (contentType.contains('msword'))
          extension = '.doc';
      }

      // Fallback: Check title for extension if header didn't give one
      if (extension.isEmpty) {
        final title = contentItem.title.toLowerCase();
        if (title.endsWith('.pdf')) {
          extension = '.pdf';
        } else if (title.endsWith('.jpg') || title.endsWith('.jpeg'))
          extension = '.jpg';
        else if (title.endsWith('.png'))
          extension = '.png';
        else if (title.endsWith('.docx'))
          extension = '.docx';
        else if (title.endsWith('.doc'))
          extension = '.doc';
        else if (title.endsWith('.pptx'))
          extension = '.pptx';
        else if (title.endsWith('.ppt'))
          extension = '.ppt';
        else if (title.endsWith('.xlsx'))
          extension = '.xlsx';
        else if (title.endsWith('.xls'))
          extension = '.xls';
      }

      // Final Default
      if (extension.isEmpty) {
        extension = '.pdf';
      }

      // 4. Rename to final filename
      final finalPath = path.join(subjectDir.path, '$baseFileName$extension');
      final finalFile = File(finalPath);

      // If we guessed wrong and a file with this name already exists (rare/edge case), delete it first
      if (await finalFile.exists()) {
        await finalFile.delete();
      }

      await tempFile.rename(finalPath);
      return finalFile;
    } catch (e) {
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
      rethrow;
    }
  }

  String _convertDriveUrl(String url) {
    if (url.contains('drive.google.com') && url.contains('/file/d/')) {
      final idRegex = RegExp(r'/file/d/([a-zA-Z0-9_-]+)');
      final match = idRegex.firstMatch(url);
      if (match != null && match.groupCount >= 1) {
        final id = match.group(1);
        return 'https://drive.google.com/uc?export=download&id=$id';
      }
    }
    return url;
  }

  /// Check if a file is cached by looking for any valid extension
  Future<bool> isFileCached({
    required ContentItem contentItem,
    required String subjectName,
    int? orderIndex,
    String? unitOrYear,
  }) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final safeSubjectName = subjectName.replaceAll(
      RegExp(r'[<>:"/\\|?*]'),
      '_',
    );

    final String typeStr = contentItem.type.name;
    final String unitStr = unitOrYear != null
        ? '_${unitOrYear.replaceAll(RegExp(r'[<>:"/\\|?*]'), '')}'
        : '';
    final String orderStr = orderIndex != null ? '_$orderIndex' : '';
    final baseFileName = '$typeStr$unitStr${orderStr}_${contentItem.id}';

    final subjectDirPath = path.join(
      docsDir.path,
      'studyshelf',
      safeSubjectName,
    );

    // Check all known extensions
    for (final ext in _knownExtensions) {
      final p = path.join(subjectDirPath, '$baseFileName$ext');
      if (await File(p).exists()) {
        return true;
      }
    }
    return false;
  }

  /// Delete a cached file
  Future<void> deleteFile({
    required ContentItem contentItem,
    required String subjectName,
    int? orderIndex,
    String? unitOrYear,
  }) async {
    final docsDir = await getApplicationDocumentsDirectory();
    final safeSubjectName = subjectName.replaceAll(
      RegExp(r'[<>:"/\\|?*]'),
      '_',
    );

    final String typeStr = contentItem.type.name;
    final String unitStr = unitOrYear != null
        ? '_${unitOrYear.replaceAll(RegExp(r'[<>:"/\\|?*]'), '')}'
        : '';
    final String orderStr = orderIndex != null ? '_$orderIndex' : '';
    final baseFileName = '$typeStr$unitStr${orderStr}_${contentItem.id}';

    final subjectDirPath = path.join(
      docsDir.path,
      'studyshelf',
      safeSubjectName,
    );

    // Check all known extensions and delete if found
    for (final ext in _knownExtensions) {
      final p = path.join(subjectDirPath, '$baseFileName$ext');
      final file = File(p);
      if (await file.exists()) {
        await file.delete();
      }
    }
  }
}
