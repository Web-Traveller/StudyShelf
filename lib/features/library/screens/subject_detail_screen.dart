import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/widgets/error_display.dart';
import '../models/subject.dart';
import '../models/content_item.dart';
import '../models/content_type.dart';
import '../repositories/content_repository.dart';
import 'widgets/content_list_item.dart';

class SubjectDetailScreen extends StatelessWidget {
  final Subject subject;

  const SubjectDetailScreen({super.key, required this.subject});

  @override
  Widget build(BuildContext context) {
    // Define available tabs dynamically
    final tabs = <Widget>[const Tab(text: 'Notes')];
    final views = <Widget>[
      _ContentList(subject: subject, type: ContentType.notes),
    ];

    // Conditional Labs Tab (Only for NLP and DE)
    if (['NLP', 'DE'].contains(subject.shortCode)) {
      tabs.add(const Tab(text: 'Lab'));
      // Use the pre-populated labs if available, or fetch (ContentList generic fetcher)
      // Since we updated SubjectRepository to fetch labs, we could pass them.
      // But _ContentList fetches by itself. Let's stick to _ContentList for consistency.
      views.add(_ContentList(subject: subject, type: ContentType.lab));
    }

    // Add other existing tabs if needed (Assignment, PYQ)
    // Keeping them as per existing code to avoid breaking features not mentioned
    tabs.add(const Tab(text: 'Assignments'));
    views.add(_ContentList(subject: subject, type: ContentType.assignment));

    tabs.add(const Tab(text: 'PYQs'));
    views.add(_ContentList(subject: subject, type: ContentType.pyq));

    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        appBar: AppBar(
          systemOverlayStyle: SystemUiOverlayStyle.dark,
          title: Text(subject.name),
          bottom: TabBar(
            tabs: tabs,
            // isScrollable: true, // Removed to let tabs fill width (User request)
          ),
        ),
        body: TabBarView(children: views),
      ),
    );
  }
}

class _ContentList extends StatefulWidget {
  final Subject subject;
  final ContentType type;

  const _ContentList({required this.subject, required this.type});

  @override
  State<_ContentList> createState() => _ContentListState();
}

class _ContentListState extends State<_ContentList> {
  late Future<List<ContentItem>> _contentFuture;

  @override
  void initState() {
    super.initState();
    _loadContent();
  }

  void _loadContent() {
    setState(() {
      _contentFuture = ContentRepository().getContent(
        subjectId: widget.subject.id,
        type: widget.type,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<ContentItem>>(
      future: _contentFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return ErrorDisplay(
            message: snapshot.error.toString(),
            onRetry: _loadContent,
          );
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No content available'));
        }

        final items = snapshot.data!;
        return ListView.builder(
          itemCount: items.length,
          itemBuilder: (context, index) {
            final item = items[index];
            return ContentListItem(
              item: item,
              subjectName: widget.subject.name,
            );
          },
        );
      },
    );
  }
}
