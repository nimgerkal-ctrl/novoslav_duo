
import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/progress_service.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  Script _selected = Script.latin;
  final _progress = ProgressService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Text("Novoslav — wybierz alfabet", style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 16),
              Wrap(
                spacing: 12, children: [
                  ChoiceChip(
                    label: const Text("Łaciński"),
                    selected: _selected == Script.latin,
                    onSelected: (_) => setState(()=> _selected = Script.latin),
                  ),
                  ChoiceChip(
                    label: const Text("Cyrylica"),
                    selected: _selected == Script.cyrillic,
                    onSelected: (_) => setState(()=> _selected = Script.cyrillic),
                  ),
                  ChoiceChip(
                    label: const Text("Hebrajski"),
                    selected: _selected == Script.hebrew,
                    onSelected: (_) => setState(()=> _selected = Script.hebrew),
                  ),
                ],
              ),
              const Spacer(),
              Center(
                child: FilledButton.icon(
                  icon: const Icon(Icons.play_arrow),
                  label: const Text("Zaczynamy"),
                  onPressed: () async {
                    await _progress.setScript(_selected);
                    if (context.mounted) {
                      Navigator.of(context).pushReplacementNamed('/home');
                    }
                  },
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
