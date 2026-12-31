import 'package:flutter/material.dart';

import '../../widgets/animated_entry.dart';
import '../../widgets/flasha_card.dart';
import '../../widgets/gradient_background.dart';

class FlashcardsScreen extends StatelessWidget {
  const FlashcardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Flashcards')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: AnimatedEntry(
              child: FlashaCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.style_rounded, size: 48),
                    const SizedBox(height: 12),
                    Text('Flashcards', style: textTheme.titleLarge),
                    const SizedBox(height: 6),
                    Text(
                      'Review and master your vocabulary decks.',
                      style: textTheme.bodyMedium,
                      textAlign: TextAlign.center,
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
