import 'package:flutter/material.dart';
import 'routes.dart';
import 'screens/login_screen.dart';
import 'screens/notes_list_screen.dart';

class NotesApp extends StatelessWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notes (Beginner)',
      debugShowCheckedModeBanner: false,
      routes: appRoutes,
      initialRoute: LoginScreen.routeName,
      theme: ThemeData(useMaterial3: true),
    );
  }
}
