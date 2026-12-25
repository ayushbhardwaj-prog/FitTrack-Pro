import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/fitness_goals.dart';
import '../models/workout_activity_summary.dart';
import '../models/workout_session.dart';
import '../providers/fitness_goals_provider.dart';
import '../providers/workout_provider.dart';

enum _HistoryPeriod { day, week, month }

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  _HistoryPeriod _period = _HistoryPeriod.day;
  DateTime _selectedDate = DateTime.now();

  DateTime get _periodStart => switch (_period) {
    _HistoryPeriod.day => WorkoutActivitySummary.localDay(_selectedDate),
    _HistoryPeriod.week => WorkoutActivitySummary.startOfWeek(_selectedDate),
    _HistoryPeriod.month => DateTime(_selectedDate.year, _selectedDate.month),
  };

  DateTime get _periodEndExclusive => switch (_period) {
    _HistoryPeriod.day => _periodStart.add(const Duration(days: 1)),
    _HistoryPeriod.week => _periodStart.add(const Duration(days: 7)),
    _HistoryPeriod.month => DateTime(_selectedDate.year, _selectedDate.month + 1),
  };

  String _dateLabel(DateTime date) => '${date.day}/${date.month}/${date.year}';

  List<WorkoutSession> _sessionsInRange(Iterable<WorkoutSession> source) => source
      .where((session) => WorkoutActivitySummary.isInRange(session.date, _periodStart, _periodEndExclusive))
      .toList()
    ..sort((first, second) => second.startTime.compareTo(first.startTime));

  List<WorkoutSession> _sessionsForDay(Iterable<WorkoutSession> source, DateTime day) => source
      .where((session) => WorkoutActivitySummary.isSameLocalDay(session.date, day))
      .toList()
    ..sort((first, second) => second.startTime.compareTo(first.startTime));

  void _movePeriod(int direction) {
    setState(() {
      _selectedDate = switch (_period) {
        _HistoryPeriod.day => _selectedDate.add(Duration(days: direction)),
        _HistoryPeriod.week => _selectedDate.add(Duration(days: direction * 7)),
        _HistoryPeriod.month => DateTime(_selectedDate.year, _selectedDate.month + direction, _selectedDate.day.clamp(1, DateTime(_selectedDate.year, _selectedDate.month + direction + 1, 0).day).toInt()),
      };
    });
  }

  Future<void> _pickDate() async {
    final today = DateTime.now();
    final initialDate = _selectedDate.isAfter(today) ? today : _selectedDate;
    final chosen = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (chosen != null) setState(() => _selectedDate = chosen);
  }

  String get _periodLabel => switch (_period) {
    _HistoryPeriod.day => _dateLabel(_selectedDate),
    _HistoryPeriod.week => '${_dateLabel(_periodStart)} – ${_dateLabel(_periodEndExclusive.subtract(const Duration(days: 1)))}',
    _HistoryPeriod.month => '${_monthName(_selectedDate.month)} ${_selectedDate.year}',
  };

  String _monthName(int month) => const [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ][month - 1];

  Future<void> _confirmClearHistory() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete History'),
        content: const Text('Are you sure you want to delete all workout history?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed == true && mounted) await context.read<WorkoutProvider>().clearHistory();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WorkoutProvider>();
    final goals = context.watch<FitnessGoalsProvider>().goals;
    final periodSessions = _sessionsInRange(provider.workoutHistory);
    final summary = WorkoutActivitySummary(periodSessions);
    final daySessions = _sessionsForDay(provider.workoutHistory, _selectedDate);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout History'),
        actions: [
          IconButton(tooltip: 'Delete all history', icon: const Icon(Icons.delete_forever_outlined), onPressed: provider.workoutHistory.isEmpty ? null : _confirmClearHistory),
        ],
      ),
      body: Column(children: [
        if (provider.cloudSyncing || provider.cloudError != null)
          MaterialBanner(
            content: Text(provider.cloudSyncing ? 'Syncing workout history…' : 'Cloud sync: ${provider.cloudError}'),
            actions: [
              if (!provider.cloudSyncing)
                TextButton(onPressed: provider.isLoggedIn ? () => context.read<WorkoutProvider>().syncCloudHistory() : null, child: const Text('RETRY')),
              if (provider.cloudSyncing) const SizedBox.shrink(),
            ],
          ),
        if (!provider.isInitializing)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: SegmentedButton<_HistoryPeriod>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: _HistoryPeriod.day, label: Text('Day'), icon: Icon(Icons.today_outlined)),
                ButtonSegment(value: _HistoryPeriod.week, label: Text('Week'), icon: Icon(Icons.view_week_outlined)),
                ButtonSegment(value: _HistoryPeriod.month, label: Text('Month'), icon: Icon(Icons.calendar_month_outlined)),
              ],
              selected: {_period},
              onSelectionChanged: (value) => setState(() => _period = value.first),
            ),
          ),
        Expanded(
          child: provider.isInitializing
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
                  children: [
                    _periodNavigator(context),
                    const SizedBox(height: 12),
                    if (_period == _HistoryPeriod.day)
                      _dayView(context, daySessions, provider)
                    else if (_period == _HistoryPeriod.week)
                      _weekView(context, periodSessions, summary, goals)
                    else
                      _monthView(context, provider.workoutHistory, periodSessions, summary, goals),
                    if (provider.cloudSyncing)
                      Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: Text('Workout records remain available while sync is in progress.', style: TextStyle(color: colors.onSurfaceVariant)),
                      ),
                  ],
                ),
        ),
      ]),
    );
  }

  Widget _periodNavigator(BuildContext context) => Row(children: [
    IconButton(tooltip: 'Previous ${_period.name}', onPressed: () => _movePeriod(-1), icon: const Icon(Icons.chevron_left_rounded)),
    Expanded(
      child: TextButton.icon(
        onPressed: _pickDate,
        icon: const Icon(Icons.calendar_today_outlined, size: 18),
        label: Text(_periodLabel, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
      ),
    ),
    IconButton(tooltip: 'Next ${_period.name}', onPressed: () => _movePeriod(1), icon: const Icon(Icons.chevron_right_rounded)),
  ]);

  Widget _dayView(BuildContext context, List<WorkoutSession> sessions, WorkoutProvider provider) {
    if (sessions.isEmpty) {
      return _emptyPeriod(context, 'No workouts recorded on this day.', 'Choose another date or complete a workout to see it here.');
    }
    final summary = WorkoutActivitySummary(sessions);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _summaryStrip(context, [
        _StatValue('Workouts', '${summary.totalWorkouts}'),
        _StatValue('Calories', '${summary.totalCalories} kcal'),
        _StatValue('Active time', _durationLabel(summary)),
        _StatValue('Sets', '${summary.totalSets}'),
        _StatValue('Total volume', '${summary.totalVolume.toStringAsFixed(0)} kg'),
      ]),
      const SizedBox(height: 10),
      for (final session in sessions) _sessionCard(context, session, provider),
    ]);
  }

  Widget _weekView(BuildContext context, List<WorkoutSession> sessions, WorkoutActivitySummary summary, FitnessGoals goals) {
    final days = List.generate(7, (index) => _periodStart.add(Duration(days: index)));
    final targetProgress = (summary.completedWorkoutDays / goals.weeklyWorkoutDays).clamp(0.0, 1.0).toDouble();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _summaryStrip(context, [
        _StatValue('Total workouts', '${summary.totalWorkouts}'),
        _StatValue('Calories', '${summary.totalCalories} kcal'),
        _StatValue('Workout time', _durationLabel(summary)),
        _StatValue('Total sets', '${summary.totalSets}'),
        _StatValue('Average duration', summary.workoutsWithDuration == 0 ? '—' : '${summary.averageDurationMinutes} min'),
        _StatValue('Active days', '${summary.activeDays}'),
      ]),
      const SizedBox(height: 12),
      _card(context, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Weekly activity', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 5),
        Text('Completed sessions are shown in blue; sessions ended early are shown in amber.', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        const SizedBox(height: 12),
        _WeeklyActivityChart(days: days, sessions: sessions),
      ])),
      const SizedBox(height: 12),
      _card(context, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Weekly frequency goal', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text('${summary.completedWorkoutDays} completed workout days of ${goals.weeklyWorkoutDays} target days', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 9),
        LinearProgressIndicator(value: targetProgress, minHeight: 8, borderRadius: BorderRadius.circular(9)),
        const SizedBox(height: 6),
        Text('Only days with a completed workout count toward this frequency goal. Partial sessions still appear in the activity totals.', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ])),
      const SizedBox(height: 14),
      Text('Workouts this week', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 6),
      if (sessions.isEmpty)
        _emptyPeriod(context, 'No workouts this week.', 'Your next saved workout will appear in this weekly view.')
      else
        for (final session in sessions) _sessionCard(context, session, context.read<WorkoutProvider>()),
    ]);
  }

  Widget _monthView(BuildContext context, List<WorkoutSession> allSessions, List<WorkoutSession> sessions, WorkoutActivitySummary summary, FitnessGoals goals) {
    final completedDaysTarget = math.max(1, (DateTime(_selectedDate.year, _selectedDate.month + 1, 0).day * goals.weeklyWorkoutDays / 7).round());
    final consistency = (summary.completedWorkoutDays / completedDaysTarget).clamp(0.0, 1.0).toDouble();
    final selectedSessions = _sessionsForDay(allSessions, _selectedDate);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _card(context, child: _MonthlyCalendar(
        month: DateTime(_selectedDate.year, _selectedDate.month),
        selectedDate: _selectedDate,
        sessions: sessions,
        onDateSelected: (date) => setState(() => _selectedDate = date),
        daySessions: (date) => _sessionsForDay(allSessions, date),
      )),
      const SizedBox(height: 12),
      _summaryStrip(context, [
        _StatValue('Total workouts', '${summary.totalWorkouts}'),
        _StatValue('Calories', '${summary.totalCalories} kcal'),
        _StatValue('Active time', _durationLabel(summary)),
        _StatValue('Total sets', '${summary.totalSets}'),
        _StatValue('Active days', '${summary.activeDays}'),
      ]),
      const SizedBox(height: 12),
      _card(context, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Monthly workout consistency', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text('${summary.completedWorkoutDays} completed days · estimated monthly frequency target $completedDaysTarget', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 9),
        LinearProgressIndicator(value: consistency, minHeight: 8, borderRadius: BorderRadius.circular(9)),
        const SizedBox(height: 6),
        Text('Compared with your weekly frequency goal, scaled to this month. Rest days are not individually treated as missed workouts.', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ])),
      const SizedBox(height: 14),
      Text('Workouts on ${_dateLabel(_selectedDate)}', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 6),
      if (selectedSessions.isEmpty)
        _emptyPeriod(context, 'No workouts on this date.', 'Select a marked day to review its workouts.')
      else
        for (final session in selectedSessions) _sessionCard(context, session, context.read<WorkoutProvider>()),
    ]);
  }

  Widget _sessionCard(BuildContext context, WorkoutSession session, WorkoutProvider provider) {
    final colors = Theme.of(context).colorScheme;
    final sessionIndex = provider.history.indexWhere((item) => identical(item, session));
    final stableKey = session.cloudId?.toString() ?? '${session.startTime.toIso8601String()}_${session.day}';
    return Dismissible(
      key: ValueKey(stableKey),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(color: colors.error, borderRadius: BorderRadius.circular(16)),
        child: Icon(Icons.delete_outline, color: colors.onError),
      ),
      confirmDismiss: (_) async => showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Delete Workout'),
          content: const Text('Delete this workout from your history?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
          ],
        ),
      ),
      onDismissed: (_) async {
        if (sessionIndex >= 0) await provider.deleteWorkout(sessionIndex);
        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Workout deleted')));
      },
      child: _card(context, padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CircleAvatar(backgroundColor: colors.primaryContainer, child: Icon(Icons.fitness_center_rounded, color: colors.primary)),
          const SizedBox(width: 11),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(session.day, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 3),
            Text('${_dateLabel(session.date.toLocal())} · ${session.startTime.toLocal().hour.toString().padLeft(2, '0')}:${session.startTime.toLocal().minute.toString().padLeft(2, '0')}', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
          ])),
          _statusChip(context, session),
        ]),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          _detailPill(context, Icons.sports_gymnastics, '${session.completedExercises}/${session.expectedExerciseCount} exercises'),
          _detailPill(context, Icons.layers_outlined, '${session.totalSets} sets'),
          _detailPill(context, Icons.local_fire_department_outlined, '${session.caloriesBurned} kcal'),
          _detailPill(context, Icons.timer_outlined, session.endTime == null ? 'Duration —' : '${_duration(math.max(0, session.endTime!.difference(session.startTime).inSeconds).toInt())} active'),
          _detailPill(context, Icons.bar_chart_rounded, '${session.totalVolume.toStringAsFixed(0)} kg volume'),
        ]),
        if (session.exercises.isNotEmpty) ...[
          const Divider(height: 22),
          for (final exercise in session.exercises)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(children: [
                Expanded(child: Text(exercise.name, style: Theme.of(context).textTheme.bodyMedium)),
                Text('${exercise.totalSets} ${exercise.totalSets == 1 ? 'set' : 'sets'}', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
              ]),
            ),
        ],
      ])),
    );
  }

  Widget _statusChip(BuildContext context, WorkoutSession session) {
    final completed = WorkoutActivitySummary.isFullyCompleted(session);
    final color = completed ? const Color(0xFF16834F) : const Color(0xFFD97706);
    final label = completed ? 'Completed' : (session.endedEarly ? 'Ended early' : 'Incomplete');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color, fontWeight: FontWeight.w800)),
    );
  }

  Widget _detailPill(BuildContext context, IconData icon, String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
    decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: .5), borderRadius: BorderRadius.circular(11)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 15, color: Theme.of(context).colorScheme.primary),
      const SizedBox(width: 5),
      Text(label, style: Theme.of(context).textTheme.labelSmall),
    ]),
  );

  Widget _summaryStrip(BuildContext context, List<_StatValue> stats) => Wrap(
    spacing: 9,
    runSpacing: 9,
    children: [
      for (final stat in stats)
        SizedBox(
          width: 150,
          child: _card(context, padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(stat.label, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
            const SizedBox(height: 4),
            Text(stat.value, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
          ])),
        ),
    ],
  );

  Widget _card(BuildContext context, {required Widget child, EdgeInsetsGeometry padding = const EdgeInsets.all(16)}) => Card(
    child: Padding(padding: padding, child: child),
  );

  Widget _emptyPeriod(BuildContext context, String title, String detail) => _card(
    context,
    child: Column(children: [
      Icon(Icons.event_note_outlined, size: 35, color: Theme.of(context).colorScheme.primary),
      const SizedBox(height: 8),
      Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700), textAlign: TextAlign.center),
      const SizedBox(height: 4),
      Text(detail, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant), textAlign: TextAlign.center),
    ]),
  );

  String _duration(int seconds) {
    if (seconds <= 0) return '0 min';
    final minutes = seconds ~/ 60;
    final hours = minutes ~/ 60;
    final remainder = minutes % 60;
    if (hours == 0) return '$minutes min';
    return '${hours}h ${remainder}m';
  }

  String _durationLabel(WorkoutActivitySummary summary) =>
      summary.workoutsWithDuration == 0 ? '—' : _duration(summary.totalDurationSeconds);
}

class _StatValue {
  const _StatValue(this.label, this.value);
  final String label;
  final String value;
}

class _WeeklyActivityChart extends StatelessWidget {
  const _WeeklyActivityChart({required this.days, required this.sessions});

  final List<DateTime> days;
  final List<WorkoutSession> sessions;

  @override
  Widget build(BuildContext context) {
    final completedMinutes = <int>[];
    final partialMinutes = <int>[];
    final completedCounts = <int>[];
    final partialCounts = <int>[];
    final workoutCounts = <int>[];
    for (final day in days) {
      final matching = sessions.where((session) => WorkoutActivitySummary.isSameLocalDay(session.date, day));
      var completed = 0;
      var partial = 0;
      var completedCount = 0;
      var partialCount = 0;
      var count = 0;
      for (final session in matching) {
        count++;
        final minutes = session.endTime == null ? 0 : math.max(0, session.durationMinutes).toInt();
        if (WorkoutActivitySummary.isFullyCompleted(session)) {
          completed += minutes;
          completedCount++;
        } else {
          partial += minutes;
          partialCount++;
        }
      }
      completedMinutes.add(completed);
      partialMinutes.add(partial);
      completedCounts.add(completedCount);
      partialCounts.add(partialCount);
      workoutCounts.add(count);
    }
    final maxMinutes = [...completedMinutes, ...partialMinutes].fold<int>(1, (max, value) => math.max(max, value).toInt());
    final colors = Theme.of(context).colorScheme;
    return Column(children: [
      SizedBox(
        height: 145,
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          for (var index = 0; index < days.length; index++)
            Expanded(child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                SizedBox(height: 18, child: Text(workoutCounts[index] == 0 ? '' : '${workoutCounts[index]}', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant))),
                _bar(context, completedMinutes[index], partialMinutes[index], completedCounts[index], partialCounts[index], workoutCounts[index], maxMinutes),
                const SizedBox(height: 6),
                Text(['M', 'T', 'W', 'T', 'F', 'S', 'S'][index], style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: WorkoutActivitySummary.isSameLocalDay(days[index], DateTime.now()) ? FontWeight.w800 : FontWeight.normal)),
              ]),
            )),
        ]),
      ),
      const SizedBox(height: 8),
      Text('Bar height reflects active minutes. Count above each bar is the number of sessions.', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
    ]);
  }

  Widget _bar(BuildContext context, int completed, int partial, int completedCount, int partialCount, int count, int maxMinutes) {
    final colors = Theme.of(context).colorScheme;
    final total = completed + partial;
    final height = count == 0 ? 2.0 : total == 0 ? 5.0 : math.max(5, 105 * total / maxMinutes).toDouble();
    final statusTotal = completedCount + partialCount;
    final partialHeight = total == 0
        ? (statusTotal == 0 ? 0.0 : height * partialCount / statusTotal)
        : height * partial / total;
    final completedHeight = total == 0
        ? (statusTotal == 0 ? 0.0 : height * completedCount / statusTotal)
        : height * completed / total;
    return SizedBox(
      height: 105,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
                if (partialHeight > 0) Container(width: 22, height: partialHeight, decoration: const BoxDecoration(color: Color(0xFFF59E0B), borderRadius: BorderRadius.vertical(top: Radius.circular(7)))),
                if (completedHeight > 0) Container(width: 22, height: completedHeight, decoration: BoxDecoration(color: colors.primary, borderRadius: BorderRadius.vertical(bottom: Radius.circular(partialHeight > 0 ? 1 : 7)))),
                if (count == 0) Container(width: 22, height: 2, decoration: BoxDecoration(color: colors.outlineVariant, borderRadius: BorderRadius.circular(8))),
              ]),
      ),
    );
  }
}

class _MonthlyCalendar extends StatelessWidget {
  const _MonthlyCalendar({
    required this.month,
    required this.selectedDate,
    required this.sessions,
    required this.onDateSelected,
    required this.daySessions,
  });

  final DateTime month;
  final DateTime selectedDate;
  final List<WorkoutSession> sessions;
  final ValueChanged<DateTime> onDateSelected;
  final List<WorkoutSession> Function(DateTime) daySessions;

  @override
  Widget build(BuildContext context) {
    final first = DateTime(month.year, month.month);
    final dayCount = DateTime(month.year, month.month + 1, 0).day;
    final offset = first.weekday - DateTime.monday;
    final colors = Theme.of(context).colorScheme;
    final anyEntries = sessions.isNotEmpty;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Icon(Icons.calendar_month_outlined, color: colors.primary),
        const SizedBox(width: 9),
        Expanded(child: Text('${_monthName(month.month)} ${month.year}', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800))),
        if (!anyEntries) Icon(Icons.event_busy_outlined, color: colors.onSurfaceVariant, size: 20),
      ]),
      const SizedBox(height: 13),
       Row(children: [  Icon(Icons.calendar_month_outlined, color: colors.primary), const SizedBox(width: 9),
        for (final day in ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
          Expanded(child: Center(child: Text(day, style: TextStyle(fontWeight: FontWeight.w700)))),
      ]),
      const SizedBox(height: 6),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: offset + dayCount,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, mainAxisSpacing: 4, crossAxisSpacing: 4),
        itemBuilder: (context, index) {
          if (index < offset) return const SizedBox.shrink();
          final dayNumber = index - offset + 1;
          final date = DateTime(month.year, month.month, dayNumber);
          final workouts = daySessions(date);
          final completed = workouts.any(WorkoutActivitySummary.isFullyCompleted);
          final partial = workouts.any((session) => !WorkoutActivitySummary.isFullyCompleted(session));
          final selected = WorkoutActivitySummary.isSameLocalDay(date, selectedDate);
          final today = WorkoutActivitySummary.isSameLocalDay(date, DateTime.now());
          final fg = selected ? colors.onPrimary : colors.onSurface;
          return Tooltip(
            message: workouts.isEmpty ? '${_dateLabel(date)}: no workout' : '${_dateLabel(date)}: ${workouts.length} ${workouts.length == 1 ? 'workout' : 'workouts'}',
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => onDateSelected(date),
              child: Container(
                decoration: BoxDecoration(
                  color: selected ? colors.primary : null,
                  borderRadius: BorderRadius.circular(12),
                  border: today && !selected ? Border.all(color: colors.primary, width: 1.3) : null,
                ),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text('$dayNumber', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: fg, fontWeight: selected || today ? FontWeight.w800 : FontWeight.normal)),
                  const SizedBox(height: 2),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    if (completed) _calendarDot(selected ? colors.onPrimary : const Color(0xFF16834F)),
                    if (partial) _calendarDot(selected ? colors.onPrimary.withValues(alpha: .68) : const Color(0xFFD97706)),
                    if (workouts.length > 1) ...[
                      const SizedBox(width: 2),
                      Text('${workouts.length}', style: TextStyle(fontSize: 8, color: fg, fontWeight: FontWeight.w700)),
                    ],
                  ]),
                ]),
              ),
            ),
          );
        },
      ),
      if (!anyEntries) ...[
        const SizedBox(height: 9),
        Text('No workout activity this month yet.', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
      ],
      const SizedBox(height: 10),
      Wrap(spacing: 14, runSpacing: 6, children: [
        _legend(context, const Color(0xFF16834F), 'Completed'),
        _legend(context, const Color(0xFFD97706), 'Ended early / incomplete'),
      ]),
    ]);
  }

  String _monthName(int month) => const [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ][month - 1];

  String _dateLabel(DateTime date) => '${date.day}/${date.month}/${date.year}';

  Widget _calendarDot(Color color) => Container(width: 5, height: 5, margin: const EdgeInsets.symmetric(horizontal: 1), decoration: BoxDecoration(color: color, shape: BoxShape.circle));

  Widget _legend(BuildContext context, Color color, String label) => Row(mainAxisSize: MainAxisSize.min, children: [
    _calendarDot(color),
    const SizedBox(width: 5),
    Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
  ]);
}
