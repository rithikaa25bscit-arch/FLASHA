import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../widgets/animated_entry.dart';
import '../../widgets/flasha_card.dart';
import '../../widgets/gradient_background.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final user = ref.watch(authViewModelProvider).valueOrNull;

    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Settings')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                AnimatedEntry(
                  child: FlashaCard(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: AppTheme.accentGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.person_rounded,
                          color: Colors.white,
                        ),
                      ),
                      title: Text(
                        user == null
                            ? 'Not signed in'
                            : (user.email ?? user.displayName ?? 'Guest'),
                        style: textTheme.titleMedium,
                      ),
                      subtitle: Text(
                        user?.uid == 'guest'
                            ? 'Offline Guest Session'
                            : (user != null ? 'Signed In' : 'Tap to sign in'),
                        style: textTheme.bodyMedium,
                      ),
                      trailing: user == null
                          ? TextButton(
                              onPressed: () => context.push('/login'),
                              child: const Text('Sign In'),
                            )
                          : TextButton(
                              onPressed: () async {
                                await ref
                                    .read(authViewModelProvider.notifier)
                                    .signOut();
                                if (context.mounted) {
                                  context.go('/login');
                                }
                              },
                              child: const Text('Logout'),
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                AnimatedEntry(
                  delayMs: 60,
                  child: FlashaCard(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: AppTheme.accentGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.palette_rounded,
                          color: Colors.white,
                        ),
                      ),
                      title: Text('Theme', style: textTheme.titleMedium),
                      subtitle: Text(
                        'Material 3 Light & Dark (System)',
                        style: textTheme.bodyMedium,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                AnimatedEntry(
                  delayMs: 120,
                  child: FlashaCard(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: AppTheme.accentGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.info_rounded,
                          color: Colors.white,
                        ),
                      ),
                      title: Text('About FLASHA', style: textTheme.titleMedium),
                      subtitle: Text(
                        'Version 1.0.0',
                        style: textTheme.bodyMedium,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
