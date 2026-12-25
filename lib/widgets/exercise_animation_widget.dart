import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../data/exercise_data.dart';

/// A lightweight, looping vector demonstration for supported guide IDs.
/// Each exercise is drawn as its own movement and equipment setup.
class ExerciseAnimationWidget extends StatefulWidget {
  final String exerciseId;

  const ExerciseAnimationWidget({super.key, required this.exerciseId});

  static final Set<String> supportedExerciseIds = {
    for (final exercise in exerciseDatabase) exercise.stableId,
  };

  static bool supportsExerciseId(String id) =>
      supportedExerciseIds.contains(id);

  @override
  State<ExerciseAnimationWidget> createState() =>
      _ExerciseAnimationWidgetState();
}

class _ExerciseAnimationWidgetState extends State<ExerciseAnimationWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _slowMotion = false;
  bool _reducedMotion = false;
  bool _tickerEnabled = true;

  Duration get _period => _slowMotion
      ? const Duration(milliseconds: 2600)
      : const Duration(milliseconds: 1450);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _period);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.of(context).disableAnimations;
    final tickerEnabled = TickerMode.of(context);
    if (reduce != _reducedMotion || tickerEnabled != _tickerEnabled) {
      _reducedMotion = reduce;
      _tickerEnabled = tickerEnabled;
      if (_reducedMotion || !_tickerEnabled) {
        _controller.stop(canceled: false);
      } else if (!_controller.isAnimating) {
        _startLoop();
      }
    } else if (!_reducedMotion && _tickerEnabled && !_controller.isAnimating) {
      _startLoop();
    }
  }

  void _startLoop() {
    _controller.repeat(reverse: true, period: _period);
  }

  void _togglePlayback() {
    if (_reducedMotion || !_tickerEnabled) return;
    if (_controller.isAnimating) {
      _controller.stop(canceled: false);
    } else {
      _startLoop();
    }
    setState(() {});
  }

  void _replay() {
    if (_reducedMotion || !_tickerEnabled) return;
    _controller.stop(canceled: false);
    _controller.value = 0;
    _startLoop();
    setState(() {});
  }

  void _toggleSlowMotion(bool value) {
    setState(() => _slowMotion = value);
    if (_controller.isAnimating) _startLoop();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final playing = _controller.isAnimating;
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
                  'Demonstration available',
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
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) => CustomPaint(
                      key: const ValueKey('exercise-animation-canvas'),
                      painter: _ExercisePainter(
                        exerciseId: widget.exerciseId,
                        progress: Curves.easeInOutCubic.transform(
                          _controller.value,
                        ),
                        colors: colors,
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _reducedMotion
                        ? 'Reduced motion enabled'
                        : !_tickerEnabled
                        ? 'Animation paused off screen'
                        : playing
                        ? (_controller.status == AnimationStatus.reverse
                              ? 'Controlled return'
                              : 'Lift / press')
                        : 'Paused',
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 13,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: playing ? 'Pause animation' : 'Play animation',
                  onPressed: _reducedMotion || !_tickerEnabled
                      ? null
                      : _togglePlayback,
                  icon: Icon(
                    playing
                        ? Icons.pause_circle_filled
                        : Icons.play_circle_fill,
                    color: colors.primary,
                    size: 32,
                  ),
                ),
                IconButton(
                  tooltip: 'Replay animation',
                  onPressed: _reducedMotion || !_tickerEnabled ? null : _replay,
                  icon: Icon(
                    Icons.replay_circle_filled,
                    color: colors.primary,
                    size: 29,
                  ),
                ),
              ],
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: const Text('Slow motion'),
              subtitle: const Text('Longer, controlled movement cycle'),
              value: _slowMotion,
              onChanged: _reducedMotion || !_tickerEnabled
                  ? null
                  : _toggleSlowMotion,
            ),
          ],
        ),
      ),
    );
  }
}

class _ExercisePainter extends CustomPainter {
  final String exerciseId;
  final double progress;
  final ColorScheme colors;

  const _ExercisePainter({
    required this.exerciseId,
    required this.progress,
    required this.colors,
  });

  static const _stage = Size(360, 228);

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / _stage.width;
    final sy = size.height / _stage.height;
    canvas.save();
    canvas.scale(sx, sy);
    _drawBackdrop(canvas);
    switch (exerciseId) {
      case 'barbell_curl':
        _drawBarbellCurl(canvas);
        break;
      case 'hammer_curl':
        _drawHammerCurl(canvas);
        break;
      case 'bench_press':
        _drawBenchPress(canvas);
        break;
      case 'shoulder_press':
        _drawShoulderPress(canvas);
        break;
      case 'lateral_raise':
        _drawLateralRaise(canvas);
        break;
      case 'wide_grip_lat_pulldown':
        _drawLatPulldown(canvas);
        break;
      case 'seated_cable_row':
        _drawSeatedRow(canvas);
        break;
      case 'squat':
        _drawSquat(canvas);
        break;
      case 'leg_press':
        _drawLegPress(canvas);
        break;
      case 'romanian_deadlift':
        _drawRomanianDeadlift(canvas);
        break;
      case 'incline_bench_press':
      case 'decline_bench_press':
      case 'flat_dumbbell_press':
      case 'incline_dumbbell_press':
        _drawBenchVariation(canvas, exerciseId);
        break;
      case 'chest_press_machine':
        _drawMachineChestPress(canvas);
        break;
      case 'pec_deck':
      case 'cable_fly':
        _drawFly(canvas, cable: exerciseId == 'cable_fly');
        break;
      case 'dips':
        _drawDips(canvas);
        break;
      case 'close_grip_lat_pulldown':
        _drawLatPulldown(canvas, closeGrip: true);
        break;
      case 'chest_supported_row':
      case 't_bar_row':
      case 'barbell_row':
      case 'one_arm_dumbbell_row':
        _drawRowVariation(canvas, exerciseId);
        break;
      case 'deadlift':
        _drawConventionalDeadlift(canvas);
        break;
      case 'pull_ups':
        _drawPullups(canvas);
        break;
      case 'machine_shoulder_press':
        _drawMachineShoulderPress(canvas);
        break;
      case 'arnold_press':
        _drawArnoldPress(canvas);
        break;
      case 'cable_lateral_raise':
        _drawCableLateralRaise(canvas);
        break;
      case 'rear_delt_fly':
        _drawRearDeltFly(canvas);
        break;
      case 'face_pull':
        _drawFacePull(canvas);
        break;
      case 'preacher_curl':
      case 'cable_curl':
      case 'ez_bar_curl':
        _drawCurlVariation(canvas, exerciseId);
        break;
      case 'rope_pushdown':
        _drawPushdown(canvas, rope: true);
        break;
      case 'straight_bar_pushdown':
        _drawPushdown(canvas, rope: false);
        break;
      case 'overhead_rope_extension':
      case 'dumbbell_overhead_triceps_extension':
      case 'skull_crushers':
        _drawTricepsExtension(canvas, exerciseId);
        break;
      case 'close_grip_bench_press':
        _drawBenchVariation(canvas, exerciseId);
        break;
      case 'dumbbell_goblet_squat':
      case 'bodyweight_squat':
        _drawGobletSquat(canvas, exerciseId == 'dumbbell_goblet_squat');
        break;
      case 'dumbbell_romanian_deadlift':
        _drawDumbbellRomanianDeadlift(canvas);
        break;
      case 'dumbbell_calf_raise':
        _drawDumbbellCalfRaise(canvas);
        break;
      case 'hack_squat':
        _drawHackSquat(canvas);
        break;
      case 'leg_extension':
      case 'seated_leg_curl':
        _drawKneeMachine(canvas, exerciseId);
        break;
      case 'standing_calf_raise':
        _drawMachineCalfRaise(canvas);
        break;
      case 'crunch':
      case 'cable_crunch':
        _drawCrunch(canvas, cable: exerciseId == 'cable_crunch');
        break;
      case 'plank':
        _drawPlank(canvas);
        break;
      case 'diamond_push_up':
      case 'pike_push_up':
        _drawPushupVariation(canvas, exerciseId);
        break;
      case 'push_up':
        _drawPushUp(canvas);
        break;
      case 'reverse_lunge':
        _drawReverseLunge(canvas);
        break;
      case 'glute_bridge':
        _drawGluteBridge(canvas);
        break;
      case 'superman':
        _drawSuperman(canvas);
        break;
      case 'mountain_climbers':
        _drawMountainClimbers(canvas);
        break;
    }
    canvas.restore();
  }

  void _drawBackdrop(Canvas canvas) {
    canvas.drawRect(
      Offset.zero & _stage,
      Paint()..color = colors.surfaceContainerHighest,
    );
    if (const {'barbell_curl', 'squat', 'bench_press'}.contains(exerciseId)) {
      final floor = Paint()
        ..color = colors.outlineVariant.withOpacity(.65)
        ..strokeWidth = 1.4;
      canvas.drawLine(const Offset(24, 204), const Offset(336, 204), floor);
      return;
    }
    final tint = Paint()..color = colors.primary.withOpacity(.055);
    canvas.drawCircle(const Offset(295, 45), 68, tint);
    final floor = Paint()
      ..color = colors.outline.withOpacity(.75)
      ..strokeWidth = 2;
    canvas.drawLine(const Offset(20, 205), const Offset(340, 205), floor);
    for (var x = 36.0; x < 340; x += 38) {
      canvas.drawLine(
        Offset(x, 207),
        Offset(x - 9, 215),
        floor..strokeWidth = 1,
      );
    }
  }

  Paint _stroke(Color color, double width) => Paint()
    ..color = color
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..style = PaintingStyle.stroke;

  Paint _fill(Color color) => Paint()..color = color;

  void _premiumSegment(
    Canvas canvas,
    Offset start,
    Offset end, {
    double width = 13,
    bool primary = false,
    bool secondary = false,
  }) {
    final base = colors.onSurface;
    final fill = primary
        ? colors.primary
        : secondary
        ? Color.lerp(colors.primary, colors.onSurface, .48)!
        : Color.lerp(base, colors.surface, .16)!;
    canvas.drawLine(
      start,
      end,
      _stroke(colors.shadow.withOpacity(.18), width + 3),
    );
    canvas.drawLine(start, end, _stroke(fill, width));
    // Narrow highlight keeps the rounded vector limbs dimensional without
    // changing their silhouette or obscuring the joint articulation.
    canvas.drawLine(
      start.translate(-width * .11, -width * .11),
      end.translate(-width * .11, -width * .11),
      _stroke(colors.onSurface.withOpacity(.12), math.max(1.2, width * .12)),
    );
  }

  void _premiumJoint(
    Canvas canvas,
    Offset point, {
    double radius = 6,
    bool primary = false,
  }) {
    canvas.drawCircle(
      point,
      radius + 1.5,
      _fill(colors.shadow.withOpacity(.2)),
    );
    canvas.drawCircle(
      point,
      radius,
      _fill(
        primary
            ? colors.primary
            : Color.lerp(colors.onSurface, colors.surface, .15)!,
      ),
    );
    canvas.drawCircle(
      point.translate(-1.5, -1.5),
      1.5,
      _fill(colors.surface.withOpacity(.55)),
    );
  }

  void _premiumHead(Canvas canvas, Offset center, {double radius = 11}) {
    canvas.drawCircle(
      center.translate(0, 1.5),
      radius + 1.5,
      _fill(colors.shadow.withOpacity(.2)),
    );
    canvas.drawCircle(
      center,
      radius,
      _fill(Color.lerp(colors.onSurface, colors.surface, .12)!),
    );
    // Small facial profile gives the side-view poses a consistent orientation.
    canvas.drawCircle(
      center.translate(radius * .58, 1),
      1.3,
      _fill(colors.onSurface.withOpacity(.55)),
    );
  }

  void _premiumTorso(
    Canvas canvas,
    Offset shoulder,
    Offset hip, {
    bool primary = false,
    bool secondary = false,
    double width = 24,
  }) {
    final vector = hip - shoulder;
    final normal = Offset(-vector.dy, vector.dx).direction;
    final n = Offset(math.cos(normal), math.sin(normal)) * width / 2;
    final path = Path()
      ..moveTo(shoulder.dx - n.dx * .76, shoulder.dy - n.dy * .76)
      ..quadraticBezierTo(
        shoulder.dx + n.dx * 1.15,
        shoulder.dy + n.dy * 1.15,
        shoulder.dx + vector.dx * .42 + n.dx,
        shoulder.dy + vector.dy * .42 + n.dy,
      )
      ..quadraticBezierTo(
        hip.dx + n.dx * .85,
        hip.dy + n.dy * .85,
        hip.dx + n.dx * .65,
        hip.dy + n.dy * .65,
      )
      ..lineTo(hip.dx - n.dx * .65, hip.dy - n.dy * .65)
      ..quadraticBezierTo(
        hip.dx - n.dx,
        hip.dy - n.dy,
        shoulder.dx + vector.dx * .4 - n.dx,
        shoulder.dy + vector.dy * .4 - n.dy,
      )
      ..quadraticBezierTo(
        shoulder.dx - n.dx * 1.15,
        shoulder.dy - n.dy * 1.15,
        shoulder.dx - n.dx * .76,
        shoulder.dy - n.dy * .76,
      )
      ..close();
    final fill = primary
        ? colors.primary.withOpacity(.88)
        : secondary
        ? Color.lerp(colors.primary, colors.onSurface, .43)!
        : Color.lerp(colors.onSurface, colors.surface, .12)!;
    canvas.drawShadow(path, colors.shadow.withOpacity(.2), 2, true);
    canvas.drawPath(path, _fill(fill));
    canvas.drawPath(path, _stroke(colors.onSurface.withOpacity(.22), 1.3));
    final highlight = Path()
      ..moveTo(shoulder.dx - n.dx * .45, shoulder.dy - n.dy * .45)
      ..quadraticBezierTo(
        shoulder.dx + vector.dx * .27,
        shoulder.dy + vector.dy * .27,
        hip.dx - n.dx * .18,
        hip.dy - n.dy * .18,
      );
    canvas.drawPath(highlight, _stroke(colors.surface.withOpacity(.22), 2));
  }

  void _movementArrow(Canvas canvas, Offset from, Offset to) {
    final paint = _stroke(colors.primary.withOpacity(.68), 2.2);
    canvas.drawLine(from, to, paint);
    final angle = math.atan2(to.dy - from.dy, to.dx - from.dx);
    for (final side in [-1, 1]) {
      final a = angle + math.pi + side * .56;
      canvas.drawLine(to, to + Offset(math.cos(a), math.sin(a)) * 7, paint);
    }
  }

  void _techniqueLabel(Canvas canvas, String text, Offset at) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: colors.onSurfaceVariant,
          fontSize: 9,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 105);
    painter.paint(canvas, at);
  }

  void _line(
    Canvas canvas,
    Offset a,
    Offset b, {
    double width = 8,
    Color? color,
  }) => canvas.drawLine(a, b, _stroke(color ?? colors.primary, width));

  void _joint(Canvas canvas, Offset point, {double radius = 5}) =>
      canvas.drawCircle(point, radius, _fill(colors.primary));

  void _head(Canvas canvas, Offset center) {
    canvas.drawCircle(center, 13, _fill(colors.onSurface));
    canvas.drawCircle(center.translate(-4, -4), 4, _fill(colors.surface));
  }

  void _dumbbell(Canvas canvas, Offset center, {bool vertical = false}) {
    final axis = vertical ? const Offset(0, 1) : const Offset(1, 0);
    final a = center - axis * 10;
    final b = center + axis * 10;
    _line(canvas, a, b, width: 3, color: colors.onSurfaceVariant);
    for (final p in [center - axis * 13, center + axis * 13]) {
      canvas.drawCircle(p, 5, _fill(colors.primary));
    }
  }

  void _barbell(
    Canvas canvas,
    double y, {
    double x1 = 90,
    double x2 = 280,
    double plate = 9,
  }) {
    _line(
      canvas,
      Offset(x1, y),
      Offset(x2, y),
      width: 4,
      color: colors.onSurfaceVariant,
    );
    for (final x in [x1 + 6, x1 + 14, x2 - 14, x2 - 6]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, y), width: plate, height: 34),
          const Radius.circular(3),
        ),
        _fill(colors.primary),
      );
    }
  }

  void _standingBody(
    Canvas canvas, {
    double hipY = 126,
    double shoulderY = 73,
    double headY = 44,
    double kneeY = 164,
    double ankleY = 201,
    double hipX = 174,
    double shoulderX = 174,
    Offset? leftElbow,
    Offset? leftWrist,
    Offset? rightElbow,
    Offset? rightWrist,
    double kneeShift = 0,
  }) {
    _head(canvas, Offset(shoulderX, headY));
    final shoulder = Offset(shoulderX, shoulderY);
    final hip = Offset(hipX, hipY);
    _line(canvas, shoulder, hip, width: 14, color: colors.onSurface);
    final leftS = Offset(shoulderX - 10, shoulderY + 2);
    final rightS = Offset(shoulderX + 10, shoulderY + 2);
    final leftH = Offset(hipX - 7, hipY);
    final rightH = Offset(hipX + 7, hipY);
    final le = leftElbow ?? Offset(shoulderX - 30, shoulderY + 34);
    final lw = leftWrist ?? Offset(shoulderX - 23, shoulderY + 63);
    final re = rightElbow ?? Offset(shoulderX + 30, shoulderY + 34);
    final rw = rightWrist ?? Offset(shoulderX + 23, shoulderY + 63);
    _line(canvas, leftS, le, width: 8, color: colors.onSurface);
    _line(canvas, le, lw, width: 8, color: colors.onSurface);
    _line(canvas, rightS, re, width: 8, color: colors.onSurface);
    _line(canvas, re, rw, width: 8, color: colors.onSurface);
    _joint(canvas, le);
    _joint(canvas, re);
    final leftK = Offset(hipX - 13 - kneeShift, kneeY);
    final rightK = Offset(hipX + 13 + kneeShift, kneeY);
    _line(canvas, leftH, leftK, width: 10, color: colors.onSurface);
    _line(
      canvas,
      leftK,
      Offset(hipX - 19, ankleY),
      width: 9,
      color: colors.onSurface,
    );
    _line(canvas, rightH, rightK, width: 10, color: colors.onSurface);
    _line(
      canvas,
      rightK,
      Offset(hipX + 19, ankleY),
      width: 9,
      color: colors.onSurface,
    );
    _joint(canvas, leftK);
    _joint(canvas, rightK);
    _line(
      canvas,
      Offset(hipX - 19, ankleY),
      Offset(hipX - 5, ankleY),
      width: 6,
      color: colors.onSurface,
    );
    _line(
      canvas,
      Offset(hipX + 19, ankleY),
      Offset(hipX + 32, ankleY),
      width: 6,
      color: colors.onSurface,
    );
  }

  void _drawBarbellCurl(Canvas canvas) {
    final shoulder = const Offset(174, 71);
    final hip = const Offset(174, 127);
    const head = Offset(174, 42);
    const leftShoulder = Offset(162, 76);
    const rightShoulder = Offset(186, 76);
    const leftElbow = Offset(154, 111);
    const rightElbow = Offset(194, 111);
    final barY = 157 - progress * 48;
    final leftWrist = Offset(158, barY);
    final rightWrist = Offset(190, barY);

    // Both arms stay close to the ribs; only the forearms hinge at the elbows.
    _premiumHead(canvas, head);
    _premiumTorso(canvas, shoulder, hip, width: 28);
    _premiumSegment(
      canvas,
      shoulder.translate(-8, 3),
      hip.translate(-7, 0),
      width: 12,
      primary: true,
    );
    _premiumSegment(
      canvas,
      shoulder.translate(8, 3),
      hip.translate(7, 0),
      width: 12,
      primary: true,
    );
    _premiumSegment(canvas, leftShoulder, leftElbow, width: 9, secondary: true);
    _premiumSegment(
      canvas,
      rightShoulder,
      rightElbow,
      width: 9,
      secondary: true,
    );
    _premiumSegment(canvas, leftElbow, leftWrist, width: 8, primary: true);
    _premiumSegment(canvas, rightElbow, rightWrist, width: 8, primary: true);
    _premiumJoint(canvas, leftElbow);
    _premiumJoint(canvas, rightElbow);
    _premiumJoint(canvas, leftWrist, radius: 4);
    _premiumJoint(canvas, rightWrist, radius: 4);
    _premiumSegment(
      canvas,
      hip.translate(-7, 0),
      const Offset(166, 162),
      width: 14,
      primary: true,
    );
    _premiumSegment(
      canvas,
      const Offset(166, 162),
      const Offset(166, 197),
      width: 11,
    );
    _premiumSegment(
      canvas,
      hip.translate(7, 0),
      const Offset(182, 162),
      width: 14,
      primary: true,
    );
    _premiumSegment(
      canvas,
      const Offset(182, 162),
      const Offset(182, 197),
      width: 11,
    );
    _premiumJoint(canvas, const Offset(166, 162), radius: 5);
    _premiumJoint(canvas, const Offset(182, 162), radius: 5);
    _premiumSegment(
      canvas,
      const Offset(166, 197),
      const Offset(151, 200),
      width: 7,
    );
    _premiumSegment(
      canvas,
      const Offset(182, 197),
      const Offset(197, 200),
      width: 7,
    );
    _premiumSegment(canvas, leftWrist, rightWrist, width: 4);
    for (final x in [143.0, 205.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, barY), width: 8, height: 22),
          const Radius.circular(2),
        ),
        _fill(colors.primary),
      );
    }
    _movementArrow(canvas, const Offset(224, 149), const Offset(224, 116));
    _techniqueLabel(canvas, 'Elbows stay tucked', const Offset(230, 129));
  }

  void _drawHammerCurl(Canvas canvas) {
    final wristY = 160 - 50 * progress;
    final elbowY = 111.0;
    final leftW = Offset(150, wristY);
    final rightW = Offset(198, wristY);
    _standingBody(
      canvas,
      leftElbow: Offset(151, elbowY),
      leftWrist: leftW,
      rightElbow: Offset(197, elbowY),
      rightWrist: rightW,
    );
    _dumbbell(canvas, leftW.translate(0, 5), vertical: true);
    _dumbbell(canvas, rightW.translate(0, 5), vertical: true);
  }

  void _drawBenchPress(Canvas canvas) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(84, 146, 207, 13),
        const Radius.circular(6),
      ),
      _fill(colors.onSurfaceVariant),
    );
    _premiumSegment(
      canvas,
      const Offset(110, 157),
      const Offset(110, 195),
      width: 7,
      secondary: true,
    );
    _premiumSegment(
      canvas,
      const Offset(267, 157),
      const Offset(267, 195),
      width: 7,
      secondary: true,
    );
    _premiumSegment(
      canvas,
      const Offset(103, 195),
      const Offset(274, 195),
      width: 7,
      secondary: true,
    );

    const shoulder = Offset(137, 134);
    const hip = Offset(226, 137);
    final barY = 54 + 58 * progress;
    final elbowY = 91 + 15 * progress;
    final leftElbow = Offset(151, elbowY);
    final rightElbow = Offset(155, elbowY + 3);
    final leftWrist = Offset(165, barY + 1);
    final rightWrist = Offset(168, barY + 4);

    _premiumSegment(
      canvas,
      const Offset(103, 29),
      const Offset(103, 83),
      width: 7,
      secondary: true,
    );
    _premiumSegment(
      canvas,
      const Offset(245, 29),
      const Offset(245, 83),
      width: 7,
      secondary: true,
    );
    _premiumSegment(
      canvas,
      const Offset(92, 82),
      const Offset(111, 82),
      width: 5,
      secondary: true,
    );
    _premiumSegment(
      canvas,
      const Offset(237, 82),
      const Offset(256, 82),
      width: 5,
      secondary: true,
    );

    _premiumHead(canvas, const Offset(106, 128));
    _premiumTorso(canvas, shoulder, hip, width: 27, secondary: true);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(157, 127), width: 28, height: 15),
      _fill(colors.primary.withOpacity(.78)),
    );
    _premiumSegment(
      canvas,
      hip,
      const Offset(257, 161),
      width: 14,
      secondary: true,
    );
    _premiumJoint(canvas, const Offset(257, 161), radius: 5);
    _premiumSegment(
      canvas,
      const Offset(257, 161),
      const Offset(286, 187),
      width: 11,
      secondary: true,
    );
    _premiumSegment(
      canvas,
      const Offset(286, 187),
      const Offset(311, 187),
      width: 7,
      secondary: true,
    );
    _premiumSegment(
      canvas,
      hip.translate(0, 4),
      const Offset(246, 165),
      width: 13,
      primary: true,
    );
    _premiumJoint(canvas, const Offset(246, 165), radius: 5, primary: true);
    _premiumSegment(
      canvas,
      const Offset(246, 165),
      const Offset(266, 192),
      width: 10,
    );
    _premiumSegment(
      canvas,
      const Offset(266, 192),
      const Offset(292, 192),
      width: 7,
    );

    _premiumSegment(
      canvas,
      shoulder.translate(-2, -2),
      leftElbow,
      width: 10,
      secondary: true,
    );
    _premiumSegment(canvas, leftElbow, leftWrist, width: 8, primary: true);
    _premiumSegment(
      canvas,
      shoulder.translate(7, 2),
      rightElbow,
      width: 10,
      primary: true,
    );
    _premiumSegment(canvas, rightElbow, rightWrist, width: 8, primary: true);
    _premiumJoint(canvas, leftElbow);
    _premiumJoint(canvas, rightElbow);
    _premiumJoint(canvas, leftWrist, radius: 4);
    _premiumJoint(canvas, rightWrist, radius: 4);
    _premiumSegment(
      canvas,
      Offset(113, barY),
      Offset(235, barY),
      width: 3,
      secondary: true,
    );
    _premiumSegment(canvas, Offset(149, barY), Offset(193, barY), width: 4);
    for (final x in [119.0, 126.0, 222.0, 229.0]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, barY), width: 6, height: 22),
          const Radius.circular(2),
        ),
        _fill(colors.primary),
      );
    }
    _movementArrow(canvas, const Offset(273, 61), const Offset(273, 111));
    _techniqueLabel(canvas, 'Lower with control', const Offset(278, 81));
  }

  void _drawShoulderPress(Canvas canvas) {
    final barY = 91 - 58 * progress;
    final elbowY = 91 - 42 * progress;
    final wristY = barY + 5;
    _standingBody(
      canvas,
      leftElbow: Offset(147, elbowY),
      leftWrist: Offset(151, wristY),
      rightElbow: Offset(201, elbowY),
      rightWrist: Offset(197, wristY),
    );
    _barbell(canvas, barY, x1: 119, x2: 229, plate: 8);
  }

  void _drawLateralRaise(Canvas canvas) {
    final lift = 55 * progress;
    _standingBody(
      canvas,
      leftElbow: Offset(148 - 35 * progress, 112 - lift * .75),
      leftWrist: Offset(143 - 58 * progress, 146 - lift),
      rightElbow: Offset(200 + 35 * progress, 112 - lift * .75),
      rightWrist: Offset(205 + 58 * progress, 146 - lift),
    );
    _dumbbell(canvas, Offset(143 - 58 * progress, 146 - lift));
    _dumbbell(canvas, Offset(205 + 58 * progress, 146 - lift));
  }

  void _drawLatPulldown(Canvas canvas, {bool closeGrip = false}) {
    _line(
      canvas,
      const Offset(85, 24),
      const Offset(85, 170),
      width: 8,
      color: colors.onSurfaceVariant,
    );
    _line(
      canvas,
      const Offset(85, 24),
      const Offset(275, 24),
      width: 8,
      color: colors.onSurfaceVariant,
    );
    _line(
      canvas,
      const Offset(275, 24),
      const Offset(275, 180),
      width: 8,
      color: colors.onSurfaceVariant,
    );
    _line(
      canvas,
      const Offset(94, 24),
      const Offset(94, 42),
      width: 2,
      color: colors.onSurfaceVariant,
    );
    canvas.drawCircle(const Offset(94, 45), 6, _fill(colors.primary));
    canvas.drawLine(
      const Offset(94, 51),
      const Offset(94, 30),
      _stroke(colors.onSurfaceVariant, 2),
    );
    final barY = 41 + 62 * progress;
    _line(
      canvas,
      Offset(94, 30),
      Offset(174, barY),
      width: 2,
      color: colors.primary,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(125, 151, 103, 10),
        const Radius.circular(4),
      ),
      _fill(colors.onSurfaceVariant),
    );
    _line(
      canvas,
      const Offset(147, 161),
      const Offset(147, 194),
      width: 7,
      color: colors.onSurfaceVariant,
    );
    _line(
      canvas,
      const Offset(206, 161),
      const Offset(206, 194),
      width: 7,
      color: colors.onSurfaceVariant,
    );
    _head(canvas, const Offset(176, 93));
    _line(
      canvas,
      const Offset(176, 109),
      const Offset(176, 151),
      width: 13,
      color: colors.onSurface,
    );
    const leftS = Offset(169, 113);
    const rightS = Offset(183, 113);
    final elbowY = 52 + 39 * progress;
    final leftE = Offset(139 - 12 * progress, elbowY);
    final rightE = Offset(213 + 12 * progress, elbowY);
    final spread = closeGrip ? 38.0 : 68.0;
    final leftW = Offset(176 - spread, barY);
    final rightW = Offset(176 + spread, barY);
    _line(canvas, leftS, leftE, width: 8, color: colors.onSurface);
    _line(canvas, leftE, leftW, width: 8, color: colors.onSurface);
    _line(canvas, rightS, rightE, width: 8, color: colors.onSurface);
    _line(canvas, rightE, rightW, width: 8, color: colors.onSurface);
    _joint(canvas, leftE);
    _joint(canvas, rightE);
    _line(
      canvas,
      Offset(176 - spread - 9, barY),
      Offset(176 + spread + 9, barY),
      width: 4,
      color: colors.onSurfaceVariant,
    );
    _line(
      canvas,
      Offset(176 - spread, barY - 5),
      Offset(176 - spread, barY + 5),
      width: 3,
      color: colors.primary,
    );
    _line(
      canvas,
      Offset(176 + spread, barY - 5),
      Offset(176 + spread, barY + 5),
      width: 3,
      color: colors.primary,
    );
    _line(
      canvas,
      const Offset(168, 151),
      const Offset(145, 171),
      width: 9,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(145, 171),
      const Offset(132, 192),
      width: 8,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(181, 151),
      const Offset(204, 171),
      width: 9,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(204, 171),
      const Offset(217, 192),
      width: 8,
      color: colors.onSurface,
    );
  }

  void _drawSeatedRow(Canvas canvas) {
    _line(
      canvas,
      const Offset(55, 190),
      const Offset(91, 190),
      width: 7,
      color: colors.onSurfaceVariant,
    );
    _line(
      canvas,
      const Offset(69, 190),
      const Offset(69, 205),
      width: 6,
      color: colors.onSurfaceVariant,
    );
    _line(
      canvas,
      const Offset(83, 190),
      const Offset(83, 205),
      width: 6,
      color: colors.onSurfaceVariant,
    );
    final handleX = 108 + 48 * progress;
    _line(
      canvas,
      const Offset(50, 42),
      Offset(handleX, 158),
      width: 2,
      color: colors.primary,
    );
    _line(
      canvas,
      const Offset(50, 38),
      const Offset(50, 206),
      width: 6,
      color: colors.onSurfaceVariant,
    );
    _head(canvas, const Offset(218, 74));
    const shoulder = Offset(205, 91);
    const hip = Offset(169, 142);
    _line(canvas, shoulder, hip, width: 14, color: colors.onSurface);
    final elbow = Offset(195 - 28 * progress, 116);
    final wrist = Offset(handleX, 158);
    _line(canvas, shoulder, elbow, width: 8, color: colors.onSurface);
    _line(canvas, elbow, wrist, width: 8, color: colors.onSurface);
    _joint(canvas, elbow);
    _line(
      canvas,
      hip,
      const Offset(181, 178),
      width: 10,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(181, 178),
      const Offset(118, 178),
      width: 9,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(169, 142),
      const Offset(159, 178),
      width: 10,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(159, 178),
      const Offset(118, 178),
      width: 9,
      color: colors.onSurface,
    );
    _joint(canvas, const Offset(169, 142));
    _line(
      canvas,
      Offset(handleX - 8, 158),
      Offset(handleX + 8, 158),
      width: 5,
      color: colors.onSurfaceVariant,
    );
  }

  void _drawSquat(Canvas canvas) {
    final shoulder = Offset(174 + 17 * progress, 73 + 12 * progress);
    final hip = Offset(174 - 29 * progress, 128 + 23 * progress);
    final knee = Offset(168 + 24 * progress, 161 + 6 * progress);
    const ankle = Offset(168, 198);
    final head = Offset(174 + 19 * progress, 43 + 12 * progress);
    const foot = Offset(197, 201);

    // Side profile: the torso inclines naturally as the hips travel back,
    // knees flex forward, and the ankle and foot remain planted.
    _premiumHead(canvas, head);
    _premiumTorso(canvas, shoulder, hip, width: 25, secondary: true);
    final elbow = Offset(shoulder.dx + 6, shoulder.dy + 27);
    final wrist = Offset(shoulder.dx + 20, shoulder.dy + 43);
    _premiumSegment(canvas, shoulder.translate(-2, 4), elbow, width: 8);
    _premiumSegment(canvas, elbow, wrist, width: 7);
    _premiumJoint(canvas, elbow, radius: 4);
    _premiumJoint(canvas, wrist, radius: 3.5);
    _premiumSegment(canvas, wrist, wrist.translate(7, -1), width: 4);

    // Far-side leg is offset and muted to separate it visually from the near leg.
    _premiumSegment(
      canvas,
      hip.translate(-3, 2),
      knee.translate(-10, 1),
      width: 15,
      secondary: true,
    );
    _premiumJoint(canvas, knee.translate(-10, 1), radius: 5);
    _premiumSegment(
      canvas,
      knee.translate(-10, 1),
      ankle.translate(-10, 0),
      width: 11,
      secondary: true,
    );
    _premiumSegment(
      canvas,
      ankle.translate(-10, 0),
      foot.translate(-10, -1),
      width: 7,
      secondary: true,
    );
    _premiumSegment(
      canvas,
      hip.translate(-3, 0),
      knee,
      width: 17,
      primary: true,
    );
    _premiumJoint(canvas, knee, radius: 6, primary: true);
    _premiumSegment(canvas, knee, ankle, width: 13);
    _premiumSegment(canvas, ankle, foot, width: 8);
    _premiumSegment(
      canvas,
      const Offset(24, 204),
      const Offset(336, 204),
      width: 1.5,
    );
    _movementArrow(canvas, const Offset(225, 141), const Offset(225, 171));
    _techniqueLabel(canvas, 'Hips back · feet planted', const Offset(229, 151));
  }

  void _drawLegPress(Canvas canvas) {
    _line(
      canvas,
      const Offset(270, 38),
      const Offset(330, 181),
      width: 8,
      color: colors.onSurfaceVariant,
    );
    _line(
      canvas,
      const Offset(287, 33),
      const Offset(343, 174),
      width: 8,
      color: colors.onSurfaceVariant,
    );
    _line(
      canvas,
      const Offset(263, 29),
      const Offset(328, 29),
      width: 7,
      color: colors.onSurfaceVariant,
    );
    _line(
      canvas,
      const Offset(308, 167),
      const Offset(308, 193),
      width: 8,
      color: colors.onSurfaceVariant,
    );
    _line(
      canvas,
      const Offset(308, 193),
      const Offset(341, 193),
      width: 8,
      color: colors.onSurfaceVariant,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(113, 145, 94, 13),
        const Radius.circular(5),
      ),
      _fill(colors.onSurfaceVariant),
    );
    _line(
      canvas,
      const Offset(139, 157),
      const Offset(139, 191),
      width: 7,
      color: colors.onSurfaceVariant,
    );
    _line(
      canvas,
      const Offset(192, 157),
      const Offset(192, 191),
      width: 7,
      color: colors.onSurfaceVariant,
    );
    _head(canvas, const Offset(118, 108));
    _line(
      canvas,
      const Offset(132, 114),
      const Offset(197, 138),
      width: 14,
      color: colors.onSurface,
    );
    final knee = Offset(219 + 18 * progress, 143 - 9 * progress);
    final ankle = Offset(263 + 21 * progress, 121 - 12 * progress);
    _line(
      canvas,
      const Offset(197, 138),
      knee,
      width: 11,
      color: colors.onSurface,
    );
    _line(canvas, knee, ankle, width: 10, color: colors.onSurface);
    _line(
      canvas,
      ankle,
      Offset(282 + 20 * progress, 111 - 12 * progress),
      width: 8,
      color: colors.onSurface,
    );
    _joint(canvas, knee);
    _joint(canvas, ankle);
    _line(
      canvas,
      const Offset(133, 117),
      const Offset(118, 134),
      width: 8,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(118, 134),
      const Offset(106, 151),
      width: 8,
      color: colors.onSurface,
    );
  }

  void _drawRomanianDeadlift(Canvas canvas) {
    final hinge = progress;
    final shoulder = Offset(174 - 31 * hinge, 74 + 31 * hinge);
    final head = Offset(174 - 49 * hinge, 45 + 39 * hinge);
    const hip = Offset(174, 126);
    final knee = Offset(162 + 10 * hinge, 165);
    final barY = 120 + 49 * hinge;
    _head(canvas, head);
    _line(canvas, shoulder, hip, width: 14, color: colors.onSurface);
    final elbow = Offset(shoulder.dx + 16, shoulder.dy + 24);
    final wrist = Offset(174 + 2 * hinge, barY);
    _line(
      canvas,
      shoulder.translate(-7, 0),
      elbow,
      width: 8,
      color: colors.onSurface,
    );
    _line(
      canvas,
      elbow,
      wrist.translate(-5, 0),
      width: 8,
      color: colors.onSurface,
    );
    _line(
      canvas,
      shoulder.translate(7, 0),
      elbow.translate(13, 0),
      width: 8,
      color: colors.onSurface,
    );
    _line(
      canvas,
      elbow.translate(13, 0),
      wrist.translate(5, 0),
      width: 8,
      color: colors.onSurface,
    );
    _joint(canvas, elbow);
    _line(
      canvas,
      Offset(hip.dx - 6, hip.dy),
      knee,
      width: 11,
      color: colors.onSurface,
    );
    _line(
      canvas,
      knee,
      Offset(hip.dx - 14, 201),
      width: 9,
      color: colors.onSurface,
    );
    _line(
      canvas,
      Offset(hip.dx + 6, hip.dy),
      knee.translate(21, 0),
      width: 11,
      color: colors.onSurface,
    );
    _line(
      canvas,
      knee.translate(21, 0),
      Offset(hip.dx + 21, 201),
      width: 9,
      color: colors.onSurface,
    );
    _joint(canvas, knee);
    _joint(canvas, knee.translate(21, 0));
    _line(
      canvas,
      Offset(hip.dx - 14, 201),
      Offset(hip.dx - 3, 201),
      width: 6,
      color: colors.onSurface,
    );
    _line(
      canvas,
      Offset(hip.dx + 21, 201),
      Offset(hip.dx + 33, 201),
      width: 6,
      color: colors.onSurface,
    );
    _barbell(canvas, barY, x1: 136, x2: 211, plate: 8);
  }

  void _drawBenchVariation(Canvas canvas, String id) {
    final decline = id == 'decline_bench_press';
    final incline =
        id == 'incline_bench_press' || id == 'incline_dumbbell_press';
    final dumbbells = id.contains('dumbbell');
    final padY = decline
        ? 151.0
        : incline
        ? 130.0
        : 143.0;
    final barY =
        (decline
            ? 125.0
            : incline
            ? 113.0
            : 128.0) -
        53 * progress;
    final shoulder = Offset(139, padY - 11);
    canvas.drawLine(
      Offset(106, padY + 10),
      Offset(264, padY - (incline ? 24 : 0) + (decline ? 10 : 0)),
      _stroke(colors.onSurfaceVariant, 11),
    );
    _line(
      canvas,
      Offset(119, padY + 15),
      const Offset(119, 195),
      width: 6,
      color: colors.onSurfaceVariant,
    );
    _line(
      canvas,
      Offset(250, padY + 10),
      const Offset(250, 195),
      width: 6,
      color: colors.onSurfaceVariant,
    );
    _line(
      canvas,
      const Offset(112, 195),
      const Offset(257, 195),
      width: 6,
      color: colors.onSurfaceVariant,
    );
    _head(canvas, Offset(112, padY - 15));
    _line(
      canvas,
      shoulder,
      Offset(238, padY - 1),
      width: 14,
      color: colors.onSurface,
    );
    _line(
      canvas,
      Offset(238, padY - 1),
      Offset(278, padY + 24),
      width: 10,
      color: colors.onSurface,
    );
    _line(
      canvas,
      Offset(278, padY + 24),
      Offset(308, padY + 24),
      width: 8,
      color: colors.onSurface,
    );
    for (final side in [-1.0, 1.0]) {
      final shoulderPoint = Offset(140, padY - 14 + side * 8);
      final elbow = Offset(158, barY + 15 + side * 12);
      final wrist = Offset(170 + side * (dumbbells ? 13 : 0), barY);
      _line(canvas, shoulderPoint, elbow, width: 8, color: colors.onSurface);
      _line(canvas, elbow, wrist, width: 8, color: colors.onSurface);
      _joint(canvas, elbow);
      if (dumbbells) _dumbbell(canvas, wrist);
    }
    if (!dumbbells) {
      final grip = id == 'close_grip_bench_press' ? 23.0 : 77.0;
      _barbell(canvas, barY, x1: 170 - grip, x2: 170 + grip, plate: 8);
    }
  }

  void _drawMachineChestPress(Canvas canvas) {
    _line(
      canvas,
      const Offset(266, 39),
      const Offset(266, 194),
      width: 9,
      color: colors.onSurfaceVariant,
    );
    _line(
      canvas,
      const Offset(266, 43),
      const Offset(319, 43),
      width: 8,
      color: colors.onSurfaceVariant,
    );
    _line(
      canvas,
      const Offset(266, 184),
      const Offset(321, 184),
      width: 7,
      color: colors.onSurfaceVariant,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(129, 151, 92, 12),
        const Radius.circular(5),
      ),
      _fill(colors.onSurfaceVariant),
    );
    _line(
      canvas,
      const Offset(153, 163),
      const Offset(153, 194),
      width: 7,
      color: colors.onSurfaceVariant,
    );
    _line(
      canvas,
      const Offset(203, 163),
      const Offset(203, 194),
      width: 7,
      color: colors.onSurfaceVariant,
    );
    _head(canvas, const Offset(174, 76));
    _line(
      canvas,
      const Offset(174, 94),
      const Offset(174, 151),
      width: 14,
      color: colors.onSurface,
    );
    final handX = 217 + 29 * progress;
    for (final y in [111.0, 127.0]) {
      _line(
        canvas,
        Offset(165, y),
        Offset(192, y),
        width: 8,
        color: colors.onSurface,
      );
      _line(
        canvas,
        Offset(192, y),
        Offset(handX, y),
        width: 8,
        color: colors.onSurface,
      );
      _joint(canvas, Offset(192, y));
    }
    _line(
      canvas,
      const Offset(209, 99),
      const Offset(209, 139),
      width: 7,
      color: colors.primary,
    );
    _line(
      canvas,
      const Offset(209, 99),
      const Offset(258, 69),
      width: 5,
      color: colors.onSurfaceVariant,
    );
    _line(
      canvas,
      const Offset(209, 139),
      const Offset(258, 153),
      width: 5,
      color: colors.onSurfaceVariant,
    );
  }

  void _drawFly(Canvas canvas, {required bool cable}) {
    if (cable) {
      for (final x in [54.0, 306.0]) {
        _line(
          canvas,
          Offset(x, 47),
          Offset(x, 190),
          width: 7,
          color: colors.onSurfaceVariant,
        );
        canvas.drawCircle(Offset(x, 178), 6, _fill(colors.primary));
      }
    } else {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(125, 146, 104, 13),
          const Radius.circular(5),
        ),
        _fill(colors.onSurfaceVariant),
      );
    }
    _head(canvas, const Offset(174, 47));
    final shoulder = const Offset(174, 78);
    _line(
      canvas,
      shoulder,
      const Offset(174, 137),
      width: 14,
      color: colors.onSurface,
    );
    final spread = 71 - 55 * progress;
    final elbowY = 99 - 7 * progress;
    final wristY = 117 - 24 * progress;
    for (final side in [-1.0, 1.0]) {
      final elbow = Offset(174 + side * spread * .72, elbowY);
      final wrist = Offset(174 + side * spread, wristY);
      _line(canvas, Offset(167, 83), elbow, width: 8, color: colors.onSurface);
      _line(canvas, elbow, wrist, width: 8, color: colors.onSurface);
      _joint(canvas, elbow);
      if (cable)
        _line(
          canvas,
          Offset(side < 0 ? 54 : 306, 178),
          wrist,
          width: 2,
          color: colors.primary,
        );
      else
        canvas.drawCircle(wrist, 6, _fill(colors.onSurfaceVariant));
    }
    if (!cable) {
      _line(
        canvas,
        const Offset(150, 158),
        const Offset(150, 191),
        width: 6,
        color: colors.onSurfaceVariant,
      );
      _line(
        canvas,
        const Offset(211, 158),
        const Offset(211, 191),
        width: 6,
        color: colors.onSurfaceVariant,
      );
    }
  }

  void _drawDips(Canvas canvas) {
    for (final x in [125.0, 223.0]) {
      _line(
        canvas,
        Offset(x, 89),
        Offset(x, 190),
        width: 7,
        color: colors.onSurfaceVariant,
      );
      _line(
        canvas,
        Offset(x - 15, 91),
        Offset(x + 15, 91),
        width: 7,
        color: colors.onSurfaceVariant,
      );
    }
    final dip = 25 * progress;
    _head(canvas, Offset(174, 53 + dip));
    _line(
      canvas,
      Offset(174, 69 + dip),
      Offset(174, 124 + dip),
      width: 14,
      color: colors.onSurface,
    );
    final elbowY = 94 + dip;
    for (final side in [-1.0, 1.0]) {
      final shoulder = Offset(166 + side * 6, 79 + dip);
      final elbow = Offset(145 + side * 29, elbowY);
      final wrist = Offset(125 + side * 49, 91);
      _line(canvas, shoulder, elbow, width: 8, color: colors.onSurface);
      _line(canvas, elbow, wrist, width: 8, color: colors.onSurface);
      _joint(canvas, elbow);
      _line(
        canvas,
        Offset(166 + side * 7, 124 + dip),
        Offset(154 + side * 13, 167 + dip),
        width: 9,
        color: colors.onSurface,
      );
      _line(
        canvas,
        Offset(154 + side * 13, 167 + dip),
        Offset(155 + side * 13, 184),
        width: 8,
        color: colors.onSurface,
      );
    }
  }

  void _drawRowVariation(Canvas canvas, String id) {
    if (id == 'barbell_row') {
      final pull = progress;
      final shoulder = Offset(148 - 11 * pull, 83 + 20 * pull);
      final head = shoulder.translate(-19, -25);
      const hip = Offset(193, 139);
      final barY = 171 - 36 * pull;
      _head(canvas, head);
      _line(canvas, shoulder, hip, width: 14, color: colors.onSurface);
      for (final side in [-1.0, 1.0]) {
        final elbow = Offset(158 + side * 16, 119 - 13 * pull);
        final wrist = Offset(174 + side * 21, barY);
        _line(
          canvas,
          shoulder.translate(0, side * 6),
          elbow,
          width: 8,
          color: colors.onSurface,
        );
        _line(canvas, elbow, wrist, width: 8, color: colors.onSurface);
        _joint(canvas, elbow);
        final knee = Offset(178 + side * 13, 169);
        _line(
          canvas,
          Offset(hip.dx + side * 5, hip.dy),
          knee,
          width: 10,
          color: colors.onSurface,
        );
        _line(
          canvas,
          knee,
          Offset(177 + side * 18, 199),
          width: 9,
          color: colors.onSurface,
        );
      }
      _barbell(canvas, barY, x1: 132, x2: 218, plate: 8);
      return;
    }
    if (id == 'chest_supported_row') {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(130, 113, 69, 13),
          const Radius.circular(5),
        ),
        _fill(colors.onSurfaceVariant),
      );
      _line(
        canvas,
        const Offset(176, 125),
        const Offset(176, 189),
        width: 8,
        color: colors.onSurfaceVariant,
      );
      _head(canvas, const Offset(164, 64));
      _line(
        canvas,
        const Offset(164, 82),
        const Offset(172, 117),
        width: 14,
        color: colors.onSurface,
      );
      final elbowX = 121 + 42 * progress;
      final wristX = 115 + 58 * progress;
      for (final y in [102.0, 110.0]) {
        _line(
          canvas,
          Offset(159, 87),
          Offset(elbowX, y),
          width: 8,
          color: colors.onSurface,
        );
        _line(
          canvas,
          Offset(elbowX, y),
          Offset(wristX, y + 22),
          width: 8,
          color: colors.onSurface,
        );
        _joint(canvas, Offset(elbowX, y));
        _dumbbell(canvas, Offset(wristX, y + 22));
      }
      return;
    }
    if (id == 't_bar_row') {
      _line(
        canvas,
        const Offset(81, 191),
        const Offset(278, 191),
        width: 6,
        color: colors.onSurfaceVariant,
      );
      _line(
        canvas,
        const Offset(89, 190),
        const Offset(202, 139),
        width: 5,
        color: colors.onSurfaceVariant,
      );
      canvas.drawCircle(const Offset(89, 190), 10, _fill(colors.primary));
      final hand = Offset(194, 139 - 30 * progress);
      _standingBody(
        canvas,
        shoulderY: 94,
        headY: 66,
        hipY: 146,
        kneeY: 171,
        leftElbow: Offset(150, 118),
        leftWrist: hand,
        rightElbow: Offset(200, 118),
        rightWrist: hand.translate(8, 0),
      );
      _line(
        canvas,
        const Offset(89, 190),
        hand,
        width: 4,
        color: colors.onSurfaceVariant,
      );
      _joint(canvas, hand);
      return;
    }
    _line(
      canvas,
      const Offset(73, 89),
      const Offset(119, 128),
      width: 7,
      color: colors.onSurfaceVariant,
    );
    _head(canvas, const Offset(174, 52));
    _line(
      canvas,
      const Offset(174, 70),
      const Offset(174, 130),
      width: 14,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(174, 130),
      const Offset(157, 167),
      width: 10,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(157, 167),
      const Offset(157, 197),
      width: 8,
      color: colors.onSurface,
    );
    final elbow = Offset(130, 91);
    final wrist = Offset(106 + 35 * progress, 125 + 24 * progress);
    _line(
      canvas,
      const Offset(167, 78),
      elbow,
      width: 8,
      color: colors.onSurface,
    );
    _line(canvas, elbow, wrist, width: 8, color: colors.onSurface);
    _joint(canvas, elbow);
    _dumbbell(canvas, wrist);
  }

  void _drawConventionalDeadlift(Canvas canvas) {
    final lift = progress;
    final hipY = 141 - 17 * lift;
    final shoulder = Offset(164 - 16 * lift, 95 - 22 * lift);
    final head = shoulder.translate(-24, -23);
    final barY = 177 - 58 * lift;
    _head(canvas, head);
    final hip = Offset(177, hipY);
    _line(canvas, shoulder, hip, width: 14, color: colors.onSurface);
    for (final side in [-1.0, 1.0]) {
      final knee = Offset(177 + side * 15, 165 - 17 * lift);
      final shoulderSide = shoulder.translate(side * 7, 3);
      final wrist = Offset(177 + side * 16, barY);
      _line(
        canvas,
        Offset(hip.dx + side * 6, hip.dy),
        knee,
        width: 10,
        color: colors.onSurface,
      );
      _line(
        canvas,
        knee,
        Offset(177 + side * 18, 199),
        width: 9,
        color: colors.onSurface,
      );
      _line(
        canvas,
        shoulderSide,
        Offset(wrist.dx, shoulder.dy + 24),
        width: 8,
        color: colors.onSurface,
      );
      _line(
        canvas,
        Offset(wrist.dx, shoulder.dy + 24),
        wrist,
        width: 8,
        color: colors.onSurface,
      );
      _joint(canvas, knee);
    }
    _barbell(canvas, barY, x1: 116, x2: 239, plate: 9);
  }

  void _drawPullups(Canvas canvas) {
    _line(
      canvas,
      const Offset(99, 33),
      const Offset(263, 33),
      width: 9,
      color: colors.onSurfaceVariant,
    );
    _line(
      canvas,
      const Offset(108, 33),
      const Offset(108, 196),
      width: 7,
      color: colors.onSurfaceVariant,
    );
    _line(
      canvas,
      const Offset(254, 33),
      const Offset(254, 196),
      width: 7,
      color: colors.onSurfaceVariant,
    );
    final rise = 27 * progress;
    _head(canvas, Offset(180, 62 - rise));
    _line(
      canvas,
      Offset(180, 80 - rise),
      Offset(180, 132 - rise),
      width: 14,
      color: colors.onSurface,
    );
    for (final side in [-1.0, 1.0]) {
      final shoulder = Offset(172 + side * 6, 84 - rise);
      final elbow = Offset(139 + side * 18, 57 - 9 * progress);
      final wrist = Offset(136 + side * 20, 34);
      _line(canvas, shoulder, elbow, width: 8, color: colors.onSurface);
      _line(canvas, elbow, wrist, width: 8, color: colors.onSurface);
      _joint(canvas, elbow);
      _line(
        canvas,
        Offset(174 + side * 6, 132 - rise),
        Offset(163 + side * 13, 174 - rise),
        width: 9,
        color: colors.onSurface,
      );
      _line(
        canvas,
        Offset(163 + side * 13, 174 - rise),
        Offset(160 + side * 13, 194 - rise),
        width: 8,
        color: colors.onSurface,
      );
    }
  }

  void _drawMachineShoulderPress(Canvas canvas) {
    _line(
      canvas,
      const Offset(111, 35),
      const Offset(111, 192),
      width: 8,
      color: colors.onSurfaceVariant,
    );
    _line(
      canvas,
      const Offset(111, 38),
      const Offset(248, 38),
      width: 7,
      color: colors.onSurfaceVariant,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(130, 148, 88, 12),
        const Radius.circular(5),
      ),
      _fill(colors.onSurfaceVariant),
    );
    _head(canvas, const Offset(174, 82));
    _line(
      canvas,
      const Offset(174, 101),
      const Offset(174, 149),
      width: 14,
      color: colors.onSurface,
    );
    final handY = 112 - 55 * progress;
    for (final side in [-1.0, 1.0]) {
      final shoulder = Offset(168 + side * 7, 108);
      final elbow = Offset(145 + side * 23, 106 - 30 * progress);
      final wrist = Offset(137 + side * 37, handY);
      _line(canvas, shoulder, elbow, width: 8, color: colors.onSurface);
      _line(canvas, elbow, wrist, width: 8, color: colors.onSurface);
      _joint(canvas, elbow);
      _line(
        canvas,
        wrist,
        Offset(wrist.dx, wrist.dy + 18),
        width: 6,
        color: colors.primary,
      );
    }
    _line(
      canvas,
      const Offset(126, 111),
      const Offset(126, 151),
      width: 6,
      color: colors.onSurfaceVariant,
    );
    _line(
      canvas,
      const Offset(222, 111),
      const Offset(222, 151),
      width: 6,
      color: colors.onSurfaceVariant,
    );
  }

  void _drawArnoldPress(Canvas canvas) {
    final handY = 112 - 56 * progress;
    final handX = 174 - 20 * (1 - progress);
    _standingBody(
      canvas,
      leftElbow: Offset(147, 104 - 25 * progress),
      leftWrist: Offset(handX, handY),
      rightElbow: Offset(201, 104 - 25 * progress),
      rightWrist: Offset(348 - handX, handY),
    );
    _dumbbell(canvas, Offset(handX, handY), vertical: progress < .35);
    _dumbbell(canvas, Offset(348 - handX, handY), vertical: progress < .35);
    _line(
      canvas,
      Offset(154, handY),
      Offset(155 + 13 * progress, handY - 6),
      width: 3,
      color: colors.primary,
    );
    _line(
      canvas,
      Offset(194, handY),
      Offset(193 - 13 * progress, handY - 6),
      width: 3,
      color: colors.primary,
    );
  }

  void _drawCableLateralRaise(Canvas canvas) {
    _line(
      canvas,
      const Offset(71, 151),
      const Offset(71, 198),
      width: 6,
      color: colors.onSurfaceVariant,
    );
    canvas.drawCircle(const Offset(71, 155), 7, _fill(colors.primary));
    final wrist = Offset(145 - 49 * progress, 145 - 48 * progress);
    _standingBody(
      canvas,
      leftElbow: Offset(148 - 26 * progress, 119 - 30 * progress),
      leftWrist: wrist,
      rightElbow: const Offset(202, 108),
      rightWrist: const Offset(197, 136),
    );
    _line(
      canvas,
      const Offset(71, 155),
      wrist,
      width: 2,
      color: colors.primary,
    );
    _dumbbell(canvas, const Offset(197, 136));
  }

  void _drawRearDeltFly(Canvas canvas) {
    final lift = progress;
    _head(canvas, Offset(159 - 17 * lift, 48 + 25 * lift));
    final shoulder = Offset(164 - 16 * lift, 79 + 23 * lift);
    final hip = const Offset(188, 140);
    _line(canvas, shoulder, hip, width: 14, color: colors.onSurface);
    final elbowY = 112 - 21 * lift;
    final wristY = 144 - 43 * lift;
    for (final side in [-1.0, 1.0]) {
      final elbow = Offset(163 + side * (22 + 35 * lift), elbowY);
      final wrist = Offset(165 + side * (34 + 59 * lift), wristY);
      _line(
        canvas,
        shoulder.translate(side * 5, 0),
        elbow,
        width: 8,
        color: colors.onSurface,
      );
      _line(canvas, elbow, wrist, width: 8, color: colors.onSurface);
      _joint(canvas, elbow);
      _dumbbell(canvas, wrist);
    }
    _line(
      canvas,
      Offset(hip.dx - 5, hip.dy),
      const Offset(167, 178),
      width: 10,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(167, 178),
      const Offset(160, 200),
      width: 9,
      color: colors.onSurface,
    );
    _line(
      canvas,
      Offset(hip.dx + 5, hip.dy),
      const Offset(211, 178),
      width: 10,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(211, 178),
      const Offset(220, 200),
      width: 9,
      color: colors.onSurface,
    );
  }

  void _drawFacePull(Canvas canvas) {
    _line(
      canvas,
      const Offset(59, 49),
      const Offset(59, 194),
      width: 7,
      color: colors.onSurfaceVariant,
    );
    final handle = Offset(119 + 35 * progress, 72 + 9 * progress);
    _line(
      canvas,
      const Offset(59, 60),
      handle,
      width: 2,
      color: colors.primary,
    );
    _head(canvas, const Offset(200, 48));
    _line(
      canvas,
      const Offset(200, 67),
      const Offset(200, 132),
      width: 14,
      color: colors.onSurface,
    );
    for (final side in [-1.0, 1.0]) {
      final shoulder = Offset(192 + side * 7, 78);
      final elbow = Offset(162 + side * 28, 73);
      final wrist = Offset(handle.dx + side * 9, handle.dy);
      _line(canvas, shoulder, elbow, width: 8, color: colors.onSurface);
      _line(canvas, elbow, wrist, width: 8, color: colors.onSurface);
      _joint(canvas, elbow);
    }
    _standingLegs(canvas, 200, 132);
  }

  void _drawCurlVariation(Canvas canvas, String id) {
    if (id == 'ez_bar_curl') {
      final wristY = 160 - 50 * progress;
      _standingBody(
        canvas,
        leftElbow: const Offset(151, 111),
        leftWrist: Offset(151, wristY),
        rightElbow: const Offset(197, 111),
        rightWrist: Offset(197, wristY),
      );
      _line(
        canvas,
        const Offset(146, 111),
        const Offset(155, 119),
        width: 4,
        color: colors.onSurfaceVariant,
      );
      _line(
        canvas,
        const Offset(155, 119),
        Offset(174, wristY),
        width: 4,
        color: colors.onSurfaceVariant,
      );
      _line(
        canvas,
        Offset(174, wristY),
        Offset(193, wristY - 8),
        width: 4,
        color: colors.onSurfaceVariant,
      );
      for (final x in [146.0, 193.0]) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(x, wristY), width: 7, height: 24),
            const Radius.circular(3),
          ),
          _fill(colors.primary),
        );
      }
      return;
    }
    if (id == 'preacher_curl') {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(132, 112, 77, 14),
          const Radius.circular(5),
        ),
        _fill(colors.onSurfaceVariant),
      );
      _line(
        canvas,
        const Offset(174, 126),
        const Offset(174, 191),
        width: 8,
        color: colors.onSurfaceVariant,
      );
      _head(canvas, const Offset(174, 47));
      _line(
        canvas,
        const Offset(174, 65),
        const Offset(174, 120),
        width: 14,
        color: colors.onSurface,
      );
      final wristY = 157 - 44 * progress;
      final elbow = const Offset(157, 109);
      final wrist = Offset(148, wristY);
      _line(
        canvas,
        const Offset(166, 78),
        elbow,
        width: 9,
        color: colors.onSurface,
      );
      _line(canvas, elbow, wrist, width: 8, color: colors.onSurface);
      _joint(canvas, elbow);
      _line(
        canvas,
        const Offset(122, 91),
        Offset(122, wristY),
        width: 2,
        color: colors.onSurfaceVariant,
      );
      _line(
        canvas,
        Offset(122, wristY),
        wrist,
        width: 3,
        color: colors.primary,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: wrist, width: 26, height: 7),
          const Radius.circular(3),
        ),
        _fill(colors.onSurfaceVariant),
      );
      return;
    }
    _line(
      canvas,
      const Offset(68, 61),
      const Offset(68, 196),
      width: 7,
      color: colors.onSurfaceVariant,
    );
    final wristY = 158 - 50 * progress;
    _standingBody(
      canvas,
      leftElbow: const Offset(151, 111),
      leftWrist: Offset(151, wristY),
      rightElbow: const Offset(197, 111),
      rightWrist: Offset(197, wristY),
    );
    _line(
      canvas,
      const Offset(68, 61),
      Offset(151, wristY),
      width: 2,
      color: colors.primary,
    );
    _line(
      canvas,
      const Offset(68, 61),
      Offset(197, wristY),
      width: 2,
      color: colors.primary,
    );
    _line(
      canvas,
      Offset(148, wristY),
      Offset(200, wristY),
      width: 4,
      color: colors.onSurfaceVariant,
    );
    for (final x in [148.0, 200.0]) {
      canvas.drawCircle(Offset(x, wristY), 5, _fill(colors.primary));
    }
  }

  void _drawPushdown(Canvas canvas, {required bool rope}) {
    _line(
      canvas,
      const Offset(254, 35),
      const Offset(254, 192),
      width: 7,
      color: colors.onSurfaceVariant,
    );
    final wristY = 112 + 39 * progress;
    _line(
      canvas,
      const Offset(254, 45),
      Offset(190, wristY),
      width: 2,
      color: colors.primary,
    );
    _standingBody(
      canvas,
      leftElbow: const Offset(151, 108),
      leftWrist: Offset(151, wristY),
      rightElbow: const Offset(197, 108),
      rightWrist: Offset(197, wristY),
    );
    if (rope) {
      _line(
        canvas,
        Offset(151, wristY),
        Offset(143, wristY + 13),
        width: 4,
        color: colors.onSurfaceVariant,
      );
      _line(
        canvas,
        Offset(197, wristY),
        Offset(205, wristY + 13),
        width: 4,
        color: colors.onSurfaceVariant,
      );
    } else {
      _line(
        canvas,
        Offset(148, wristY),
        Offset(200, wristY),
        width: 5,
        color: colors.onSurfaceVariant,
      );
    }
  }

  void _drawTricepsExtension(Canvas canvas, String id) {
    if (id == 'dumbbell_overhead_triceps_extension') {
      final weightY = 62 + 39 * progress;
      _standingBody(
        canvas,
        leftElbow: Offset(153, 71 + 6 * progress),
        leftWrist: Offset(168, weightY),
        rightElbow: Offset(195, 71 + 6 * progress),
        rightWrist: Offset(180, weightY),
      );
      _dumbbell(canvas, Offset(174, weightY - 5), vertical: true);
      return;
    }
    if (id == 'skull_crushers') {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(106, 146, 160, 12),
          const Radius.circular(5),
        ),
        _fill(colors.onSurfaceVariant),
      );
      _head(canvas, const Offset(116, 128));
      _line(
        canvas,
        const Offset(139, 131),
        const Offset(238, 140),
        width: 14,
        color: colors.onSurface,
      );
      final handY = 90 + 43 * progress;
      for (final side in [-1.0, 1.0]) {
        final elbow = Offset(160, 102 + side * 8);
        final wrist = Offset(141, handY + side * 7);
        _line(
          canvas,
          Offset(150, 127 + side * 7),
          elbow,
          width: 8,
          color: colors.onSurface,
        );
        _line(canvas, elbow, wrist, width: 8, color: colors.onSurface);
        _joint(canvas, elbow);
      }
      _barbell(canvas, handY, x1: 116, x2: 165, plate: 6);
      return;
    }
    _line(
      canvas,
      const Offset(253, 37),
      const Offset(253, 193),
      width: 7,
      color: colors.onSurfaceVariant,
    );
    _head(canvas, const Offset(174, 44));
    _line(
      canvas,
      const Offset(174, 62),
      const Offset(174, 128),
      width: 14,
      color: colors.onSurface,
    );
    final handY = 96 - 46 * progress;
    for (final side in [-1.0, 1.0]) {
      final shoulder = Offset(166 + side * 7, 75);
      final elbow = Offset(151 + side * 23, 65 - 22 * progress);
      final wrist = Offset(145 + side * 25, handY);
      _line(canvas, shoulder, elbow, width: 8, color: colors.onSurface);
      _line(canvas, elbow, wrist, width: 8, color: colors.onSurface);
      _joint(canvas, elbow);
      _line(
        canvas,
        wrist,
        wrist.translate(side * 9, 0),
        width: 4,
        color: colors.onSurfaceVariant,
      );
    }
    _line(
      canvas,
      const Offset(253, 43),
      Offset(174, handY),
      width: 2,
      color: colors.primary,
    );
  }

  void _drawGobletSquat(Canvas canvas, bool weighted) {
    final dip = 33 * progress;
    final hipY = 127 + dip;
    final shoulderY = 73 + dip * .55;
    _standingBody(
      canvas,
      hipY: hipY,
      shoulderY: shoulderY,
      headY: 44 + dip * .55,
      kneeY: 164 + dip * .42,
      kneeShift: 8 * progress,
    );
    if (weighted) {
      final weight = Offset(174, shoulderY + 38);
      _dumbbell(canvas, weight, vertical: true);
      _line(
        canvas,
        Offset(166, shoulderY + 5),
        weight,
        width: 8,
        color: colors.onSurface,
      );
      _line(
        canvas,
        Offset(182, shoulderY + 5),
        weight,
        width: 8,
        color: colors.onSurface,
      );
    }
  }

  void _drawDumbbellRomanianDeadlift(Canvas canvas) {
    final hinge = progress;
    final shoulder = Offset(174 - 30 * hinge, 74 + 30 * hinge);
    final head = Offset(174 - 47 * hinge, 45 + 39 * hinge);
    const hip = Offset(174, 126);
    final dumbbellY = 118 + 48 * hinge;
    _head(canvas, head);
    _line(canvas, shoulder, hip, width: 14, color: colors.onSurface);
    final elbow = shoulder.translate(12, 27);
    for (final side in [-1.0, 1.0]) {
      final wrist = Offset(174 + side * 20, dumbbellY);
      _line(
        canvas,
        shoulder.translate(side * 6, 0),
        elbow.translate(side * 12, 0),
        width: 8,
        color: colors.onSurface,
      );
      _line(
        canvas,
        elbow.translate(side * 12, 0),
        wrist,
        width: 8,
        color: colors.onSurface,
      );
      _dumbbell(canvas, wrist);
    }
    _line(
      canvas,
      const Offset(168, 126),
      Offset(163 + 8 * hinge, 166),
      width: 11,
      color: colors.onSurface,
    );
    _line(
      canvas,
      Offset(163 + 8 * hinge, 166),
      const Offset(160, 201),
      width: 9,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(180, 126),
      Offset(185 + 8 * hinge, 166),
      width: 11,
      color: colors.onSurface,
    );
    _line(
      canvas,
      Offset(185 + 8 * hinge, 166),
      const Offset(194, 201),
      width: 9,
      color: colors.onSurface,
    );
  }

  void _drawDumbbellCalfRaise(Canvas canvas) {
    final lift = 12 * progress;
    _standingBody(canvas, ankleY: 201 - lift);
    _dumbbell(canvas, const Offset(143, 151));
    _dumbbell(canvas, const Offset(205, 151));
    _line(
      canvas,
      Offset(154, 201 - lift),
      Offset(168, 201 - lift),
      width: 6,
      color: colors.onSurface,
    );
    _line(
      canvas,
      Offset(193, 201 - lift),
      Offset(207, 201 - lift),
      width: 6,
      color: colors.onSurface,
    );
  }

  void _drawHackSquat(Canvas canvas) {
    _line(
      canvas,
      const Offset(91, 34),
      const Offset(91, 192),
      width: 8,
      color: colors.onSurfaceVariant,
    );
    _line(
      canvas,
      const Offset(91, 39),
      const Offset(229, 39),
      width: 8,
      color: colors.onSurfaceVariant,
    );
    final dip = 31 * progress;
    _head(canvas, Offset(167, 54 + dip));
    _line(
      canvas,
      Offset(167, 72 + dip),
      Offset(177, 127 + dip),
      width: 14,
      color: colors.onSurface,
    );
    _line(
      canvas,
      Offset(177, 127 + dip),
      Offset(155, 163 + dip * .5),
      width: 11,
      color: colors.onSurface,
    );
    _line(
      canvas,
      Offset(155, 163 + dip * .5),
      const Offset(148, 195),
      width: 9,
      color: colors.onSurface,
    );
    _line(
      canvas,
      Offset(177, 127 + dip),
      Offset(203, 163 + dip * .5),
      width: 11,
      color: colors.onSurface,
    );
    _line(
      canvas,
      Offset(203, 163 + dip * .5),
      const Offset(211, 195),
      width: 9,
      color: colors.onSurface,
    );
    _joint(canvas, Offset(155, 163 + dip * .5));
    _joint(canvas, Offset(203, 163 + dip * .5));
    _line(
      canvas,
      Offset(145, 75 + dip),
      Offset(192, 75 + dip),
      width: 10,
      color: colors.onSurfaceVariant,
    );
    _line(
      canvas,
      const Offset(127, 195),
      const Offset(246, 195),
      width: 9,
      color: colors.onSurfaceVariant,
    );
    _line(
      canvas,
      const Offset(123, 44),
      Offset(145, 75 + dip),
      width: 5,
      color: colors.onSurfaceVariant,
    );
    _line(
      canvas,
      const Offset(226, 44),
      Offset(192, 75 + dip),
      width: 5,
      color: colors.onSurfaceVariant,
    );
  }

  void _drawCrunch(Canvas canvas, {required bool cable}) {
    if (cable) {
      _line(
        canvas,
        const Offset(285, 32),
        const Offset(285, 192),
        width: 8,
        color: colors.onSurfaceVariant,
      );
      _line(
        canvas,
        const Offset(285, 45),
        Offset(214, 76 + 28 * progress),
        width: 2,
        color: colors.primary,
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(66, 166, 224, 13),
        const Radius.circular(5),
      ),
      _fill(colors.onSurfaceVariant),
    );
    _head(canvas, Offset(102, 143 - 19 * progress));
    final shoulder = Offset(124, 147 - 18 * progress);
    final hip = const Offset(221, 157);
    _line(canvas, shoulder, hip, width: 14, color: colors.onSurface);
    _line(
      canvas,
      hip,
      const Offset(263, 126),
      width: 10,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(263, 126),
      const Offset(283, 160),
      width: 9,
      color: colors.onSurface,
    );
    _line(
      canvas,
      hip,
      const Offset(245, 180),
      width: 10,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(245, 180),
      const Offset(286, 180),
      width: 9,
      color: colors.onSurface,
    );
    _line(
      canvas,
      shoulder.translate(0, -4),
      shoulder.translate(16, 8),
      width: 7,
      color: colors.onSurface,
    );
  }

  void _drawKneeMachine(Canvas canvas, String id) {
    final extension = id == 'leg_extension';
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(124, 114, 75, 12),
        const Radius.circular(5),
      ),
      _fill(colors.onSurfaceVariant),
    );
    _line(
      canvas,
      const Offset(154, 126),
      const Offset(154, 184),
      width: 8,
      color: colors.onSurfaceVariant,
    );
    _line(
      canvas,
      const Offset(185, 125),
      const Offset(213, 125),
      width: 7,
      color: colors.onSurfaceVariant,
    );
    _line(
      canvas,
      const Offset(213, 125),
      const Offset(213, 192),
      width: 7,
      color: colors.onSurfaceVariant,
    );
    _head(canvas, const Offset(144, 60));
    _line(
      canvas,
      const Offset(150, 78),
      const Offset(165, 116),
      width: 14,
      color: colors.onSurface,
    );
    final knee = const Offset(183, 126);
    final bend = 29 * progress;
    final ankle = extension ? Offset(246, 165 - bend) : Offset(222, 169 + bend);
    _line(
      canvas,
      const Offset(165, 116),
      knee,
      width: 11,
      color: colors.onSurface,
    );
    _line(canvas, knee, ankle, width: 10, color: colors.onSurface);
    _joint(canvas, knee);
    _line(
      canvas,
      ankle,
      ankle.translate(25, 0),
      width: 8,
      color: colors.onSurface,
    );
    final pad = extension ? ankle.translate(17, 0) : ankle.translate(4, 0);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: pad, width: 12, height: 26),
        const Radius.circular(5),
      ),
      _fill(colors.primary),
    );
  }

  void _drawMachineCalfRaise(Canvas canvas) {
    _line(
      canvas,
      const Offset(121, 104),
      const Offset(229, 104),
      width: 9,
      color: colors.onSurfaceVariant,
    );
    _line(
      canvas,
      const Offset(139, 105),
      const Offset(139, 193),
      width: 8,
      color: colors.onSurfaceVariant,
    );
    _line(
      canvas,
      const Offset(211, 105),
      const Offset(211, 193),
      width: 8,
      color: colors.onSurfaceVariant,
    );
    final lift = 13 * progress;
    _head(canvas, Offset(174, 45 - lift));
    _line(
      canvas,
      Offset(174, 63 - lift),
      Offset(174, 119 - lift),
      width: 14,
      color: colors.onSurface,
    );
    _line(
      canvas,
      Offset(165, 119 - lift),
      const Offset(161, 169),
      width: 11,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(161, 169),
      Offset(158, 194 - lift),
      width: 9,
      color: colors.onSurface,
    );
    _line(
      canvas,
      Offset(183, 119 - lift),
      const Offset(188, 169),
      width: 11,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(188, 169),
      Offset(192, 194 - lift),
      width: 9,
      color: colors.onSurface,
    );
    _line(
      canvas,
      Offset(145, 103 - lift),
      Offset(203, 103 - lift),
      width: 12,
      color: colors.onSurfaceVariant,
    );
    _line(
      canvas,
      Offset(146, 194 - lift),
      Offset(205, 194 - lift),
      width: 8,
      color: colors.onSurfaceVariant,
    );
  }

  void _drawPushUp(Canvas canvas) {
    final down = 17 * progress;
    _head(canvas, Offset(88, 116 + down));
    _line(
      canvas,
      Offset(107, 120 + down),
      const Offset(226, 146),
      width: 14,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(224, 146),
      const Offset(277, 170),
      width: 10,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(277, 170),
      const Offset(312, 190),
      width: 8,
      color: colors.onSurface,
    );
    for (final handX in [139.0, 165.0]) {
      final elbow = Offset(handX + 9, 147 + down);
      _line(
        canvas,
        Offset(127, 125 + down),
        elbow,
        width: 8,
        color: colors.onSurface,
      );
      _line(
        canvas,
        elbow,
        Offset(handX, 192),
        width: 8,
        color: colors.onSurface,
      );
      _joint(canvas, elbow);
    }
    _line(
      canvas,
      const Offset(110, 192),
      const Offset(179, 192),
      width: 7,
      color: colors.primary,
    );
  }

  void _drawPlank(Canvas canvas) {
    _head(canvas, const Offset(97, 122));
    _line(
      canvas,
      const Offset(114, 126),
      const Offset(227, 126),
      width: 14,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(130, 132),
      const Offset(112, 170),
      width: 9,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(112, 170),
      const Offset(108, 194),
      width: 8,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(228, 126),
      const Offset(281, 151),
      width: 10,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(281, 151),
      const Offset(313, 151),
      width: 8,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(121, 127),
      const Offset(127, 167),
      width: 8,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(127, 167),
      const Offset(104, 193),
      width: 8,
      color: colors.onSurface,
    );
    _joint(canvas, const Offset(127, 167));
    canvas.drawCircle(
      const Offset(187, 126),
      8,
      _fill(colors.primary.withOpacity(.45 + .5 * progress)),
    );
  }

  void _drawPushupVariation(Canvas canvas, String id) {
    final pike = id == 'pike_push_up';
    final down = 19 * progress;
    final head = pike ? Offset(178, 80 + down) : Offset(102, 118 + down);
    _head(canvas, head);
    if (pike) {
      _line(
        canvas,
        Offset(177, 98 + down),
        const Offset(196, 145),
        width: 14,
        color: colors.onSurface,
      );
      _line(
        canvas,
        const Offset(196, 145),
        const Offset(252, 183),
        width: 10,
        color: colors.onSurface,
      );
      _line(
        canvas,
        const Offset(252, 183),
        const Offset(294, 195),
        width: 8,
        color: colors.onSurface,
      );
      for (final handX in [143.0, 223.0]) {
        _line(
          canvas,
          Offset(173, 108 + down),
          Offset(handX, 171 + down),
          width: 8,
          color: colors.onSurface,
        );
        _line(
          canvas,
          Offset(handX, 171 + down),
          Offset(handX - 2, 194),
          width: 8,
          color: colors.onSurface,
        );
      }
    } else {
      _line(
        canvas,
        Offset(119, 122 + down),
        const Offset(235, 153),
        width: 14,
        color: colors.onSurface,
      );
      _line(
        canvas,
        const Offset(235, 153),
        const Offset(285, 181),
        width: 10,
        color: colors.onSurface,
      );
      _line(
        canvas,
        const Offset(285, 181),
        const Offset(311, 191),
        width: 8,
        color: colors.onSurface,
      );
      for (final handX in [151.0, 164.0]) {
        final elbow = Offset(handX + 8, 151 + down);
        _line(
          canvas,
          Offset(133, 129 + down),
          elbow,
          width: 8,
          color: colors.onSurface,
        );
        _line(
          canvas,
          elbow,
          Offset(handX, 192),
          width: 8,
          color: colors.onSurface,
        );
        _joint(canvas, elbow);
      }
    }
  }

  void _drawReverseLunge(Canvas canvas) {
    final bend = 26 * progress;
    _head(canvas, const Offset(171, 43));
    _line(
      canvas,
      const Offset(171, 61),
      Offset(171, 119 + bend),
      width: 14,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(161, 70),
      const Offset(139, 111),
      width: 8,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(139, 111),
      const Offset(151, 130),
      width: 8,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(181, 70),
      const Offset(203, 111),
      width: 8,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(203, 111),
      const Offset(191, 130),
      width: 8,
      color: colors.onSurface,
    );
    final frontKnee = Offset(162, 162 + bend * .45);
    final backKnee = Offset(216, 164 + bend * .4);
    _line(
      canvas,
      Offset(167, 119 + bend),
      frontKnee,
      width: 11,
      color: colors.onSurface,
    );
    _line(
      canvas,
      frontKnee,
      const Offset(157, 198),
      width: 9,
      color: colors.onSurface,
    );
    _line(
      canvas,
      Offset(176, 119 + bend),
      backKnee,
      width: 11,
      color: colors.onSurface,
    );
    _line(
      canvas,
      backKnee,
      const Offset(245, 191),
      width: 9,
      color: colors.onSurface,
    );
    _joint(canvas, frontKnee);
    _joint(canvas, backKnee);
  }

  void _drawGluteBridge(Canvas canvas) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(70, 168, 220, 12),
        const Radius.circular(5),
      ),
      _fill(colors.onSurfaceVariant),
    );
    final raise = 28 * progress;
    _head(canvas, const Offset(93, 150));
    _line(
      canvas,
      const Offset(110, 150),
      Offset(187, 144 - raise),
      width: 14,
      color: colors.onSurface,
    );
    _line(
      canvas,
      Offset(187, 144 - raise),
      const Offset(231, 167),
      width: 11,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(231, 167),
      const Offset(258, 194),
      width: 9,
      color: colors.onSurface,
    );
    _line(
      canvas,
      Offset(181, 145 - raise),
      const Offset(210, 178),
      width: 11,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(210, 178),
      const Offset(256, 194),
      width: 9,
      color: colors.onSurface,
    );
    _joint(canvas, Offset(187, 144 - raise));
  }

  void _drawSuperman(Canvas canvas) {
    final lift = 18 * progress;
    _head(canvas, Offset(105, 154 - lift));
    _line(
      canvas,
      Offset(122, 155 - lift),
      Offset(235, 157 - lift),
      width: 14,
      color: colors.onSurface,
    );
    _line(
      canvas,
      Offset(137, 153 - lift),
      Offset(112, 120 - lift),
      width: 8,
      color: colors.onSurface,
    );
    _line(
      canvas,
      Offset(112, 120 - lift),
      Offset(92, 111 - lift),
      width: 8,
      color: colors.onSurface,
    );
    _line(
      canvas,
      Offset(150, 155 - lift),
      Offset(133, 120 - lift),
      width: 8,
      color: colors.onSurface,
    );
    _line(
      canvas,
      Offset(133, 120 - lift),
      Offset(119, 111 - lift),
      width: 8,
      color: colors.onSurface,
    );
    _line(
      canvas,
      Offset(230, 157 - lift),
      Offset(278, 129 - lift),
      width: 10,
      color: colors.onSurface,
    );
    _line(
      canvas,
      Offset(278, 129 - lift),
      Offset(315, 120 - lift),
      width: 8,
      color: colors.onSurface,
    );
    _line(
      canvas,
      Offset(230, 157 - lift),
      Offset(278, 168 - lift),
      width: 10,
      color: colors.onSurface,
    );
    _line(
      canvas,
      Offset(278, 168 - lift),
      Offset(316, 173 - lift),
      width: 8,
      color: colors.onSurface,
    );
  }

  void _drawMountainClimbers(Canvas canvas) {
    final kneeX = 174 + 43 * math.sin(progress * math.pi * 2);
    _head(canvas, const Offset(91, 105));
    _line(
      canvas,
      const Offset(110, 110),
      const Offset(220, 138),
      width: 14,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(127, 115),
      const Offset(111, 161),
      width: 8,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(111, 161),
      const Offset(99, 193),
      width: 8,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(137, 118),
      const Offset(129, 162),
      width: 8,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(129, 162),
      const Offset(99, 193),
      width: 8,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(218, 138),
      Offset(kneeX, 147),
      width: 10,
      color: colors.onSurface,
    );
    _line(
      canvas,
      Offset(kneeX, 147),
      Offset(kneeX - 16, 173),
      width: 9,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(218, 138),
      const Offset(280, 168),
      width: 10,
      color: colors.onSurface,
    );
    _line(
      canvas,
      const Offset(280, 168),
      const Offset(316, 190),
      width: 9,
      color: colors.onSurface,
    );
    _joint(canvas, Offset(kneeX, 147));
  }

  void _standingLegs(Canvas canvas, double hipX, double hipY) {
    _line(
      canvas,
      Offset(hipX - 5, hipY),
      Offset(hipX - 15, hipY + 42),
      width: 10,
      color: colors.onSurface,
    );
    _line(
      canvas,
      Offset(hipX - 15, hipY + 42),
      Offset(hipX - 16, 197),
      width: 9,
      color: colors.onSurface,
    );
    _line(
      canvas,
      Offset(hipX + 5, hipY),
      Offset(hipX + 15, hipY + 42),
      width: 10,
      color: colors.onSurface,
    );
    _line(
      canvas,
      Offset(hipX + 15, hipY + 42),
      Offset(hipX + 16, 197),
      width: 9,
      color: colors.onSurface,
    );
  }

  @override
  bool shouldRepaint(covariant _ExercisePainter oldDelegate) =>
      oldDelegate.exerciseId != exerciseId ||
      oldDelegate.progress != progress ||
      oldDelegate.colors != colors;
}
