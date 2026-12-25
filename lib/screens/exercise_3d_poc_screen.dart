import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';

/// Isolated rendering feasibility screen. It is not part of the exercise guide
/// flow and is available only through the debug launch define in main.dart.
class Exercise3dPocScreen extends StatefulWidget {
  const Exercise3dPocScreen({super.key});

  @override
  State<Exercise3dPocScreen> createState() => _Exercise3dPocScreenState();
}

class _Exercise3dPocScreenState extends State<Exercise3dPocScreen>
    with WidgetsBindingObserver {
  static const _fitTrackModelUrl =
      'assets/3d/character/fittrack_fitness_character.glb';
  static const _cesiumModelUrl =
      'https://raw.githubusercontent.com/KhronosGroup/glTF-Sample-Assets/main/Models/CesiumMan/glTF-Binary/CesiumMan.glb';

  dynamic _webViewController;
  String _modelUrl = _fitTrackModelUrl;
  List<String> _animations = const [];
  String? _selectedAnimation;
  String? _error;
  bool _modelLoaded = false;
  bool _isPlaying = false;
  bool _slowMotion = false;
  bool _routeActive = true;
  int _loadAttempt = 0;

  String get _modelId =>
      'fittrack-exercise-3d-poc-model-$_loadAttempt-${_modelUrl == _fitTrackModelUrl ? 'fittrack' : 'cesium'}';

  bool get _isFitTrackModel => _modelUrl == _fitTrackModelUrl;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final active = TickerMode.valuesOf(context).enabled;
    if (_routeActive != active) {
      _routeActive = active;
      if (!active) _pause();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _pause();
  }

  void _onViewerMessage(dynamic message) {
    try {
      final data = jsonDecode(message.message) as Map<String, dynamic>;
      if (data['src'] != _modelUrl) return;
      switch (data['type']) {
        case 'loaded':
          final names = (data['animations'] as List<dynamic>? ?? const [])
              .whereType<String>()
              .toList(growable: false);
          if (!mounted) return;
          setState(() {
            _modelLoaded = true;
            _error = null;
            _animations = names;
            _selectedAnimation = names.isEmpty ? null : names.first;
            _isPlaying = names.isNotEmpty && _routeActive;
          });
          if (names.isNotEmpty && _routeActive) {
            _runViewerScript('''
              (() => {
                const viewer = document.getElementById('$_modelId');
                viewer.animationName = ${jsonEncode(names.first)};
                viewer.timeScale = ${_slowMotion ? 0.5 : 1.0};
                viewer.play();
              })();
            ''');
          } else if (names.isNotEmpty) {
            _runViewerScript("document.getElementById('$_modelId')?.pause();");
          }
          break;
        case 'error':
          if (!mounted) return;
          setState(() {
            _modelLoaded = false;
            _isPlaying = false;
            _error =
                (data['message'] as String?) ?? 'The GLB could not be loaded.';
          });
          break;
      }
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _error = 'Viewer message could not be read: $error');
    }
  }

  void _runViewerScript(String script) {
    final controller = _webViewController;
    if (controller != null) {
      controller.runJavaScript(script);
    }
  }

  void _pause() {
    if (!_modelLoaded) return;
    _runViewerScript("document.getElementById('$_modelId')?.pause();");
    if (mounted && _isPlaying) setState(() => _isPlaying = false);
  }

  void _togglePlayback() {
    if (!_modelLoaded || _animations.isEmpty || !_routeActive) return;
    if (_isPlaying) {
      _pause();
    } else {
      _runViewerScript("document.getElementById('$_modelId')?.play();");
      setState(() => _isPlaying = true);
    }
  }

  void _replay() {
    if (!_modelLoaded || _animations.isEmpty || !_routeActive) return;
    _runViewerScript('''
      (() => {
        const viewer = document.getElementById('$_modelId');
        viewer.pause();
        viewer.currentTime = 0;
        viewer.play();
      })();
    ''');
    setState(() => _isPlaying = true);
  }

  void _selectAnimation(String? name) {
    if (name == null) return;
    setState(() => _selectedAnimation = name);
    _runViewerScript('''
      (() => {
        const viewer = document.getElementById('$_modelId');
        viewer.pause();
        viewer.animationName = ${jsonEncode(name)};
        viewer.timeScale = ${_slowMotion ? 0.5 : 1.0};
        viewer.currentTime = 0;
        viewer.play();
      })();
    ''');
    setState(() => _isPlaying = true);
  }

  void _setSlowMotion(bool value) {
    setState(() => _slowMotion = value);
    _runViewerScript('''
      (() => {
        const viewer = document.getElementById('$_modelId');
        if (viewer) viewer.timeScale = ${value ? 0.5 : 1.0};
      })();
    ''');
  }

  void _retry() {
    setState(() {
      _loadAttempt++;
      _error = null;
      _modelLoaded = false;
      _isPlaying = false;
      _animations = const [];
      _selectedAnimation = null;
    });
  }

  void _selectModel(String? modelUrl) {
    if (modelUrl == null || modelUrl == _modelUrl) return;
    setState(() {
      _modelUrl = modelUrl;
      _loadAttempt++;
      _error = null;
      _modelLoaded = false;
      _isPlaying = false;
      _animations = const [];
      _selectedAnimation = null;
      _webViewController = null;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    final controller = _webViewController;
    if (controller != null) {
      controller.runJavaScript(
        "document.getElementById('$_modelId')?.pause();",
      );
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final background = Theme.of(context).scaffoldBackgroundColor;
    return Scaffold(
      appBar: AppBar(title: const Text('3D Exercise Engine — Character Test')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Reusable FitTrack character with humanoid rig',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                Text(
                  'Drag to orbit and pinch or scroll to zoom. The FitTrack character is displayed in a neutral A-pose. This isolated prototype is not connected to workout plans or exercise execution.',
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _modelUrl,
                  decoration: const InputDecoration(
                    labelText: '3D model',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: _fitTrackModelUrl,
                      child: Text('FitTrack fitness character (local asset)'),
                    ),
                    DropdownMenuItem(
                      value: _cesiumModelUrl,
                      child: Text('Cesium Man (remote fallback/test)'),
                    ),
                  ],
                  onChanged: _selectModel,
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: AspectRatio(
                    aspectRatio: 1.05,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ModelViewer(
                          key: ValueKey(_modelId),
                          src: _modelUrl,
                          id: _modelId,
                          alt: _isFitTrackModel
                              ? 'FitTrack full-body fitness character in an A-pose'
                              : 'Cesium Man rigged, animated 3D character',
                          backgroundColor: background,
                          cameraControls: true,
                          disablePan: true,
                          disableZoom: false,
                          touchAction: TouchAction.none,
                          cameraTarget: _isFitTrackModel ? '0m 0.85m 0m' : null,
                          cameraOrbit: _isFitTrackModel
                              ? '0deg 75deg 2.8m'
                              : null,
                          fieldOfView: _isFitTrackModel ? '35deg' : null,
                          autoPlay: false,
                          loading: Loading.eager,
                          interactionPrompt: InteractionPrompt.none,
                          debugLogging: false,
                          javascriptChannels: {
                            JavascriptChannel(
                              'FitTrack3dPocBridge',
                              onMessageReceived: _onViewerMessage,
                            ),
                          },
                          onWebViewCreated: (controller) {
                            _webViewController = controller;
                          },
                          relatedJs:
                              '''
                            (() => {
                              const viewer = document.getElementById('$_modelId');
                              const src = ${jsonEncode(_modelUrl)};
                              const send = (payload) =>
                                FitTrack3dPocBridge.postMessage(JSON.stringify({...payload, src}));
                              let resolved = false;
                              viewer.addEventListener('load', () => send({
                                type: 'loaded',
                                animations: viewer.availableAnimations,
                                duration: viewer.duration
                              }));
                              viewer.addEventListener('load', () => { resolved = true; });
                              viewer.addEventListener('error', (event) => send({
                                type: 'error',
                                message: event?.detail?.type || 'The GLB failed to load.'
                              }));
                              viewer.addEventListener('error', () => { resolved = true; });
                              setTimeout(() => {
                                if (!resolved) send({
                                  type: 'error',
                                  message: 'Loading timed out. Check the bundled asset and Android WebView/WebGL support.'
                                });
                              }, 20000);
                            })();
                          ''',
                        ),
                        if (!_modelLoaded && _error == null)
                          ColoredBox(
                            color: background.withValues(alpha: .93),
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CircularProgressIndicator(
                                    color: colors.primary,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    _isFitTrackModel
                                        ? 'Loading FitTrack character…'
                                        : 'Loading Cesium test model…',
                                  ),
                                ],
                              ),
                            ),
                          ),
                        if (_error case final error?)
                          ColoredBox(
                            color: background.withValues(alpha: .96),
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.view_in_ar_outlined,
                                      color: colors.error,
                                      size: 38,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      '3D model unavailable',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(error, textAlign: TextAlign.center),
                                    const SizedBox(height: 12),
                                    FilledButton.icon(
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
                const SizedBox(height: 10),
                if (_modelLoaded && _animations.isNotEmpty)
                  DropdownButtonFormField<String>(
                    initialValue: _selectedAnimation,
                    decoration: const InputDecoration(
                      labelText: 'Skeletal animation clip',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      for (final name in _animations)
                        DropdownMenuItem(value: name, child: Text(name)),
                    ],
                    onChanged: _selectAnimation,
                  )
                else if (_modelLoaded)
                  const Text(
                    'No skeletal animation clips were found in this GLB.',
                  ),
                Row(
                  children: [
                    IconButton.filledTonal(
                      tooltip: _isPlaying
                          ? 'Pause animation'
                          : 'Play animation',
                      onPressed: _modelLoaded && _animations.isNotEmpty
                          ? _togglePlayback
                          : null,
                      icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
                    ),
                    const SizedBox(width: 4),
                    IconButton.filledTonal(
                      tooltip: 'Replay animation',
                      onPressed: _modelLoaded && _animations.isNotEmpty
                          ? _replay
                          : null,
                      icon: const Icon(Icons.replay),
                    ),
                    const Spacer(),
                    const Text('Slow motion'),
                    Switch.adaptive(
                      value: _slowMotion,
                      onChanged: _modelLoaded && _animations.isNotEmpty
                          ? _setSlowMotion
                          : null,
                    ),
                  ],
                ),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Model and license',
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          _isFitTrackModel
                              ? 'FitTrack character generated with MPFB from the MakeHuman System Assets pack. Source asset entries are CC0. GLB is bundled locally with the app.'
                              : 'Cesium Man — Khronos glTF Sample Assets. CC BY 4.0. The sample includes a skinned human and a real skeletal animation. Its Cesium mark is excluded from the license; do not imply Cesium endorsement.',
                        ),
                        const SizedBox(height: 5),
                        SelectableText(
                          _modelUrl,
                          style: TextStyle(color: colors.primary, fontSize: 11),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Muscle highlighting is not demonstrated with this sample: its body is a single mesh, not separately named muscles.',
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                            fontSize: 12,
                          ),
                        ),
                      ],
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
