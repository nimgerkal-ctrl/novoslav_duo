
import 'package:flutter/material.dart';
import 'models/models.dart';
import 'screens/onboarding_screen.dart';
import 'screens/home_screen.dart';
import 'screens/lesson_screen.dart';
import 'screens/exercise_screen.dart';
import 'services/progress_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NovoslavApp());
}

class NovoslavApp extends StatefulWidget {
  const NovoslavApp({super.key});

  @override
  State<NovoslavApp> createState() => _NovoslavAppState();
}

class _NovoslavAppState extends State<NovoslavApp> {
  final _progress = ProgressService();
  Script? _script;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = await _progress.getScript();
    setState(() => _script = s);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      useMaterial3: true,
      colorSchemeSeed: const Color(0xFF3A7D44),
    );
    return MaterialApp(
      title: 'Novoslav Duo',
      theme: theme,
      debugShowCheckedModeBanner: false,
      routes: {
        '/': (_) => _script == null ? const SizedBox() : const HomeOrOnboard(),
        '/onboarding': (_) => const OnboardingScreen(),
        '/home': (_) => const HomeScreen(),
        '/lesson': (_) => const LessonScreen(),
        '/exercise': (_) => const ExerciseScreen(),
      },
      initialRoute: '/',
    );
  }
}

class HomeOrOnboard extends StatefulWidget {
  const HomeOrOnboard({super.key});

  @override
  State<HomeOrOnboard> createState() => _HomeOrOnboardState();
}

class _HomeOrOnboardState extends State<HomeOrOnboard> {
  final _progress = ProgressService();
  Script? _script;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = await _progress.getScript();
    setState(()=> _script = s);
  }

  @override
  Widget build(BuildContext context) {
    if (_script == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return _script == Script.latin || _script == Script.cyrillic || _script == Script.hebrew
        ? const HomeScreen()
        : const OnboardingScreen();
  }
}
