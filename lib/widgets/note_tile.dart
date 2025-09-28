import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NoteTile extends StatelessWidget {
  final Map<String, dynamic> note;
  final VoidCallback? onTap;

  const NoteTile({super.key, required this.note, this.onTap});

  @override
  Widget build(BuildContext context) {
    final full = (note['text'] ?? '') as String;
    final short = full.length > 120 ? '${full.substring(0, 120)}…' : full;

    String subtitle = '';
    final createdAt = note['createdAt'];
    if (createdAt is Timestamp) {
      subtitle = createdAt.toDate().toString();
    }

    return ListTile(title: Text(short), subtitle: Text(subtitle), onTap: onTap);
  }
}
