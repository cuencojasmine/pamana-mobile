import 'package:flutter/material.dart';

import 'pages/welcome_page.dart';
import 'state/app_state.dart';

void main() {
  runApp(const PamanaApp());
}

class PamanaApp extends StatefulWidget {
  const PamanaApp({super.key});

  @override
  State<PamanaApp> createState() => _PamanaAppState();
}

class _PamanaAppState extends State<PamanaApp> {
  final AppState _appState = AppState();

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      notifier: _appState,
      child: MaterialApp(
        title: 'PAMANA',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          scaffoldBackgroundColor: const Color(0xFFF7F9F8),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF0F382C),
            primary: const Color(0xFF0F382C),
            secondary: const Color(0xFF1E5242),
            surface: Colors.white,
          ),
          useMaterial3: true,
          fontFamily: 'Roboto',
        ),
        home: const WelcomePage(),
      ),
    );
  }
}
