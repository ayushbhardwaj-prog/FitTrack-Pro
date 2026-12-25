import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../models/exercise_guide.dart';
import 'exercise_animation_widget.dart';

/// A muted, explicitly started video player with an animation fallback.
/// Controllers are coordinated globally so only one demonstration plays.
class ExerciseVideoWidget extends StatefulWidget {
  final ExerciseGuide guide;

  const ExerciseVideoWidget({super.key, required this.guide});

  @override
  State<ExerciseVideoWidget> createState() => _ExerciseVideoWidgetState();
}

class _ExerciseVideoWidgetState extends State<ExerciseVideoWidget>
    with WidgetsBindingObserver {
  VideoPlayerController? _controller;
  bool _loading = true;
  bool _routeActive = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeVideo();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final active = TickerMode.of(context);
    if (_routeActive != active) {
      _routeActive = active;
      if (!active && _controller?.value.isPlaying == true) {
        unawaited(_VideoPlaybackCoordinator.pause(_controller!));
      }
    }
  }

  Future<void> _initializeVideo() async {
    final guide = widget.guide;
    final previous = _controller;
    if (previous != null) {
      previous.removeListener(_onVideoChanged);
      _VideoPlaybackCoordinator.release(previous);
      _controller = null;
    }
    if (!guide.hasVerifiedVideoMetadata || guide.videoUrl == null) {
      _loading = false;
      _error = 'This video source is missing valid HTTPS and attribution metadata.';
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    final controller = VideoPlayerController.networkUrl(Uri.parse(guide.videoUrl!));
    _controller = controller;
    controller.addListener(_onVideoChanged);
    try {
      await controller.initialize();
      await controller.setVolume(0);
      await controller.setLooping(false);
      if (!mounted || controller != _controller) return;
      setState(() => _loading = false);
    } on Object catch (error) {
      if (!mounted || controller != _controller) return;
      setState(() {
        _loading = false;
        _error = 'Video could not be loaded: $error';
      });
    }
  }

  void _onVideoChanged() {
    final controller = _controller;
    if (!mounted || controller == null) return;
    if (controller.value.hasError && _error == null) {
      setState(() {
        _error = controller.value.errorDescription ?? 'Video playback failed.';
        _loading = false;
      });
    }
  }

  Future<void> _togglePlayback() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized || !_routeActive) return;
    if (controller.value.isPlaying) {
      await _VideoPlaybackCoordinator.pause(controller);
    } else {
      await _VideoPlaybackCoordinator.play(controller);
    }
    if (mounted) setState(() {});
  }

  Future<void> _replay() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized || !_routeActive) return;
    await controller.seekTo(Duration.zero);
    await _VideoPlaybackCoordinator.play(controller);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _controller?.value.isPlaying == true) {
      unawaited(_VideoPlaybackCoordinator.pause(_controller!));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final controller = _controller;
    if (controller != null) {
      controller.removeListener(_onVideoChanged);
      _VideoPlaybackCoordinator.release(controller);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final controller = _controller;
    if (_error != null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(Icons.info_outline, color: colors.error),
              const SizedBox(width: 8),
              Expanded(child: Text('Video unavailable', style: TextStyle(color: colors.error, fontWeight: FontWeight.bold))),
              TextButton(onPressed: _initializeVideo, child: const Text('Retry')),
            ]),
            Text(_error!, style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12)),
            const SizedBox(height: 8),
            if (ExerciseAnimationWidget.supportsExerciseId(widget.guide.exerciseId))
              ExerciseAnimationWidget(exerciseId: widget.guide.exerciseId),
          ]),
        ),
      );
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(Icons.ondemand_video, color: colors.primary),
            const SizedBox(width: 7),
            Expanded(child: Text('Video demonstration', style: TextStyle(color: colors.primary, fontWeight: FontWeight.w700))),
          ]),
          const SizedBox(height: 10),
          if (_loading || controller == null || !controller.value.isInitialized)
            AspectRatio(
              aspectRatio: 16 / 9,
              child: DecoratedBox(
                decoration: BoxDecoration(color: colors.surfaceContainerHighest, borderRadius: BorderRadius.circular(12)),
                child: Center(child: CircularProgressIndicator(color: colors.primary)),
              ),
            )
          else
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AspectRatio(
                aspectRatio: controller.value.aspectRatio > 0 ? controller.value.aspectRatio : 16 / 9,
                child: VideoPlayer(controller),
              ),
            ),
          Row(children: [
            IconButton(
              tooltip: controller?.value.isPlaying == true ? 'Pause video' : 'Play video',
              onPressed: _loading ? null : _togglePlayback,
              icon: Icon(controller?.value.isPlaying == true ? Icons.pause_circle_filled : Icons.play_circle_fill, color: colors.primary, size: 32),
            ),
            IconButton(tooltip: 'Replay video', onPressed: _loading ? null : _replay, icon: Icon(Icons.replay_circle_filled, color: colors.primary)),
            Expanded(child: Text(widget.guide.videoAttribution ?? 'Source attribution unavailable', style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12))),
          ]),
          Text('${widget.guide.videoSourceName ?? 'Video source'} · ${widget.guide.videoLicense ?? 'License not specified'}', style: TextStyle(color: colors.onSurfaceVariant, fontSize: 11)),
        ]),
      ),
    );
  }
}

class _VideoPlaybackCoordinator {
  static VideoPlayerController? _activeController;

  static Future<void> play(VideoPlayerController controller) async {
    final active = _activeController;
    if (active != null && active != controller && active.value.isPlaying) {
      await active.pause();
    }
    _activeController = controller;
    await controller.play();
  }

  static Future<void> pause(VideoPlayerController controller) async {
    await controller.pause();
    if (_activeController == controller) _activeController = null;
  }

  static void release(VideoPlayerController controller) {
    if (_activeController == controller) _activeController = null;
    unawaited(controller.dispose());
  }
}
