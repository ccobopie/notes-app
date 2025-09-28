import 'package:flutter/material.dart';
import '../services/notes_service.dart';

class NotesDetailScreen extends StatefulWidget {
  final Map<String, dynamic> note;
  const NotesDetailScreen({super.key, required this.note});

  @override
  State<NotesDetailScreen> createState() => _NotesDetailScreenState();
}

class _NotesDetailScreenState extends State<NotesDetailScreen> {
  final notesService = NotesService();
  String? summary;
  bool loading = false;
  String? error;

  Future<void> _summarize() async {
    if (loading) return;
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final text = (widget.note['text'] ?? '') as String;
      final s = await notesService.summarizeNoteLocally(text);
      if (mounted) {
        setState(() => summary = s);
      }
    } catch (e) {
      if (mounted) {
        setState(() => error = e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = (widget.note['text'] ?? '') as String;
    final createdAt = widget.note['createdAt']?.toString() ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Note Detail'),
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_awesome),
            tooltip: 'Summarize',
            onPressed: loading ? null : _summarize,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            if (summary != null) ...[
              Text('Summary', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(summary!),
              const Divider(height: 24),
            ],
            if (error != null)
              Text(error!, style: const TextStyle(color: Colors.red)),
            Text(text),
            const SizedBox(height: 16),
            Text('Created at: $createdAt'),
          ],
        ),
      ),
    );
  }
}
