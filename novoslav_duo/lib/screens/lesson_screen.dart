
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/progress_service.dart';

class LessonScreen extends StatelessWidget {
  const LessonScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    final Lesson lesson = args['lesson'];
    final Script script = args['script'];

    return Scaffold(
      appBar: AppBar(title: Text(lesson.title)),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Słownictwo", style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                childAspectRatio: 3.0,
                children: lesson.vocab.map((c) => Card(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(c.byScript(script), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text(c.pl, style: const TextStyle(fontSize: 14, fontStyle: FontStyle.italic)),
                      ],
                    ),
                  ),
                )).toList(),
              ),
            ),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).pushNamed('/exercise', arguments: {
                'lesson': lesson,
                'script': script,
              }),
              icon: const Icon(Icons.quiz),
              label: const Text("Ćwiczenia"),
            ),
          ],
        ),
      ),
    );
  }
}
