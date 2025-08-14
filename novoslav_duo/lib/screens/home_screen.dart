
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../models/models.dart';
import '../services/progress_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _progress = ProgressService();
  Script _script = Script.latin;
  int _xp = 0;
  List<Lesson> _lessons = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = await _progress.getScript();
    final xp = await _progress.getXP();
    final raw = await rootBundle.loadString('assets/data/lessons.json');
    final data = CourseData.fromJson(json.decode(raw));
    setState(() {
      _script = s;
      _xp = xp;
      _lessons = data.lessons;
    });
  }

  Future<bool> _isCompleted(String id) => _progress.isCompleted(id);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Novoslav — kurs"),
        actions: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Center(child: Text("XP: $_xp", style: const TextStyle(fontWeight: FontWeight.bold))),
          )
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: _lessons.length,
        itemBuilder: (context, i) {
          final lesson = _lessons[i];
          return FutureBuilder<bool>(
            future: _isCompleted(lesson.id),
            builder: (context, snap) {
              final done = snap.data ?? false;
              return Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text("${i+1}")),
                  title: Text(lesson.title),
                  subtitle: Text("Słów: ${lesson.vocab.length} · XP: ${lesson.xpReward}"),
                  trailing: Icon(done ? Icons.check_circle : Icons.play_circle_outline),
                  onTap: () => Navigator.of(context).pushNamed('/lesson', arguments: {
                    'lesson': lesson,
                    'script': _script,
                  }).then((_) => _load()),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          // allow changing script quickly
          final s = await showDialog<Script>(context: context, builder: (_) {
            Script temp = _script;
            return AlertDialog(
              title: const Text("Wybierz alfabet"),
              content: StatefulBuilder(
                builder: (context, setStateSB) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RadioListTile(
                      value: Script.latin,
                      groupValue: temp,
                      onChanged: (v){ setStateSB(()=> temp = v!); },
                      title: const Text("Łaciński"),
                    ),
                    RadioListTile(
                      value: Script.cyrillic,
                      groupValue: temp,
                      onChanged: (v){ setStateSB(()=> temp = v!); },
                      title: const Text("Cyrylica"),
                    ),
                    RadioListTile(
                      value: Script.hebrew,
                      groupValue: temp,
                      onChanged: (v){ setStateSB(()=> temp = v!); },
                      title: const Text("Hebrajski"),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: ()=> Navigator.pop(context), child: const Text("Anuluj")),
                FilledButton(onPressed: ()=> Navigator.pop(context, temp), child: const Text("OK"))
              ],
            );
          });
          if (s != null) {
            await _progress.setScript(s);
            setState(()=> _script = s);
          }
        },
        label: const Text("Alfabet"),
        icon: const Icon(Icons.translate),
      ),
    );
  }
}
