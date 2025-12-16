import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/widgets/error_display.dart';
import '../repositories/subject_repository.dart';
import '../models/subject.dart';
import 'subject_detail_screen.dart';
import 'about_screen.dart';
import '../models/content_type.dart';
import '../models/content_item.dart';
import '../repositories/content_repository.dart';
import 'widgets/content_list_item.dart';
import '../../../../core/utils/error_handler.dart';
import '../../../../core/services/update_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Subject>> _subjectsFuture;
  UpdateInfo? _updateInfo;

  @override
  void initState() {
    super.initState();
    _loadSubjects();
    _checkUpdate();
  }

  Future<void> _checkUpdate() async {
    final info = await UpdateService().checkUpdate();
    if (mounted && info.isAvailable) {
      setState(() {
        _updateInfo = info;
      });
    }
  }

  void _loadSubjects() {
    setState(() {
      _subjectsFuture = SubjectRepository().getSubjects();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('StudyShelf'),
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        actions: [
          IconButton(
            icon: const Icon(Icons.folder_special_rounded),
            tooltip: 'Resources',
            onPressed: () => _showResourcesSheet(context),
          ),
          IconButton(
            icon: const Icon(Icons.info_outline_rounded),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AboutScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (_updateInfo?.isAvailable == true)
            MaterialBanner(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              content: Text(
                'Update Available: v${_updateInfo!.latestVersion}\n'
                'A new version is ready.',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
              leading: Icon(
                Icons.system_update_rounded,
                color: Theme.of(context).colorScheme.primary,
                size: 32,
              ),
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              actions: [
                TextButton(
                  onPressed: () {
                    setState(() => _updateInfo = null); // Dismiss for session
                  },
                  child: Text(
                    'LATER',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    final uri = Uri.parse(_updateInfo!.apkUrl);
                    launchUrl(uri, mode: LaunchMode.externalApplication);
                  },
                  child: Text(
                    'DOWNLOAD',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          Expanded(
            child: FutureBuilder<List<Subject>>(
              future: _subjectsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return ErrorDisplay(
                    message: snapshot.error.toString(),
                    onRetry: _loadSubjects,
                  );
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No subjects found'));
                }

                final subjects = snapshot.data!;
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: subjects.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _SubjectCard(
                        subject: subjects[index],
                        index: index,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showResourcesSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Quick Access',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 24),
              _buildResourceTile(
                icon: Icons.description_rounded,
                color: Colors.blue.shade100,
                iconColor: Colors.blue.shade700,
                title: 'Syllabus',
                subtitle: 'Course curriculum & guidelines',
                onTap: () => _openGlobalResource('syllabus'),
              ),
              const SizedBox(height: 16),
              _buildResourceTile(
                icon: Icons.calendar_month_rounded,
                color: Colors.orange.shade100,
                iconColor: Colors.orange.shade700,
                title: 'Timetable',
                subtitle: 'Weekly schedule & slots',
                onTap: () => _openGlobalResource('timetable'),
              ),
              const SizedBox(height: 16),
              _buildResourceTile(
                icon: Icons.campaign_rounded,
                color: Colors.purple.shade100,
                iconColor: Colors.purple.shade700,
                title: 'Notices',
                subtitle: 'Important announcements',
                onTap: () => _openGlobalResource('notice'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResourceTile({
    required IconData icon,
    required Color color,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: () {
        Navigator.pop(context); // Close sheet
        onTap();
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 16,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openGlobalResource(String typeStr) async {
    // Navigate to a temporary Detail Screen or trigger ContentListItem logic directly
    try {
      // 1. Map string to ContentType
      final type = ContentType.values.firstWhere(
        (e) => e.name == typeStr,
        orElse: () => ContentType.notice,
      );

      // 2. Fetch Global Content
      // We use the Zero UUID as the 'Global' Subject ID.
      const globalSubjectId = '00000000-0000-0000-0000-000000000000';

      final items = await ContentRepository().getContent(
        subjectId: globalSubjectId,
        type: type,
      );

      if (!mounted) return;

      if (items.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No ${typeStr}s found currently.')),
        );
      } else if (items.length == 1) {
        // 3. Auto-Open if only one matches
        // We can't easily instantiate a ContentListItem to "auto-click" it.
        // Instead, we show a simple modal with just that one item, or we push a "Global Viewer" screen.
        // Simplest: Show the Bottom Sheet again (or a new one) with the list of items.
        _showGlobalItemsSheet(context, typeStr, items);
      } else {
        // 4. Multiple matches: Show List
        _showGlobalItemsSheet(context, typeStr, items);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(ErrorHandler.getFriendlyMessage(e)),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showGlobalItemsSheet(
    BuildContext context,
    String title,
    List<ContentItem> items,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'Available ${title}s', // e.g. "Available Syllabuses"
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                physics: const BouncingScrollPhysics(),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    child: ContentListItem(
                      item: items[index],
                      subjectName: 'Global', // Generic name
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubjectCard extends StatelessWidget {
  final Subject subject;
  final int index;

  const _SubjectCard({required this.subject, required this.index});

  @override
  Widget build(BuildContext context) {
    // Generate a consistent pastel color based on list position (cycling)
    final List<Color> colors = [
      const Color(0xFFE3F2FD), // Blue
      const Color(0xFFF3E5F5), // Purple
      const Color(0xFFE0F2F1), // Teal
      const Color(0xFFFFF3E0), // Orange
      const Color(0xFFFBE9E7), // Deep Orange
      const Color(0xFFF1F8E9), // Light Green
    ];
    // Use index for predictable cycling (A, B, C, D, E, F...)
    final color = colors[index % colors.length];

    final Color accentColor = [
      Colors.blue,
      Colors.purple,
      Colors.teal,
      Colors.orange,
      Colors.deepOrange,
      Colors.lightGreen,
    ][index % colors.length];

    return Container(
      height: 120, // Slightly more compact
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SubjectDetailScreen(subject: subject),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              children: [
                // Icon Container
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: Text(
                      subject.shortCode.substring(0, 1),
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: accentColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 20),

                // Content
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          subject.shortCode,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: accentColor,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        subject.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          height: 1.2,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),

                // Arrow
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    size: 20,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
