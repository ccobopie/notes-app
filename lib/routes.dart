import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'screens/notes_list_screen.dart';
import 'screens/notes_detail_screen.dart';

final Map<String, WidgetBuilder> appRoutes = {
  LoginScreen.routeName: (_) => const LoginScreen(),
  NotesListScreen.routeName: (_) => const NotesListScreen(),
  // NoteDetailScreen se navega con MaterialPageRoute porque necesita argumentos
};
