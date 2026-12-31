import 'package:flutter/material.dart';

import '../../widgets/animated_entry.dart';
import '../../widgets/flasha_card.dart';
import '../../widgets/gradient_background.dart';

class DictionaryScreen extends StatelessWidget {
  const DictionaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Dictionary')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: AnimatedEntry(
              child: FlashaCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.menu_book_rounded, size: 48),
                    const SizedBox(height: 12),
                    Text('Dictionary', style: textTheme.titleLarge),
                    const SizedBox(height: 6),
                    Text(
                      'Search words, definitions, and examples.',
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
