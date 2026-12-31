import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../widgets/animated_entry.dart';
import '../../widgets/flasha_card.dart';
import '../../widgets/gradient_background.dart';

class PracticeScreen extends StatelessWidget {
  const PracticeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Practice')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: AnimatedEntry(
              child: FlashaCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.quiz_rounded, size: 48),
                    const SizedBox(height: 12),
                    Text('Practice & Quiz', style: textTheme.titleLarge),
                    const SizedBox(height: 6),
                    Text(
                      'Test your memory with interactive quizzes.',
                      style: textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: () => context.push('/learning-modes'),
                      icon: const Icon(Icons.school_rounded),
                      label: const Text('Choose Learning Mode'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
