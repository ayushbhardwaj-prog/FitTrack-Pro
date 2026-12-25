import 'package:flutter/material.dart';

import '../widgets/exercise_3d_viewer.dart';

class ExerciseStudioScreen extends StatelessWidget {
  final Widget characterPreview;

  const ExerciseStudioScreen({
    super.key,
    this.characterPreview = const Exercise3DViewer(),
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('3D Exercise Studio')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Text(
                      'COMING SOON',
                      style: TextStyle(
                        color: colors.primary,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                        letterSpacing: .8,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'A new way to learn every movement.',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Interactive 3D exercise demonstrations are under development. The character preview below is in a neutral pose, not an exercise demonstration.',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 22),
                characterPreview,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
