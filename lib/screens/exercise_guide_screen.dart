import 'package:flutter/material.dart';

import '../data/exercise_guides.dart';
import '../data/exercise_data.dart';
import '../data/exercise_media.dart';
import '../models/exercise_guide.dart';
import '../widgets/exercise_animation_widget.dart';
import '../widgets/exercise_video_widget.dart';

class ExerciseGuideScreen extends StatelessWidget {
  final String exerciseId;

  const ExerciseGuideScreen({super.key, required this.exerciseId});

  @override
  Widget build(BuildContext context) {
    final guide = exerciseGuideById(exerciseId);
    ExerciseTemplate? exercise;
    for (final item in exerciseDatabase) {
      if (item.stableId == exerciseId) {
        exercise = item;
        break;
      }
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(guide?.exerciseName ?? exercise?.name ?? 'Exercise Guide'),
      ),
      body: guide == null
          ? _UnavailableGuide(
              exerciseId: exerciseId,
              exerciseName: exercise?.name,
            )
          : _GuideContent(guide: guide),
    );
  }
}

class _UnavailableGuide extends StatelessWidget {
  final String exerciseId;
  final String? exerciseName;

  const _UnavailableGuide({required this.exerciseId, this.exerciseName});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.menu_book_outlined, size: 52, color: colors.primary),
              const SizedBox(height: 16),
              Text(
                '${exerciseName ?? 'Exercise'} guide coming soon',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'There is no exercise guide available for this exercise yet. '
                'You can return and continue your workout.',
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
              const SizedBox(height: 8),
              if (exerciseName == null)
                Text(
                  'Exercise reference: $exerciseId',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Return to workout'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GuideContent extends StatelessWidget {
  final ExerciseGuide guide;

  const _GuideContent({required this.guide});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final inset = constraints.maxWidth > 800 ? 40.0 : 16.0;
        return ListView(
          padding: EdgeInsets.fromLTRB(inset, 12, inset, 32),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 850),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Card(
                      color: colors.primaryContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              guide.exerciseName,
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: colors.onPrimaryContainer,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              guide.description,
                              style: TextStyle(
                                color: colors.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _tag(
                                  context,
                                  guide.difficulty.name.toUpperCaseFirst,
                                ),
                                _tag(
                                  context,
                                  guide.category.name.toUpperCaseFirst,
                                ),
                                _tag(
                                  context,
                                  _equipmentLabel(guide.equipmentRequirements),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Primary muscles',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: colors.onPrimaryContainer,
                              ),
                            ),
                            Text(
                              guide.primaryMuscleGroups.join(' · '),
                              style: TextStyle(
                                color: colors.onPrimaryContainer,
                              ),
                            ),
                            if (guide.secondaryMuscleGroups.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                'Secondary muscles',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: colors.onPrimaryContainer,
                                ),
                              ),
                              Text(
                                guide.secondaryMuscleGroups.join(' · '),
                                style: TextStyle(
                                  color: colors.onPrimaryContainer,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    _demonstration(context, guide),
                    const SizedBox(height: 12),
                    _section(
                      context,
                      title: 'Step-by-step',
                      icon: Icons.format_list_numbered,
                      child: Column(
                        children: [
                          for (
                            var index = 0;
                            index < guide.instructions.length;
                            index++
                          )
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CircleAvatar(
                                    radius: 14,
                                    backgroundColor: colors.primaryContainer,
                                    child: Text(
                                      '${index + 1}',
                                      style: TextStyle(
                                        color: colors.primary,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 11),
                                  Expanded(
                                    child: Text(guide.instructions[index]),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (guide.formCues.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      _bulletSection(
                        context,
                        title: 'Form cues',
                        icon: Icons.checklist_rounded,
                        items: guide.formCues,
                      ),
                    ],
                    const SizedBox(height: 12),
                    _section(
                      context,
                      title: 'Breathing',
                      icon: Icons.air,
                      child: Text(guide.breathingInstructions),
                    ),
                    const SizedBox(height: 12),
                    _bulletSection(
                      context,
                      title: 'Common mistakes',
                      icon: Icons.error_outline,
                      items: guide.commonMistakes,
                    ),
                    const SizedBox(height: 12),
                    _bulletSection(
                      context,
                      title: 'Safety tips',
                      icon: Icons.shield_outlined,
                      items: guide.safetyTips,
                    ),
                    if (guide.alternativeExerciseIds.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      _section(
                        context,
                        title: 'Alternative exercises',
                        icon: Icons.swap_horiz,
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            for (final id in guide.alternativeExerciseIds)
                              Chip(
                                avatar: const Icon(
                                  Icons.fitness_center,
                                  size: 16,
                                ),
                                label: Text(
                                  exerciseGuidesById[id]?.exerciseName ?? id,
                                ),
                                backgroundColor: colors.surfaceContainerHighest,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _demonstration(BuildContext context, ExerciseGuide guide) {
    if (guide.hasVerifiedVideoMetadata) {
      return ExerciseVideoWidget(guide: guide);
    }
    final datasetMatch = openExerciseMediaByFitTrackId[guide.exerciseId];
    if (datasetMatch != null) {
      return _DatasetExerciseGif(
        exerciseId: guide.exerciseId,
        assetPath: datasetMatch.assetPath,
      );
    }
    if (ExerciseAnimationWidget.supportsExerciseId(guide.exerciseId)) {
      return ExerciseAnimationWidget(exerciseId: guide.exerciseId);
    }
    final colors = Theme.of(context).colorScheme;
    const label = 'Demonstration coming soon';
    const detail =
        'A clear visual demonstration will be added here when one is ready.';
    return Card(
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 180),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [colors.primaryContainer.withOpacity(.8), colors.surface],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.movie_creation_outlined,
              size: 42,
              color: colors.primary,
            ),
            const SizedBox(height: 10),
            Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              detail,
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: colors.primary),
                const SizedBox(width: 9),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }

  Widget _bulletSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required List<String> items,
  }) => _section(
    context,
    title: title,
    icon: icon,
    child: Column(
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.circle,
                  size: 7,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(item)),
              ],
            ),
          ),
      ],
    ),
  );

  Widget _tag(BuildContext context, String label) => Chip(
    label: Text(label),
    backgroundColor: Theme.of(context).colorScheme.surface.withOpacity(.65),
    visualDensity: VisualDensity.compact,
  );

  String _equipmentLabel(ExerciseEquipment equipment) => switch (equipment) {
    ExerciseEquipment.unknown => 'Equipment not specified',
    ExerciseEquipment.barbell => 'Barbell',
    ExerciseEquipment.dumbbell => 'Dumbbells',
    ExerciseEquipment.machine => 'Machine',
    ExerciseEquipment.cable => 'Cable machine',
    ExerciseEquipment.bodyweight => 'Bodyweight',
    ExerciseEquipment.kettlebell => 'Kettlebell',
    ExerciseEquipment.resistanceBand => 'Resistance band',
  };
}

class _DatasetExerciseGif extends StatefulWidget {
  final String exerciseId;
  final String assetPath;

  const _DatasetExerciseGif({
    required this.exerciseId,
    required this.assetPath,
  });

  @override
  State<_DatasetExerciseGif> createState() => _DatasetExerciseGifState();
}

class _DatasetExerciseGifState extends State<_DatasetExerciseGif> {
  bool _failed = false;

  @override
  void didUpdateWidget(covariant _DatasetExerciseGif oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.assetPath != widget.assetPath) _failed = false;
  }

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      return ExerciseAnimationWidget(exerciseId: widget.exerciseId);
    }
    final colors = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.play_circle_outline,
                  color: colors.primary,
                  size: 20,
                ),
                const SizedBox(width: 7),
                Text(
                  'Exercise demonstration',
                  style: TextStyle(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            AspectRatio(
              aspectRatio: 1.58,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: ColoredBox(
                  color: colors.surfaceContainerHighest,
                  child: Image.asset(
                    widget.assetPath,
                    fit: BoxFit.contain,
                    alignment: Alignment.center,
                    excludeFromSemantics: true,
                    frameBuilder:
                        (context, child, frame, wasSynchronouslyLoaded) {
                          if (wasSynchronouslyLoaded || frame != null)
                            return child;
                          return const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          );
                        },
                    errorBuilder: (context, error, stackTrace) {
                      if (!_failed) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted) setState(() => _failed = true);
                        });
                      }
                      return const Center(
                        child: Icon(Icons.image_not_supported_outlined),
                      );
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Open Exercises Dataset',
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

extension on String {
  String get toUpperCaseFirst =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';
}
