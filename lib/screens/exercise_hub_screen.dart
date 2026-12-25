import 'package:flutter/material.dart';

import 'exercise_library_screen.dart';
import 'exercise_studio_screen.dart';
import 'suggest_exercise_screen.dart';

class ExerciseHubScreen extends StatelessWidget {
  const ExerciseHubScreen({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Exercise Hub')),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 760;
          final cards = [
            _HubOptionCard(
              icon: Icons.menu_book_rounded,
              title: 'Exercise Library',
              description:
                  'Browse all 109 exercises, explore muscle groups and open detailed guides with animated demonstrations.',
              status: 'Available',
              available: true,
              onTap: () => _open(context, const ExerciseLibraryScreen()),
            ),
            _HubOptionCard(
              icon: Icons.view_in_ar_rounded,
              title: '3D Exercise Studio',
              description:
                  'Interactive 3D exercise demonstrations are under development.',
              status: 'Coming Soon',
              available: false,
              onTap: () => _open(context, const ExerciseStudioScreen()),
            ),
            _HubOptionCard(
              icon: Icons.lightbulb_outline_rounded,
              title: 'Suggest an Exercise',
              description:
                  'Request an exercise you would like to see added to FitTrack Pro.',
              status: 'Available',
              available: true,
              onTap: () => _open(context, const SuggestExerciseScreen()),
            ),
          ];
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1050),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Train with confidence',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Browse demonstrations, preview what is coming to 3D training or suggest a new exercise.',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (wide)
                      Row(
                        children: [
                          for (
                            var index = 0;
                            index < cards.length;
                            index++
                          ) ...[
                            if (index > 0) const SizedBox(width: 16),
                            Expanded(child: cards[index]),
                          ],
                        ],
                      )
                    else
                      Column(
                        children: [
                          for (final card in cards) ...[
                            card,
                            const SizedBox(height: 14),
                          ],
                        ],
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _HubOptionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String status;
  final bool available;
  final VoidCallback onTap;

  const _HubOptionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.status,
    required this.available,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 250),
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            border: Border.all(color: colors.primary.withValues(alpha: .2)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: colors.primaryContainer,
                    foregroundColor: colors.primary,
                    child: Icon(icon, size: 27),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: available
                          ? colors.primaryContainer
                          : colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        color: available
                            ? colors.primary
                            : colors.onSurfaceVariant,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                description,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Text(
                    title == 'Suggest an Exercise'
                        ? 'Send a suggestion'
                        : available
                        ? 'Explore library'
                        : 'View preview',
                    style: TextStyle(
                      color: colors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(Icons.arrow_forward, size: 18, color: colors.primary),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
