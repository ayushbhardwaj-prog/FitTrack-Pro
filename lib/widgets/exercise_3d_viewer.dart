import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';

/// Interactive preview of the FitTrack character for the Exercise Studio.
///
/// The neutral character is reused for guides without an exercise animation.
/// Guides with an animation asset load that complete animated GLB instead.
class Exercise3DViewer extends StatefulWidget {
  const Exercise3DViewer({super.key, this.animationAssetPath});

  final String? animationAssetPath;

  @override
  State<Exercise3DViewer> createState() => _Exercise3DViewerState();
}

class _Exercise3DViewerState extends State<Exercise3DViewer> {
  static const _modelUrl = 'assets/3d/character/fittrack_fitness_character.glb';

  static int _nextViewerId = 0;

  late final String _viewerId;
  String? _error;
  bool _loaded = false;
  bool _assetVerified = false;
  int _loadAttempt = 0;

  @override
  void initState() {
    super.initState();
    _viewerId = 'fittrack-exercise-viewer-${_nextViewerId++}';
    _verifyAsset();
  }

  Future<void> _verifyAsset() async {
    final path = widget.animationAssetPath?.isNotEmpty == true
        ? widget.animationAssetPath!
        : _modelUrl;
    try {
      final data = await rootBundle.load(path);
      debugPrint(
        '[Exercise3DViewer] Flutter asset available: $path '
        '(${data.lengthInBytes} bytes).',
      );
      if (!mounted) return;
      setState(() {
        _assetVerified = true;
        _error = null;
      });
    } on Object catch (error, stackTrace) {
      debugPrint(
        '[Exercise3DViewer] Could not load Flutter asset $path: $error',
      );
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;
      setState(() {
        _assetVerified = false;
        _error = 'Flutter could not access the bundled model at $path: $error';
      });
    }
  }

  void _onViewerMessage(dynamic message) {
    try {
      final data = jsonDecode(message.message) as Map<String, dynamic>;
      debugPrint('[Exercise3DViewer] WebView event for $_viewerId: $data');
      if (data['type'] == 'loaded') {
        if (!mounted) return;
        final animations = (data['animations'] as List<dynamic>? ?? const [])
            .whereType<String>()
            .toList();
        final dimensions = (data['dimensions'] as List<dynamic>? ?? const [])
            .whereType<num>()
            .toList();
        final hasExerciseAnimation =
            widget.animationAssetPath?.isNotEmpty ?? false;
        final missingClip =
            hasExerciseAnimation && !animations.contains('BarbellCurl');
        final emptyModel =
            dimensions.length == 3 &&
            dimensions.every((dimension) => dimension == 0);
        setState(() {
          _loaded = !missingClip && !emptyModel;
          _error = missingClip
              ? 'The GLB loaded, but it does not contain the BarbellCurl animation. Available clips: ${animations.isEmpty ? 'none' : animations.join(', ')}.'
              : emptyModel
              ? 'The GLB loaded without any visible 3D geometry.'
              : null;
        });
      } else if (data['type'] == 'error') {
        if (!mounted) return;
        setState(() {
          _loaded = false;
          _error =
              (data['message'] as String?) ??
              'The 3D character could not be loaded.';
        });
      }
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _error = 'Could not read the 3D viewer status: $error');
    }
  }

  void _retry() {
    setState(() {
      _loadAttempt++;
      _loaded = false;
      _error = null;
      _assetVerified = false;
    });
    _verifyAsset();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final background = Theme.of(context).scaffoldBackgroundColor;
    final modelId = '$_viewerId-$_loadAttempt';
    final animationAssetPath = widget.animationAssetPath;
    final hasExerciseAnimation = animationAssetPath?.isNotEmpty ?? false;
    const animationName = 'BarbellCurl';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.view_in_ar_outlined, color: colors.primary),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    'FitTrack character preview',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Text(
                  'INTERACTIVE',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: .7,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              'Drag to rotate the character and pinch or scroll to zoom.',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AspectRatio(
                aspectRatio: 1.05,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (_assetVerified)
                      ModelViewer(
                        key: ValueKey(modelId),
                        src: hasExerciseAnimation
                            ? animationAssetPath!
                            : _modelUrl,
                        id: modelId,
                        alt: hasExerciseAnimation
                            ? 'FitTrack athlete demonstrating a barbell curl'
                            : 'FitTrack full-body fitness character',
                        backgroundColor: background,
                        cameraControls: true,
                        disablePan: true,
                        disableZoom: false,
                        touchAction: TouchAction.none,
                        cameraTarget: '0m 0.85m 0m',
                        cameraOrbit: '0deg 75deg 2.8m',
                        fieldOfView: '35deg',
                        animationName: hasExerciseAnimation
                            ? animationName
                            : null,
                        autoPlay: hasExerciseAnimation,
                        loading: Loading.eager,
                        interactionPrompt: InteractionPrompt.none,
                        debugLogging: true,
                        javascriptChannels: {
                          JavascriptChannel(
                            'FitTrackExerciseViewerBridge',
                            onMessageReceived: _onViewerMessage,
                          ),
                        },
                        relatedJs:
                            '''
                        (() => {
                          const viewer = document.getElementById('$modelId');
                          let resolved = false;
                          const send = (payload) =>
                            FitTrackExerciseViewerBridge.postMessage(
                              JSON.stringify(payload)
                            );
                          viewer.addEventListener('load', () => {
                            resolved = true;
                            const dimensions = viewer.getDimensions();
                            send({
                              type: 'loaded',
                              animations: viewer.availableAnimations,
                              dimensions: [dimensions.x, dimensions.y, dimensions.z]
                            });
                          });
                          viewer.addEventListener('error', (event) => {
                            resolved = true;
                            send({
                              type: 'error',
                              message: event?.detail?.type ||
                                'The GLB failed to load.',
                              details: event?.detail
                            });
                          });
                          window.addEventListener('error', (event) => {
                            send({
                              type: 'webview-error',
                              message: event.message || 'WebView script error',
                              source: event.filename,
                              line: event.lineno,
                              column: event.colno
                            });
                          });
                          window.addEventListener('unhandledrejection', (event) => {
                            send({
                              type: 'webview-error',
                              message: String(event.reason || 'Unhandled WebView promise rejection')
                            });
                          });
                          setTimeout(() => {
                            if (!resolved) {
                              send({
                                type: 'error',
                                message: 'Loading timed out. Check the bundled GLB asset and WebView/WebGL support.'
                              });
                            }
                          }, 20000);
                        })();
                      ''',
                      ),
                    if (!_loaded && _error == null)
                      ColoredBox(
                        color: background.withValues(alpha: .92),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(color: colors.primary),
                              const SizedBox(height: 12),
                              const Text('Loading 3D character…'),
                            ],
                          ),
                        ),
                      ),
                    if (_error case final error?)
                      ColoredBox(
                        color: background.withValues(alpha: .96),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.view_in_ar_outlined,
                                  size: 38,
                                  color: colors.error,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  '3D model unavailable',
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  error,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const SizedBox(height: 10),
                                FilledButton.tonalIcon(
                                  onPressed: _retry,
                                  icon: const Icon(Icons.refresh),
                                  label: const Text('Retry'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hasExerciseAnimation
                  ? 'The athlete demonstrates a controlled barbell curl.'
                  : 'This neutral character preview is not an exercise animation. '
                        'Interactive 3D exercise demonstrations are under development.',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
