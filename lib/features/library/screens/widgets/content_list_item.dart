import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:open_filex/open_filex.dart';
import '../../../../core/services/file_cache_service.dart';
import '../../models/content_item.dart';
import '../../../viewer/screens/file_viewer_screen.dart';
import '../../../../core/utils/error_handler.dart';

class ContentListItem extends StatefulWidget {
  final ContentItem item;
  final String subjectName;

  const ContentListItem({
    super.key,
    required this.item,
    required this.subjectName,
  });

  @override
  State<ContentListItem> createState() => _ContentListItemState();
}

class _ContentListItemState extends State<ContentListItem> {
  bool _isDownloaded = false;
  bool _isLoading = true; // Checking initial cache status
  bool _isDownloading = false;
  double _progress = 0.0;
  CancelToken? _cancelToken;
  final FileCacheService _cacheService = FileCacheService();

  @override
  void initState() {
    super.initState();
    _checkStatus();
  }

  @override
  void dispose() {
    _cancelToken?.cancel();
    super.dispose();
  }

  Future<void> _checkStatus() async {
    final cached = await _cacheService.isFileCached(
      contentItem: widget.item,
      subjectName: widget.subjectName,
    );
    if (mounted) {
      setState(() {
        _isDownloaded = cached;
        _isLoading = false;
      });
    }
  }

  Future<void> _startDownload() async {
    setState(() {
      _isDownloading = true;
      _progress = 0.0;
      _cancelToken = CancelToken();
    });

    try {
      await _cacheService.getFile(
        contentItem: widget.item,
        subjectName: widget.subjectName,
        onProgress: (received, total) {
          if (total != -1) {
            setState(() {
              _progress = received / total;
            });
          }
        },
        cancelToken: _cancelToken,
      );

      if (mounted) {
        setState(() {
          _isDownloaded = true;
          _isDownloading = false;
        });

        // Auto-open if the user is still on this screen (not viewing another file)
        if (ModalRoute.of(context)?.isCurrent ?? false) {
          _openFile();
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isDownloading = false;
          _progress = 0.0;
        });

        if (!CancelToken.isCancel(e as dynamic)) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(ErrorHandler.getFriendlyMessage(e)),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  void _cancelDownload() {
    _cancelToken?.cancel();
    setState(() {
      _isDownloading = false;
      _progress = 0.0;
    });
  }

  Future<void> _openFile() async {
    // 1. Get the actual file path from Cache Service
    var file = await _cacheService.getFile(
      contentItem: widget.item,
      subjectName: widget.subjectName,
    );

    if (mounted) {
      // 2. Intelligent Verification (Magic Bytes)
      // Detect if a file named .pdf is actually a Zip/Docx (PK header)
      final path = file.path.toLowerCase();
      if (path.endsWith('.pdf')) {
        try {
          final fileBytes = await file.openRead(0, 4).first;
          final header = String.fromCharCodes(fileBytes);

          // PDF header should be "%PDF"
          // Zip/Docx/Pptx/Xlsx header starts with "PK"
          if (!header.startsWith('%PDF') && header.startsWith('PK')) {
            // Repair: Rename to .docx (safest generic fallback for Office files)
            final newPath = file.path.replaceAll(RegExp(r'\.pdf$'), '.docx');
            file = await file.rename(newPath);

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Fixed incorrect file extension. Opening...'),
                duration: Duration(seconds: 1),
              ),
            );
          }
        } catch (e) {
          // Ignore read errors, proceed with existing extension
        }
      }

      // 3. Post-Repair Routing
      // Re-evaluate extension after potential rename
      final finalPath = file.path.toLowerCase();
      final extension = finalPath.split('.').last;

      if (extension == 'pdf') {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                FileViewerScreen(file: file, title: widget.item.title),
          ),
        );
      } else if (['jpg', 'jpeg', 'png'].contains(extension)) {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                FileViewerScreen(file: file, title: widget.item.title),
          ),
        );
      } else {
        // 3. EVERYTHING ELSE -> External System App
        // This guarantees DOCX/PPT never hit the PDF viewer
        final result = await OpenFilex.open(file.path);
        if (mounted && result.type != ResultType.done) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could not open file: ${result.message}')),
          );
        }
      }
      _checkStatus();
    }
  }

  Future<void> _deleteFile() async {
    await _cacheService.deleteFile(
      contentItem: widget.item,
      subjectName: widget.subjectName,
    );
    _checkStatus();
  }

  Future<void> _confirmDelete() async {
    if (!_isDownloaded) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete File?'),
        content: const Text('This will remove the file from your device.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      _deleteFile();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: LinearProgressIndicator(
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
      );
    }

    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Container(
      // Use Container for shadow control
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(_isDownloaded ? 0.05 : 0.08),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onLongPress: _confirmDelete,
          onTap: () {
            if (_isDownloaded) {
              _openFile();
            } else if (!_isDownloading) {
              _startDownload();
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                // Icon Container
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _isDownloaded
                        ? Colors.green.withOpacity(0.1)
                        : primaryColor.withOpacity(0.05),
                    shape: BoxShape.circle,
                  ),
                  child: _isDownloaded
                      ? const Icon(
                          Icons.check_rounded,
                          color: Colors.green,
                          size: 24,
                        )
                      : _isDownloading
                      ? SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            value: _progress,
                            strokeWidth: 3,
                            valueColor: AlwaysStoppedAnimation(primaryColor),
                          ),
                        )
                      : Icon(
                          Icons.download_rounded,
                          color: primaryColor,
                          size: 24,
                        ),
                ),
                const SizedBox(width: 16),

                // Title & Progress List
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.item.title,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: _isDownloaded
                              ? Colors.black87
                              : Colors.black54,
                          decoration: _isDownloaded
                              ? TextDecoration.none
                              : null,
                        ),
                      ),
                      if (_isDownloading) ...[
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: _progress,
                            backgroundColor: Colors.grey[100],
                            valueColor: AlwaysStoppedAnimation(primaryColor),
                            minHeight: 6,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // Trailing Action
                if (_isDownloading)
                  IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Colors.redAccent,
                    ),
                    onPressed: _cancelDownload,
                  )
                else if (_isDownloaded)
                  Icon(Icons.chevron_right_rounded, color: Colors.grey[300]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
