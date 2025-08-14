
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/progress_service.dart';

class ExerciseScreen extends StatefulWidget {
  const ExerciseScreen({super.key});

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  final _progress = ProgressService();
  int _index = 0;
  int _score = 0;
  late Lesson _lesson;
  late Script _script;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    _lesson = args['lesson'];
    _script = args['script'];
  }

  void _next() async {
    if (_index < _lesson.exercises.length - 1) {
      setState(()=> _index++);
    } else {
      await _progress.addXP(_lesson.xpReward);
      await _progress.setCompleted(_lesson.id, true);
      if (!mounted) return;
      showDialog(context: context, builder: (_) => AlertDialog(
        title: const Text("Świetnie!"),
        content: Text("Zakończono: ${_lesson.title}\nZyskano XP: ${_lesson.xpReward}"),
        actions: [
          FilledButton(onPressed: () => Navigator.of(context).pop(), child: const Text("OK")),
        ],
      )).then((_) => Navigator.of(context).pop());
    }
  }

  @override
  Widget build(BuildContext context) {
    final ex = _lesson.exercises[_index];
    return Scaffold(
      appBar: AppBar(title: Text("Ćwiczenie ${_index+1}/${_lesson.exercises.length}")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _buildExercise(ex),
      ),
    );
  }

  Widget _buildExercise(Exercise ex) {
    switch (ex.type) {
      case ExerciseType.multipleChoice:
        return _buildMultipleChoice(ex);
      case ExerciseType.match:
        return _buildMatch(ex);
      case ExerciseType.typeIn:
        return _buildTypeIn(ex);
    }
  }

  Widget _buildMultipleChoice(Exercise ex) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(ex.promptPl, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        ...List.generate(ex.options.length, (i) {
          final opt = ex.options[i];
          return Card(
            child: ListTile(
              title: Text(opt.byScript(_script)),
              subtitle: Text(opt.pl),
              onTap: () {
                final correct = i == ex.correctIndex;
                setState(()=> _score += correct ? 1 : 0);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(correct ? "Dobrze!" : "Nie, spróbuj dalej."),
                  duration: const Duration(milliseconds: 800),
                ));
                _next();
              },
            ),
          );
        }),
      ],
    );
  }

  // Minimalny tryb dopasowania: pokazuje listę słów i tłumaczeń do kliknięcia w pary
  int? _selectedA;
  int _matched = 0;
  List<int> _matchedB = [];

  Widget _buildMatch(Exercise ex) {
    _matchedB = _matchedB.take(ex.options.length).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(ex.promptPl, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: ex.options.length,
                  itemBuilder: (context, i) {
                    final opt = ex.options[i];
                    final selected = _selectedA == i;
                    return Card(
                      child: ListTile(
                        title: Text(opt.byScript(_script)),
                        onTap: () => setState(() => _selectedA = i),
                        selected: selected,
                      ),
                    );
                  },
                ),
              ),
              const VerticalDivider(width: 1),
              Expanded(
                child: ListView.builder(
                  itemCount: ex.options.length,
                  itemBuilder: (context, j) {
                    final opt = ex.options[j];
                    final matched = _matchedB.contains(j);
                    return Card(
                      color: matched ? Colors.green.shade100 : null,
                      child: ListTile(
                        title: Text(opt.pl),
                        onTap: () {
                          if (_selectedA == null || matched) return;
                          if (_selectedA == j) {
                            setState(() {
                              _matchedB.add(j);
                              _matched++;
                              _score++;
                              _selectedA = null;
                            });
                            if (_matched == ex.options.length) {
                              _next();
                            }
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                              content: Text("To nie ta para."),
                              duration: Duration(milliseconds: 700),
                            ));
                          }
                        },
                      ),
                    );
                  },
                ),
              )
            ],
          ),
        ),
      ],
    );
  }

  final _controller = TextEditingController();

  Widget _buildTypeIn(Exercise ex) {
    final answer = ex.options[ex.correctIndex].byScript(_script);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(ex.promptPl, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        TextField(
          controller: _controller,
          decoration: const InputDecoration(labelText: "Wpisz odpowiedź w wybranym alfabecie"),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: () {
            if (_controller.text.trim() == answer) {
              setState(()=> _score++);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Dobrze!")));
              _next();
            } else {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Oczekiwano: $answer")));
            }
          },
          child: const Text("Sprawdź"),
        )
      ],
    );
  }
}
