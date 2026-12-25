import '../data/exercise_data.dart';

enum ExerciseDifficulty { beginner, intermediate, advanced }

enum ExerciseCategory { compound, isolation, bodyweight, conditioning }

enum ExerciseGuideMediaType { none, loopingAnimation, gif, mp4Video, externalVideo }

class ExerciseGuide {
  final String exerciseId;
  final String exerciseName;
  final String description;
  final List<String> primaryMuscleGroups;
  final List<String> secondaryMuscleGroups;
  final ExerciseEquipment equipmentRequirements;
  final ExerciseDifficulty difficulty;
  final ExerciseCategory category;
  final List<String> instructions;
  final List<String> formCues;
  final String breathingInstructions;
  final List<String> commonMistakes;
  final List<String> safetyTips;
  final List<String> alternativeExerciseIds;
  final String? animationAssetPath;
  final String? videoUrl;
  final String? videoSourceName;
  final String? videoSourceUrl;
  final String? videoAttribution;
  final String? videoLicense;
  final ExerciseGuideMediaType mediaType;

  const ExerciseGuide({
    required this.exerciseId,
    required this.exerciseName,
    required this.description,
    required this.primaryMuscleGroups,
    required this.secondaryMuscleGroups,
    required this.equipmentRequirements,
    required this.difficulty,
    required this.category,
    required this.instructions,
    this.formCues = const [],
    required this.breathingInstructions,
    required this.commonMistakes,
    required this.safetyTips,
    this.alternativeExerciseIds = const [],
    this.animationAssetPath,
    this.videoUrl,
    this.videoSourceName,
    this.videoSourceUrl,
    this.videoAttribution,
    this.videoLicense,
    this.mediaType = ExerciseGuideMediaType.none,
  });

  bool get hasDemonstration =>
      (animationAssetPath != null && animationAssetPath!.isNotEmpty) ||
      (videoUrl != null && videoUrl!.isNotEmpty) ||
      mediaType == ExerciseGuideMediaType.loopingAnimation;

  /// Metadata is shown to users only when a direct HTTPS media URL and its
  /// source, attribution and license are present. Reachability is checked by
  /// the player at initialization time; failures fall back to the animation.
  bool get hasVerifiedVideoMetadata {
    final media = Uri.tryParse(videoUrl ?? '');
    final source = Uri.tryParse(videoSourceUrl ?? '');
    return mediaType == ExerciseGuideMediaType.mp4Video &&
        media?.scheme == 'https' &&
        media?.host.isNotEmpty == true &&
        source?.scheme == 'https' &&
        source?.host.isNotEmpty == true &&
        (videoSourceName?.trim().isNotEmpty ?? false) &&
        (videoAttribution?.trim().isNotEmpty ?? false) &&
        (videoLicense?.trim().isNotEmpty ?? false);
  }
}
