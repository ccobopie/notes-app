// lib/services/notes_service.dart
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

class NotesService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  /// Añadir una nota nueva
  Future<void> addNote(String text) async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not logged in');

    await _firestore.collection('notes').add({
      'text': text,
      'createdAt': FieldValue.serverTimestamp(),
      'userId': user.uid,
    });
  }

  /// Obtener notas directamente desde Firestore
  Future<List<Map<String, dynamic>>> getUserNotesDirect() async {
    final user = _auth.currentUser;
    if (user == null) throw Exception('User not logged in');

    final query = await _firestore
        .collection('notes')
        .where('userId', isEqualTo: user.uid)
        .orderBy('createdAt', descending: true)
        .get();

    return query.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();
  }

  /// Resumir nota llamando al servidor local Node.js
  Future<String> summarizeNoteLocally(String text) async {
    final resp = await http.post(
      Uri.parse('http://localhost:4000/summarize'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'text': text}),
    );
    if (resp.statusCode == 200) {
      final data = jsonDecode(resp.body) as Map<String, dynamic>;
      return (data['summary'] ?? '') as String;
    }
    throw Exception('Summarizer error: ${resp.statusCode} ${resp.body}');
  }
}
