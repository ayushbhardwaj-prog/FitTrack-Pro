import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fittrack_pro/screens/exercise_guide_screen.dart';
import 'package:fittrack_pro/screens/exercise_hub_screen.dart';
import 'package:fittrack_pro/screens/exercise_library_screen.dart';
import 'package:fittrack_pro/screens/exercise_studio_screen.dart';

void main() {
  testWidgets('hub exposes the available library and coming soon studio', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ExerciseHubScreen()));

    expect(find.text('Exercise Hub'), findsOneWidget);
    expect(find.text('Exercise Library'), findsOneWidget);
    expect(find.text('Available'), findsOneWidget);
    expect(find.text('3D Exercise Studio'), findsOneWidget);
    expect(find.text('Coming Soon'), findsOneWidget);
  });

  testWidgets('library lists 57 records and opens the selected guide', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ExerciseHubScreen()));
    await tester.tap(
      find.ancestor(
        of: find.text('Explore library'),
        matching: find.byType(InkWell),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ExerciseLibraryScreen), findsOneWidget);
    expect(find.text('57 exercises'), findsOneWidget);
    await tester.ensureVisible(find.text('Arnold Press').first);
    await tester.tap(find.text('Arnold Press').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byType(ExerciseGuideScreen), findsOneWidget);
    expect(find.text('Step-by-step'), findsOneWidget);
    expect(find.text('Breathing'), findsOneWidget);
    expect(find.text('Exercise demonstration'), findsOneWidget);
  });

  testWidgets('3D studio makes the coming soon status clear', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ExerciseStudioScreen(characterPreview: SizedBox.shrink()),
      ),
    );

    expect(find.text('COMING SOON'), findsOneWidget);
    expect(find.text('3D Exercise Studio'), findsOneWidget);
    expect(
      find.textContaining('not an exercise demonstration'),
      findsOneWidget,
    );
  });
}
