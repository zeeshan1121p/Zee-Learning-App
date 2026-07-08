import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme.dart';
import 'screens/lesson_screen.dart';
import 'screens/main_screens.dart';
import 'state/app_state.dart';
import 'widgets/ustad_chat.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ZeeshanAcademyApp());
}

class ZeeshanAcademyApp extends StatelessWidget {
  const ZeeshanAcademyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState()..load(),
      child: MaterialApp(
        title: 'Zeeshan Academy',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const RootShell(),
      ),
    );
  }
}

/// Single-shell navigation that mirrors the React screen switch —
/// the whole app lives inside one glowing background.
class RootShell extends StatelessWidget {
  const RootShell({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();

    if (!app.loaded) {
      return const Scaffold(
        body: AppBackground(
          child: Center(
            child: CircularProgressIndicator(color: AppColors.teal),
          ),
        ),
      );
    }

    final Widget body = switch (app.screen) {
      Screen.welcome => const WelcomeScreen(),
      Screen.diagnostic => const DiagnosticScreen(),
      Screen.results => const ResultsScreen(),
      Screen.roadmap => const RoadmapScreen(),
      Screen.lesson => const LessonScreen(),
    };

    final showChat = app.screen == Screen.results ||
        app.screen == Screen.roadmap ||
        app.screen == Screen.lesson;

    return Scaffold(
      body: AppBackground(child: SafeArea(child: body)),
      floatingActionButton: showChat ? const UstadChatFab() : null,
    );
  }
}
