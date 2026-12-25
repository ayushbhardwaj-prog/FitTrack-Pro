import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fittrack_pro/data/exercise_data.dart';
import 'package:fittrack_pro/data/exercise_guides.dart';
import 'package:fittrack_pro/models/exercise_guide.dart';
import 'package:fittrack_pro/screens/exercise_guide_screen.dart';
import 'package:fittrack_pro/widgets/exercise_animation_widget.dart';
import 'package:fittrack_pro/widgets/exercise_video_widget.dart';

void main() {
  test('guide lookup resolves stable exercise IDs', () {
    expect(
      exerciseDatabase.map((exercise) => exercise.stableId).toSet(),
      hasLength(exerciseDatabase.length),
    );
    final guide = exerciseGuideById('hammer_curl');
    expect(guide, isNotNull);
    expect(guide!.exerciseName, 'Hammer Curl');
    expect(guide.exerciseId, 'hammer_curl');
  });

  test(
    'every database exercise receives a guide and unknown IDs return null',
    () {
      final legacyExercise = exerciseDatabase.firstWhere(
        (exercise) => exercise.name == 'Flat Dumbbell Press',
      );
      expect(exerciseGuideById(legacyExercise.stableId), isNotNull);
      expect(exerciseGuideById('not_an_exercise'), isNull);
      expect(exerciseGuideById(null), isNull);
    },
  );

  test('all guides map to actual exercises with matching metadata', () {
    expect(exerciseGuides, hasLength(exerciseDatabase.length));
    expect(
      exerciseGuides.map((guide) => guide.exerciseId).toSet(),
      hasLength(exerciseGuides.length),
    );

    for (final guide in exerciseGuides) {
      final exercise = exerciseDatabase.firstWhere(
        (item) => item.stableId == guide.exerciseId,
      );
      expect(guide.exerciseName, exercise.name);
      expect(guide.equipmentRequirements, exercise.equipment);
      expect(guide.instructions, isNotEmpty);
      expect(guide.breathingInstructions, isNotEmpty);
      expect(guide.commonMistakes, isNotEmpty);
      expect(guide.safetyTips, isNotEmpty);
      for (final alternativeId in guide.alternativeExerciseIds) {
        expect(
          exerciseDatabase.any((item) => item.stableId == alternativeId),
          isTrue,
        );
      }
    }
  });

  test(
    'animation references are only set for supported vector demonstrations',
    () {
      for (final guide in exerciseGuides) {
        expect(
          guide.animationAssetPath,
          guide.exerciseId == 'barbell_curl'
              ? 'assets/3d/exercises/barbell_curl.glb'
              : isNull,
        );
        expect(guide.videoUrl, isNull);
        final animated = ExerciseAnimationWidget.supportsExerciseId(
          guide.exerciseId,
        );
        expect(
          guide.mediaType,
          animated
              ? ExerciseGuideMediaType.loopingAnimation
              : ExerciseGuideMediaType.none,
        );
        expect(guide.hasDemonstration, animated);
      }
    },
  );

  test('every exercise selects an exercise-specific animation', () {
    expect(
      ExerciseAnimationWidget.supportedExerciseIds,
      hasLength(exerciseDatabase.length),
    );
    for (final id in ExerciseAnimationWidget.supportedExerciseIds) {
      expect(exerciseGuideById(id), isNotNull);
      expect(
        exerciseGuideById(id)!.mediaType,
        ExerciseGuideMediaType.loopingAnimation,
      );
    }
  });

  test(
    'no unverified video metadata is registered; invalid source metadata is rejected',
    () {
      expect(
        exerciseGuides.where((guide) => guide.hasVerifiedVideoMetadata),
        isEmpty,
      );
      for (final guide in exerciseGuides) {
        expect(guide.videoUrl, isNull);
        expect(guide.mediaType, ExerciseGuideMediaType.loopingAnimation);
      }
      final invalid = ExerciseGuide(
        exerciseId: 'bench_press',
        exerciseName: 'Bench Press',
        description: 'Video validation fixture.',
        primaryMuscleGroups: const ['Chest'],
        secondaryMuscleGroups: const [],
        equipmentRequirements: ExerciseEquipment.barbell,
        difficulty: ExerciseDifficulty.intermediate,
        category: ExerciseCategory.compound,
        instructions: const ['Set up.'],
        breathingInstructions: 'Breathe steadily.',
        commonMistakes: const ['Rushing.'],
        safetyTips: const ['Use control.'],
        videoUrl: 'not-a-valid-url',
        mediaType: ExerciseGuideMediaType.mp4Video,
      );
      expect(invalid.hasVerifiedVideoMetadata, isFalse);
    },
  );

  testWidgets('animation controls play, pause, replay, and slow motion', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ExerciseAnimationWidget(exerciseId: 'hammer_curl'),
      ),
    );
    expect(find.text('Demonstration available'), findsOneWidget);
    expect(find.byTooltip('Pause animation'), findsOneWidget);

    await tester.tap(find.byTooltip('Pause animation'));
    await tester.pump();
    expect(find.byTooltip('Play animation'), findsOneWidget);

    await tester.tap(find.byTooltip('Play animation'));
    await tester.pump();
    expect(find.byTooltip('Pause animation'), findsOneWidget);

    await tester.tap(find.byTooltip('Replay animation'));
    await tester.pump();
    expect(find.byTooltip('Pause animation'), findsOneWidget);

    await tester.tap(find.text('Slow motion'));
    await tester.pump();
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isTrue,
    );
  });

  testWidgets(
    'guide details render with the available animation and instructions',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: ExerciseGuideScreen(exerciseId: 'bench_press')),
      );
      expect(find.text('Bench Press'), findsNWidgets(2));
      expect(find.text('Exercise demonstration'), findsOneWidget);
      expect(find.text('Step-by-step'), findsOneWidget);
      expect(find.text('Breathing'), findsOneWidget);
    },
  );

  testWidgets('premium prototype poses render in light and dark themes', (
    tester,
  ) async {
    for (final brightness in [Brightness.light, Brightness.dark]) {
      for (final exerciseId in ['barbell_curl', 'squat', 'bench_press']) {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.blue,
                brightness: brightness,
              ),
            ),
            home: ExerciseAnimationWidget(exerciseId: exerciseId),
          ),
        );
        await tester.pump(const Duration(milliseconds: 350));
        expect(
          find.byKey(const ValueKey('exercise-animation-canvas')),
          findsOneWidget,
        );
      }
    }
  });

  testWidgets(
    'prototype animations respect reduced motion and route ticker state',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: ExerciseAnimationWidget(exerciseId: 'squat'),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Reduced motion enabled'), findsOneWidget);

      await tester.pumpWidget(
        const MaterialApp(
          home: TickerMode(
            enabled: false,
            child: ExerciseAnimationWidget(exerciseId: 'bench_press'),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Animation paused off screen'), findsOneWidget);
    },
  );

  testWidgets('missing guide displays a friendly return option in dark theme', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.dark,
          ),
        ),
        home: const ExerciseGuideScreen(exerciseId: 'not_an_exercise'),
      ),
    );
    expect(find.text('Exercise guide coming soon'), findsOneWidget);
    expect(find.text('Return to workout'), findsOneWidget);
  });

  testWidgets('invalid video source displays an error and animation fallback', (
    tester,
  ) async {
    const invalid = ExerciseGuide(
      exerciseId: 'bench_press',
      exerciseName: 'Bench Press',
      description: 'Video validation fixture.',
      primaryMuscleGroups: ['Chest'],
      secondaryMuscleGroups: [],
      equipmentRequirements: ExerciseEquipment.barbell,
      difficulty: ExerciseDifficulty.intermediate,
      category: ExerciseCategory.compound,
      instructions: ['Set up.'],
      breathingInstructions: 'Breathe steadily.',
      commonMistakes: ['Rushing.'],
      safetyTips: ['Use control.'],
      videoUrl: 'not-a-valid-url',
      mediaType: ExerciseGuideMediaType.mp4Video,
    );
    await tester.pumpWidget(
      MaterialApp(home: ExerciseVideoWidget(guide: invalid)),
    );
    await tester.pump();
    expect(find.text('Video unavailable'), findsOneWidget);
    expect(find.text('Demonstration available'), findsOneWidget);
  });
}
