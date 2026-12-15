import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fittrack_pro/models/exercise.dart';
import 'package:fittrack_pro/models/exercise_set.dart';
import 'package:fittrack_pro/models/workout_plan.dart';
import 'package:fittrack_pro/models/workout_session.dart';
import 'package:fittrack_pro/providers/workout_provider.dart';
import 'package:fittrack_pro/screens/guided_workout_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('planned sets use the active session and existing workout history', () async {
    SharedPreferences.setMockInitialValues({});
    final provider = WorkoutProvider();
    while (provider.isInitializing) {
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }

    const plannedDay = PlannedWorkoutDay(
      dayName: 'Monday',
      title: 'Push',
      estimatedDurationMinutes: 45,
      exercises: [
        PlannedExercise(
          name: 'Bench Press',
          muscleGroup: 'Chest',
          targetSets: 2,
          targetReps: '8-10',
          restSeconds: 90,
        ),
      ],
    );

    expect(provider.startPlannedWorkout(plannedDay, planTitle: 'Strength Development Plan'), isTrue);
    expect(provider.startPlannedWorkout(plannedDay, planTitle: 'Strength Development Plan'), isFalse);
    expect(provider.startWorkout('Manual chest'), isFalse);
    expect(provider.currentWorkout!.exercises.single.sets, isEmpty);

    provider.addSetToExercise(0, ExerciseSet(weight: 62.5, reps: 10));
    expect(provider.currentWorkout!.exercises.single.sets.single.weight, 62.5);
    expect(provider.isPlannedWorkoutComplete, isFalse);

    provider.addSetToExercise(0, ExerciseSet(weight: 65, reps: 8));
    expect(provider.isPlannedWorkoutComplete, isTrue);
    await provider.finishWorkout();

    expect(provider.currentWorkout, isNull);
    expect(provider.workoutHistory, hasLength(1));
    final reloaded = await provider.storage.loadHistory();
    expect(reloaded, hasLength(1));
    expect(reloaded.single.exercises.single.sets.map((set) => set.weight), [62.5, 65]);
    expect(reloaded.single.exercises.single.sets.map((set) => set.reps), [10, 8]);
    expect(reloaded.single.completed, isTrue);
    provider.dispose();
  });

  test('rest days cannot start a planned workout', () async {
    SharedPreferences.setMockInitialValues({});
    final provider = WorkoutProvider();
    while (provider.isInitializing) {
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
    const restDay = PlannedWorkoutDay(
      dayName: 'Sunday',
      title: 'Rest & Recovery',
      exercises: [],
      estimatedDurationMinutes: 0,
      isRestDay: true,
    );
    expect(provider.startPlannedWorkout(restDay, planTitle: 'General Fitness Plan'), isFalse);
    expect(provider.currentWorkout, isNull);
    provider.dispose();
  });

  test('early termination stores completed counts and actual sets exactly once', () async {
    SharedPreferences.setMockInitialValues({});
    final provider = WorkoutProvider();
    while (provider.isInitializing) {
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
    const plannedDay = PlannedWorkoutDay(
      dayName: 'Monday',
      title: 'Upper Body',
      estimatedDurationMinutes: 45,
      exercises: [
        PlannedExercise(name: 'Bench Press', muscleGroup: 'Chest', targetSets: 2, targetReps: '8-10', restSeconds: 90),
        PlannedExercise(name: 'Dumbbell Row', muscleGroup: 'Back', targetSets: 1, targetReps: '10-12', restSeconds: 60),
        PlannedExercise(name: 'Shoulder Press', muscleGroup: 'Shoulders', targetSets: 2, targetReps: '8-10', restSeconds: 90),
      ],
    );
    expect(provider.startPlannedWorkout(plannedDay, planTitle: 'General Fitness Plan'), isTrue);

    provider.addSetToExercise(0, ExerciseSet(weight: 70, reps: 8));
    provider.addSetToExercise(0, ExerciseSet(weight: 72.5, reps: 7));
    provider.addSetToExercise(1, ExerciseSet(weight: 30, reps: 10));
    provider.addSetToExercise(2, ExerciseSet(weight: 20, reps: 8));

    await provider.finishWorkout();
    expect(provider.currentWorkout, isNotNull, reason: 'Normal finish must reject an incomplete plan.');
    expect(provider.workoutHistory, isEmpty);

    expect(await provider.endPlannedWorkoutEarly(), isTrue);
    expect(await provider.endPlannedWorkoutEarly(), isFalse);
    expect(provider.currentWorkout, isNull);
    expect(provider.workoutHistory, hasLength(1));
    final partial = provider.workoutHistory.single;
    expect(partial.endedEarly, isTrue);
    expect(partial.completedExercises, 2);
    expect(partial.expectedExerciseCount, 3);
    expect(partial.totalSets, 4);
    expect(partial.expectedSetCount, 5);
    expect(partial.totalVolume, 70 * 8 + 72.5 * 7 + 30 * 10 + 20 * 8);

    final reloaded = await provider.storage.loadHistory();
    expect(reloaded, hasLength(1));
    expect(reloaded.single.endedEarly, isTrue);
    expect(reloaded.single.completedExercises, 2);
    expect(reloaded.single.expectedExerciseCount, 3);
    expect(reloaded.single.exercises.last.sets, hasLength(1));
    provider.dispose();
  });

  test('planned workout can end before any set is completed', () async {
    SharedPreferences.setMockInitialValues({});
    final provider = WorkoutProvider();
    while (provider.isInitializing) {
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
    const plannedDay = PlannedWorkoutDay(
      dayName: 'Friday',
      title: 'Legs',
      estimatedDurationMinutes: 30,
      exercises: [
        PlannedExercise(name: 'Squat', muscleGroup: 'Legs', targetSets: 3, targetReps: '5-8', restSeconds: 120),
      ],
    );
    expect(provider.startPlannedWorkout(plannedDay, planTitle: 'Strength Development Plan'), isTrue);
    expect(await provider.endPlannedWorkoutEarly(), isTrue);
    final saved = provider.workoutHistory.single;
    expect(saved.endedEarly, isTrue);
    expect(saved.completedExercises, 0);
    expect(saved.totalSets, 0);
    expect(saved.totalVolume, 0);
    expect(saved.expectedExerciseCount, 1);
    expect(saved.expectedSetCount, 3);
    provider.dispose();
  });

  test('manual workout finish still saves once and old session JSON remains valid', () async {
    SharedPreferences.setMockInitialValues({});
    final provider = WorkoutProvider();
    while (provider.isInitializing) {
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
    expect(provider.startWorkout('Chest'), isTrue);
    expect(provider.startWorkout('Back'), isFalse);
    provider.addExercise(Exercise(workoutDay: 'Chest', name: 'Bench Press', sets: []));
    provider.addSetToExercise(0, ExerciseSet(weight: 80, reps: 8));
    await provider.finishWorkout();
    await provider.finishWorkout();
    expect(provider.workoutHistory, hasLength(1));
    expect(provider.workoutHistory.single.endedEarly, isFalse);
    expect(provider.workoutHistory.single.completedExercises, 1);

    final oldSession = WorkoutSession.fromJson({
      'day': 'Chest',
      'date': DateTime(2024).toIso8601String(),
      'startTime': DateTime(2024).toIso8601String(),
      'completed': true,
      'caloriesBurned': 0,
      'exercises': <dynamic>[],
    });
    expect(oldSession.endedEarly, isFalse);
    expect(oldSession.completedExerciseCount, isNull);
    expect(oldSession.expectedExerciseCount, 0);
    provider.dispose();
  });

  testWidgets('guided workout validates, progresses, and completes its session', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final provider = WorkoutProvider();
    for (var attempt = 0; provider.isInitializing && attempt < 100; attempt++) {
      await tester.pump(const Duration(milliseconds: 10));
    }
    addTearDown(provider.dispose);

    const plannedDay = PlannedWorkoutDay(
      dayName: 'Monday',
      title: 'Upper Body',
      estimatedDurationMinutes: 45,
      exercises: [
        PlannedExercise(
          name: 'Bench Press',
          muscleGroup: 'Chest',
          targetSets: 2,
          targetReps: '8-10',
          restSeconds: 90,
        ),
        PlannedExercise(
          name: 'Dumbbell Row',
          muscleGroup: 'Back',
          targetSets: 1,
          targetReps: '10-12',
          restSeconds: 60,
        ),
      ],
    );
    expect(provider.startPlannedWorkout(plannedDay, planTitle: 'Strength Development Plan'), isTrue);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: const MaterialApp(home: GuidedWorkoutScreen(
          plannedDay: plannedDay,
          planTitle: 'Strength Development Plan',
        )),
      ),
    );
    await tester.pump();

    expect(find.text('Set 1 of 2'), findsOneWidget);
    expect((tester.widget<TextField>(find.byType(TextField).first).controller!).text, isEmpty);
    await tester.tap(find.text('Complete Set & Next'));
    await tester.pump();
    expect(find.text('Set 1 of 2'), findsOneWidget);
    expect(provider.currentWorkout!.exercises.first.sets, isEmpty);

    await tester.enterText(find.byType(TextField).at(0), '70');
    await tester.enterText(find.byType(TextField).at(1), '8');
    await tester.tap(find.text('Complete Set & Next'));
    await tester.pump();
    expect(provider.currentWorkout!.exercises.first.sets.single.weight, 70);
    expect(find.text('Set 2 of 2'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(2), '72.5');
    await tester.enterText(find.byType(TextField).at(3), '7');
    await tester.tap(find.text('Complete Set & Next'));
    await tester.pump();
    expect(find.text('Exercise Completed!'), findsOneWidget);
    expect(find.text('Next Exercise'), findsOneWidget);
    await tester.tap(find.text('Next Exercise'));
    await tester.pump();
    expect(find.text('Dumbbell Row'), findsOneWidget);
    expect(provider.currentWorkout!.exercises.first.sets, hasLength(2));

    await tester.enterText(find.byType(TextField).at(0), '30');
    await tester.enterText(find.byType(TextField).at(1), '10');
    await tester.tap(find.text('Complete Set & Next'));
    await tester.pump();
    expect(find.text('Exercise Completed!'), findsOneWidget);
    await tester.tap(find.text('Finish Workout'));
    await tester.pumpAndSettle();

    expect(find.text('Workout Completed!'), findsOneWidget);
    expect(find.text('Exercises completed'), findsOneWidget);
    expect(find.text('Sets completed'), findsOneWidget);
    expect(find.text('Session saved to workout history'), findsOneWidget);
    expect(provider.workoutHistory.single.totalSets, 3);
    expect(provider.workoutHistory.single.totalVolume, 1367.5);
  });

  testWidgets('end confirmation can continue or save an empty early session', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final provider = WorkoutProvider();
    for (var attempt = 0; provider.isInitializing && attempt < 100; attempt++) {
      await tester.pump(const Duration(milliseconds: 10));
    }
    addTearDown(provider.dispose);
    const plannedDay = PlannedWorkoutDay(
      dayName: 'Monday',
      title: 'Push',
      estimatedDurationMinutes: 30,
      exercises: [
        PlannedExercise(name: 'Bench Press', muscleGroup: 'Chest', targetSets: 2, targetReps: '8-10', restSeconds: 90),
      ],
    );
    expect(provider.startPlannedWorkout(plannedDay, planTitle: 'Muscle Building Plan'), isTrue);
    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: provider,
      child: const MaterialApp(home: GuidedWorkoutScreen(
        plannedDay: plannedDay,
        planTitle: 'Muscle Building Plan',
      )),
    ));
    await tester.pump();

    await tester.tap(find.text('End Workout'));
    await tester.pump();
    expect(find.text('End Workout?'), findsOneWidget);
    await tester.tap(find.text('Continue Workout'));
    await tester.pump();
    expect(provider.currentWorkout, isNotNull);
    expect(provider.workoutHistory, isEmpty);

    await tester.tap(find.text('End Workout'));
    await tester.pump();
    await tester.tap(find.text('End Workout').last);
    await tester.pumpAndSettle();
    expect(find.text('Workout Ended'), findsOneWidget);
    expect(find.text('You completed 0 of 1 exercises. That is still progress! Every session counts.'), findsOneWidget);
    expect(find.text('Ended early · saved to workout history'), findsOneWidget);
    expect(provider.workoutHistory, hasLength(1));
    expect(provider.workoutHistory.single.totalSets, 0);
  });
}
