import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../widgets/flasha_card.dart';

class QuickShortcutsRow extends StatelessWidget {
  const QuickShortcutsRow({
    super.key,
    required this.onFlashcardsTap,
    required this.onDictionaryTap,
    required this.onQuizTap,
  });

  final VoidCallback onFlashcardsTap;
  final VoidCallback onDictionaryTap;
  final VoidCallback onQuizTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ShortcutTile(
            icon: Icons.style_rounded,
            label: 'Flashcards',
            onTap: onFlashcardsTap,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ShortcutTile(
            icon: Icons.menu_book_rounded,
            label: 'Dictionary',
            onTap: onDictionaryTap,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ShortcutTile(
            icon: Icons.quiz_rounded,
            label: 'Quiz',
            onTap: onQuizTap,
          ),
        ),
      ],
    );
  }
}

class _ShortcutTile extends StatelessWidget {
  const _ShortcutTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return FlashaCard(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: AppTheme.accentGradient,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: textTheme.titleMedium?.copyWith(fontSize: 13),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
