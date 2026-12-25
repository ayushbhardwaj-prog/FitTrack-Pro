import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/body_metrics_entry.dart';
import '../services/body_metrics_storage.dart';

enum _Units { metric, imperial }

class BMIScreen extends StatefulWidget {
  const BMIScreen({super.key});

  @override
  State<BMIScreen> createState() => _BMIScreenState();
}

class _BMIScreenState extends State<BMIScreen> {
  final _heightController = TextEditingController();
  final _heightInchesController = TextEditingController();
  final _weightController = TextEditingController();
  final _storage = BodyMetricsStorage();
  List<BodyMetricsEntry> _entries = [];
  _Units _units = _Units.metric;
  int? _age;
  double? _bmi;
  String? _inputError;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final entries = await _storage.loadEntries();
    final height = double.tryParse(prefs.getString('height') ?? '');
    final weight = double.tryParse(prefs.getString('weight') ?? '');
    final age = int.tryParse(prefs.getString('age') ?? '');
    if (!mounted) return;
    setState(() {
      _entries = entries;
      _age = age;
      if (height != null && height > 0) _heightController.text = height.toString();
      if (weight != null && weight > 0) _weightController.text = weight.toString();
      _loading = false;
    });
    if (_heightController.text.isNotEmpty && _weightController.text.isNotEmpty) {
      _calculate(notify: true);
    }
  }

  double? get _heightCm {
    final first = double.tryParse(_heightController.text.trim());
    if (first == null || !first.isFinite) return null;
    if (_units == _Units.metric) return first;
    final inches = double.tryParse(_heightInchesController.text.trim()) ?? 0;
    if (inches < 0 || inches >= 12) return null;
    return (first * 12 + inches) * 2.54;
  }

  double? get _weightKg {
    final value = double.tryParse(_weightController.text.trim());
    if (value == null || !value.isFinite) return null;
    return _units == _Units.metric ? value : value / 2.2046226218;
  }

  void _calculate({bool notify = true}) {
    final height = _heightCm;
    final weight = _weightKg;
    String? error;
    double? value;
    if (height == null || weight == null || height < 50 || height > 280 || weight < 10 || weight > 500) {
      error = _units == _Units.metric
          ? 'Enter a height from 50–280 cm and a weight from 10–500 kg.'
          : 'Enter a valid height and a weight from 22–1,102 lb.';
    } else {
      value = weight / math.pow(height / 100, 2);
      if (!value.isFinite || value < 5 || value > 100) {
        value = null;
        error = 'These values do not produce a usable BMI result.';
      }
    }
    if (notify && mounted) {
      setState(() {
        _bmi = value;
        _inputError = error;
      });
    } else {
      _bmi = value;
      _inputError = error;
    }
  }

  String? get _bmiCategory {
    final value = _bmi;
    if (value == null || (_age != null && _age! < 18)) return null;
    if (value < 18.5) return 'Underweight';
    if (value < 25) return 'Normal weight';
    if (value < 30) return 'Overweight';
    return 'Obesity range';
  }

  Color _categoryColor(BuildContext context, String? category) {
    final colors = Theme.of(context).colorScheme;
    return switch (category) {
      'Underweight' => const Color(0xFF3B82F6),
      'Normal weight' => const Color(0xFF16A36A),
      'Overweight' => const Color(0xFFF59E0B),
      'Obesity range' => const Color(0xFFEF4444),
      _ => colors.primary,
    };
  }

  Future<void> _changeUnits(_Units next) async {
    if (next == _units) return;
    final oldHeight = _heightCm;
    final oldWeight = _weightKg;
    setState(() {
      _units = next;
      if (oldHeight != null) {
        if (next == _Units.imperial) {
          final totalInches = oldHeight / 2.54;
          final feet = (totalInches / 12).floor();
          _heightController.text = '$feet';
          _heightInchesController.text = (totalInches - feet * 12).toStringAsFixed(1);
        } else {
          _heightController.text = oldHeight.toStringAsFixed(1);
          _heightInchesController.clear();
        }
      }
      if (oldWeight != null) {
        _weightController.text = next == _Units.imperial
            ? (oldWeight * 2.2046226218).toStringAsFixed(1)
            : oldWeight.toStringAsFixed(1);
      }
    });
    _calculate();
  }

  Future<void> _openEditor({
    BodyMetricsEntry? initial,
    required bool includeWeight,
    required bool includeMeasurements,
  }) async {
    final edited = await showDialog<BodyMetricsEntry>(
      context: context,
      builder: (context) => _EntryEditor(
        initial: initial,
        units: _units,
        includeWeight: includeWeight,
        includeMeasurements: includeMeasurements,
      ),
    );
    if (edited == null || !mounted) return;
    setState(() {
      final index = _entries.indexWhere((entry) => entry.id == edited.id);
      if (index < 0) {
        _entries.add(edited);
      } else {
        _entries[index] = edited;
      }
      _entries.sort((a, b) => a.date.compareTo(b.date));
    });
    await _storage.saveEntries(_entries);
  }

  Future<void> _deleteEntry(BodyMetricsEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete entry?'),
        content: Text('Remove the entry from ${_dateLabel(entry.date)}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _entries.removeWhere((item) => item.id == entry.id));
    await _storage.saveEntries(_entries);
  }

  String _dateLabel(DateTime date) => '${date.day}/${date.month}/${date.year}';
  String _weightLabel(double kg) => _units == _Units.metric
      ? '${kg.toStringAsFixed(1)} kg'
      : '${(kg * 2.2046226218).toStringAsFixed(1)} lb';
  String _lengthLabel(double cm) => _units == _Units.metric
      ? '${cm.toStringAsFixed(1)} cm'
      : '${(cm / 2.54).toStringAsFixed(1)} in';

  @override
  void dispose() {
    _heightController.dispose();
    _heightInchesController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final weightEntries = _entries.where((entry) => entry.weightKg != null).toList();
    final latestWeight = weightEntries.isEmpty ? null : weightEntries.last.weightKg;
    final startingWeight = weightEntries.isEmpty ? null : weightEntries.first.weightKg;
    final weightChange = latestWeight != null && startingWeight != null
        ? latestWeight - startingWeight
        : null;
    final waistEntries = _entries.where((entry) => entry.waistCm != null).toList();
    final latestWaistEntry = waistEntries.isEmpty ? null : waistEntries.last;
    final category = _bmiCategory;
    final bmiColor = _categoryColor(context, category);
    final heightCm = _heightCm;
    final healthyWeightRange = heightCm == null
        ? null
        : [
            (18.5 * math.pow(heightCm / 100, 2)).toDouble(),
            (24.9 * math.pow(heightCm / 100, 2)).toDouble(),
          ];

    return Scaffold(
      appBar: AppBar(title: const Text('Body Metrics')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1050),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: [
                    _pageIntro(context),
                    const SizedBox(height: 18),
                    _sectionHeading(context, 'Overview', 'Your latest measurements at a glance'),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _overviewCard(
                          context,
                          icon: Icons.monitor_weight_outlined,
                          label: 'Current BMI',
                          value: _bmi?.toStringAsFixed(1) ?? '—',
                          detail: _age != null && _age! < 18
                              ? 'Adult category not applied'
                              : (category ?? 'Enter height and weight'),
                          color: bmiColor,
                        ),
                        _overviewCard(
                          context,
                          icon: Icons.scale_outlined,
                          label: 'Latest recorded weight',
                          value: latestWeight == null ? '—' : _weightLabel(latestWeight),
                          detail: weightEntries.isEmpty ? 'No entries yet' : _dateLabel(weightEntries.last.date),
                          color: colors.primary,
                        ),
                        _overviewCard(
                          context,
                          icon: Icons.trending_up_rounded,
                          label: 'Change since first entry',
                          value: weightChange == null ? '—' : '${weightChange > 0 ? '+' : ''}${_weightLabel(weightChange)}',
                          detail: weightEntries.length < 2 ? 'Record another weight to compare' : 'Across ${weightEntries.length} entries',
                          color: weightChange == null ? colors.primary : (weightChange <= 0 ? const Color(0xFF16A36A) : const Color(0xFFF59E0B)),
                        ),
                        _overviewCard(
                          context,
                          icon: Icons.straighten_rounded,
                          label: 'Latest waist',
                          value: latestWaistEntry?.waistCm == null ? '—' : _lengthLabel(latestWaistEntry!.waistCm!),
                          detail: latestWaistEntry == null ? 'No measurement yet' : _dateLabel(latestWaistEntry.date),
                          color: colors.tertiary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _sectionHeading(context, 'BMI Calculator', 'Calculate and understand your body mass index'),
                    const SizedBox(height: 10),
                    _calculatorCard(context, healthyWeightRange),
                    const SizedBox(height: 24),
                    _sectionHeading(context, 'Progress', 'Track weight entries over time'),
                    const SizedBox(height: 10),
                    _progressCard(context, weightEntries),
                    const SizedBox(height: 24),
                    _sectionHeading(context, 'Measurements', 'Save optional body measurements by date'),
                    const SizedBox(height: 10),
                    _measurementsCard(context, latestWaistEntry),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _pageIntro(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          colors: [colors.primaryContainer, colors.surfaceContainerHighest.withValues(alpha: .72)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(color: colors.primary.withValues(alpha: .12), borderRadius: BorderRadius.circular(16)),
            child: Icon(Icons.monitor_heart_outlined, color: colors.primary, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Body Metrics', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text('A simple view of your measurements and progress.', style: TextStyle(color: colors.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeading(BuildContext context, String title, String subtitle) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 3),
      Text(subtitle, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
    ],
  );

  Widget _overviewCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required String detail,
    required Color color,
  }) {
    final width = MediaQuery.sizeOf(context).width;
    final cardWidth = width < 540 ? (width - 44) / 2 : width < 850 ? (width - 56) / 3 : (width - 72) / 4;
    return SizedBox(
      width: math.min(cardWidth, 250).toDouble(),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 12),
              Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
              const SizedBox(height: 5),
              Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, color: color)),
              const SizedBox(height: 3),
              Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _calculatorCard(BuildContext context, List<double>? healthyWeightRange) {
    final colors = Theme.of(context).colorScheme;
    final under18 = _age != null && _age! < 18;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Text('Your measurements', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                SegmentedButton<_Units>(
                  segments: const [
                    ButtonSegment(value: _Units.metric, label: Text('Metric')),
                    ButtonSegment(value: _Units.imperial, label: Text('Imperial')),
                  ],
                  selected: {_units},
                  onSelectionChanged: (value) => _changeUnits(value.first),
                ),
              ],
            ),
            const SizedBox(height: 14),
            LayoutBuilder(builder: (context, constraints) {
              final imperial = _units == _Units.imperial;
              final heightFields = imperial
                  ? Row(children: [
                      Expanded(child: _numberField(_heightController, 'Height (ft)', Icons.height)),
                      const SizedBox(width: 10),
                      Expanded(child: _numberField(_heightInchesController, 'Inches', Icons.straighten_outlined)),
                    ])
                  : _numberField(_heightController, 'Height (cm)', Icons.height);
              final weightField = _numberField(_weightController, imperial ? 'Weight (lb)' : 'Weight (kg)', Icons.scale_outlined);
              if (constraints.maxWidth > 620) {
                return Row(children: [Expanded(child: heightFields), const SizedBox(width: 12), Expanded(child: weightField)]);
              }
              return Column(children: [heightFields, const SizedBox(height: 10), weightField]);
            }),
            if (_inputError != null) ...[
              const SizedBox(height: 8),
              Text(_inputError!, style: TextStyle(color: colors.error)),
            ],
            const SizedBox(height: 12),
            FilledButton.icon(onPressed: () => _calculate(), icon: const Icon(Icons.calculate_outlined), label: const Text('Calculate BMI')),
            if (_bmi != null) ...[
              const SizedBox(height: 18),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: colors.surfaceContainerHighest.withValues(alpha: .55), borderRadius: BorderRadius.circular(16)),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 10,
                  children: [
                    Row(mainAxisSize: MainAxisSize.min, children: [
                      Text(_bmi!.toStringAsFixed(1), style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: _categoryColor(context, _bmiCategory), fontWeight: FontWeight.w800)),
                      const SizedBox(width: 10),
                      Text(under18 ? 'Adult category not applied' : (_bmiCategory ?? ''), style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    ]),
                    if (!under18 && healthyWeightRange != null)
                      Text('BMI 18.5–24.9 weight: ${_weightLabel(healthyWeightRange[0])}–${_weightLabel(healthyWeightRange[1])}', style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              _bmiRangeIndicator(context, _bmi!, showMarker: !under18),
              if (under18) ...[
                const SizedBox(height: 10),
                Text('The ranges below are standard adult screening ranges. Adult BMI categories are not applied to people under 18.', style: TextStyle(color: colors.onSurfaceVariant)),
              ],
            ],
            const SizedBox(height: 14),
            Text(
              'BMI is a screening measure based on height and weight. It does not directly measure body fat or muscle mass and is not a diagnosis.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  Widget _numberField(TextEditingController controller, String label, IconData icon) => TextField(
    controller: controller,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
    onChanged: (_) {
      if (_inputError != null) setState(() => _inputError = null);
    },
  );

  Widget _bmiRangeIndicator(BuildContext context, double bmi, {required bool showMarker}) {
    const minBmi = 10.0;
    const maxBmi = 40.0;
    final colors = Theme.of(context).colorScheme;
    final marker = ((bmi - minBmi) / (maxBmi - minBmi)).clamp(0.0, 1.0);
    return Column(
      children: [
        SizedBox(
          height: 25,
          child: LayoutBuilder(builder: (context, constraints) => Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                top: 5,
                bottom: 5,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Row(children: [
                    Expanded(flex: 85, child: Container(color: const Color(0xFF60A5FA))),
                    Expanded(flex: 65, child: Container(color: const Color(0xFF34D399))),
                    Expanded(flex: 50, child: Container(color: const Color(0xFFFBBF24))),
                    Expanded(flex: 100, child: Container(color: const Color(0xFFF87171))),
                  ]),
                ),
              ),
              if (showMarker)
                Positioned(
                  left: (constraints.maxWidth * marker - 7).clamp(0.0, constraints.maxWidth - 14).toDouble(),
                  top: 0,
                  child: Container(width: 14, height: 25, decoration: BoxDecoration(color: colors.onSurface, border: Border.all(color: colors.surface, width: 2), borderRadius: BorderRadius.circular(8))),
                ),
            ],
          )),
        ),
        const SizedBox(height: 7),
        const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('<18.5', style: TextStyle(fontSize: 11)),
          Text('18.5–24.9', style: TextStyle(fontSize: 11)),
          Text('25–29.9', style: TextStyle(fontSize: 11)),
          Text('≥30', style: TextStyle(fontSize: 11)),
        ]),
        const SizedBox(height: 3),
        Text('Standard adult BMI ranges', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant)),
      ],
    );
  }

  Widget _progressCard(BuildContext context, List<BodyMetricsEntry> weightEntries) {
    final colors = Theme.of(context).colorScheme;
    final first = weightEntries.isEmpty ? null : weightEntries.first.weightKg!;
    final latest = weightEntries.isEmpty ? null : weightEntries.last.weightKg!;
    final change = first == null || latest == null ? null : latest - first;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 22,
              runSpacing: 12,
              children: [
                _miniStat(context, 'Starting', first == null ? '—' : _weightLabel(first)),
                _miniStat(context, 'Latest', latest == null ? '—' : _weightLabel(latest)),
                _miniStat(context, 'Total change', change == null ? '—' : '${change > 0 ? '+' : ''}${_weightLabel(change)}'),
              ],
            ),
            const SizedBox(height: 18),
            if (weightEntries.length >= 2)
              Column(children: [
                SizedBox(height: 170, width: double.infinity, child: _WeightChart(entries: weightEntries, valueLabel: _weightLabel)),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text(_dateLabel(weightEntries.first.date), style: Theme.of(context).textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant)),
                  Text(_dateLabel(weightEntries.last.date), style: Theme.of(context).textTheme.labelSmall?.copyWith(color: colors.onSurfaceVariant)),
                ]),
              ])
            else
              Container(
                height: 125,
                width: double.infinity,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: colors.surfaceContainerHighest.withValues(alpha: .4), borderRadius: BorderRadius.circular(14)),
                child: Text(weightEntries.isEmpty ? 'Your weight chart will appear here after you add entries.' : 'Add another entry to see your progress chart.', textAlign: TextAlign.center, style: TextStyle(color: colors.onSurfaceVariant)),
              ),
            const SizedBox(height: 14),
            Wrap(spacing: 10, runSpacing: 8, alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text('Weight history', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              FilledButton.tonalIcon(onPressed: () => _openEditor(includeWeight: true, includeMeasurements: false), icon: const Icon(Icons.add, size: 18), label: const Text('Record weight')),
            ]),
            const SizedBox(height: 6),
            if (weightEntries.isEmpty)
              Padding(padding: const EdgeInsets.symmetric(vertical: 14), child: Text('No weight entries yet.', style: TextStyle(color: colors.onSurfaceVariant)))
            else
              for (final entry in weightEntries.reversed.take(8))
                _entryTile(
                  context,
                  icon: Icons.scale_outlined,
                  title: _weightLabel(entry.weightKg!),
                  date: entry.date,
                  onEdit: () => _openEditor(initial: entry, includeWeight: true, includeMeasurements: entry.hasMeasurements),
                  onDelete: () => _deleteEntry(entry),
                ),
            if (weightEntries.length > 8)
              Padding(padding: const EdgeInsets.only(top: 6), child: Text('${weightEntries.length - 8} earlier entries are kept in your history.', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant))),
          ],
        ),
      ),
    );
  }

  Widget _miniStat(BuildContext context, String label, String value) => SizedBox(
    width: 135,
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
      const SizedBox(height: 3),
      Text(value, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
    ]),
  );

  Widget _measurementsCard(BuildContext context, BodyMetricsEntry? latestWaistEntry) {
    final colors = Theme.of(context).colorScheme;
    final measuredEntries = _entries.where((entry) => entry.hasMeasurements).toList().reversed.toList();
    final heightCm = _heightCm;
    final waistRatio = latestWaistEntry?.waistCm != null && heightCm != null && heightCm > 0
        ? latestWaistEntry!.waistCm! / heightCm
        : null;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(spacing: 10, runSpacing: 8, alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text('Body measurements', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              FilledButton.tonalIcon(onPressed: () => _openEditor(includeWeight: false, includeMeasurements: true), icon: const Icon(Icons.add, size: 18), label: const Text('Add measurements')),
            ]),
            const SizedBox(height: 10),
            if (measuredEntries.isEmpty)
              Text('Save a waist, chest, arm, hip or thigh measurement to start a history.', style: TextStyle(color: colors.onSurfaceVariant))
            else
              for (final entry in measuredEntries.take(6))
                _entryTile(
                  context,
                  icon: Icons.straighten_rounded,
                  title: _measurementSummary(entry),
                  date: entry.date,
                  onEdit: () => _openEditor(initial: entry, includeWeight: entry.weightKg != null, includeMeasurements: true),
                  onDelete: () => _deleteEntry(entry),
                ),
            if (waistRatio != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: colors.primaryContainer.withValues(alpha: .5), borderRadius: BorderRadius.circular(14)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Waist-to-height ratio  ${waistRatio.toStringAsFixed(2)}', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text('Calculated from the latest saved waist and the height above. It is a screening measure, not a diagnosis, and may be less useful during pregnancy or in some individual health contexts.', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
                ]),
              ),
            ] else
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text('Enter a valid height above and save a waist measurement to see the waist-to-height ratio.', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
              ),
          ],
        ),
      ),
    );
  }

  String _measurementSummary(BodyMetricsEntry entry) {
    final values = <String>[];
    void add(String label, double? value) {
      if (value != null) values.add('$label ${_lengthLabel(value)}');
    }
    add('Waist', entry.waistCm);
    add('Chest', entry.chestCm);
    if (entry.leftArmCm != null && entry.rightArmCm != null) {
      values.add('Arms L ${_lengthLabel(entry.leftArmCm!)} / R ${_lengthLabel(entry.rightArmCm!)}');
    } else {
      add('Arm', entry.leftArmCm ?? entry.rightArmCm);
    }
    add('Hips', entry.hipsCm);
    if (entry.leftThighCm != null && entry.rightThighCm != null) {
      values.add('Thighs L ${_lengthLabel(entry.leftThighCm!)} / R ${_lengthLabel(entry.rightThighCm!)}');
    } else {
      add('Thigh', entry.leftThighCm ?? entry.rightThighCm);
    }
    return values.join(' · ');
  }

  Widget _entryTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required DateTime date,
    required VoidCallback onEdit,
    required VoidCallback onDelete,
  }) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: CircleAvatar(backgroundColor: Theme.of(context).colorScheme.primaryContainer, child: Icon(icon, color: Theme.of(context).colorScheme.primary, size: 19)),
    title: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
    subtitle: Text(_dateLabel(date)),
    trailing: PopupMenuButton<String>(
      tooltip: 'Entry actions',
      onSelected: (value) => value == 'edit' ? onEdit() : onDelete(),
      itemBuilder: (_) => const [
        PopupMenuItem(value: 'edit', child: Text('Edit')),
        PopupMenuItem(value: 'delete', child: Text('Delete')),
      ],
    ),
  );
}

class _EntryEditor extends StatefulWidget {
  const _EntryEditor({
    this.initial,
    required this.units,
    required this.includeWeight,
    required this.includeMeasurements,
  });

  final BodyMetricsEntry? initial;
  final _Units units;
  final bool includeWeight;
  final bool includeMeasurements;

  @override
  State<_EntryEditor> createState() => _EntryEditorState();
}

class _EntryEditorState extends State<_EntryEditor> {
  late DateTime _date;
  late final Map<String, TextEditingController> _controllers;
  String? _error;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _date = initial?.date ?? DateTime.now();
    double displayWeight(double? value) => value == null
        ? 0
        : widget.units == _Units.metric ? value : value * 2.2046226218;
    double displayLength(double? value) => value == null
        ? 0
        : widget.units == _Units.metric ? value : value / 2.54;
    _controllers = {
      'weight': TextEditingController(text: initial?.weightKg == null ? '' : displayWeight(initial!.weightKg).toStringAsFixed(1)),
      'waist': TextEditingController(text: initial?.waistCm == null ? '' : displayLength(initial!.waistCm).toStringAsFixed(1)),
      'chest': TextEditingController(text: initial?.chestCm == null ? '' : displayLength(initial!.chestCm).toStringAsFixed(1)),
      'leftArm': TextEditingController(text: initial?.leftArmCm == null ? '' : displayLength(initial!.leftArmCm).toStringAsFixed(1)),
      'rightArm': TextEditingController(text: initial?.rightArmCm == null ? '' : displayLength(initial!.rightArmCm).toStringAsFixed(1)),
      'hips': TextEditingController(text: initial?.hipsCm == null ? '' : displayLength(initial!.hipsCm).toStringAsFixed(1)),
      'leftThigh': TextEditingController(text: initial?.leftThighCm == null ? '' : displayLength(initial!.leftThighCm).toStringAsFixed(1)),
      'rightThigh': TextEditingController(text: initial?.rightThighCm == null ? '' : displayLength(initial!.rightThighCm).toStringAsFixed(1)),
    };
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (selected != null) setState(() => _date = selected);
  }

  double? _parse(String key, {required bool isWeight}) {
    final text = _controllers[key]!.text.trim();
    if (text.isEmpty) return null;
    final value = double.tryParse(text);
    if (value == null || !value.isFinite || value <= 0 || value > 1000) {
      throw FormatException('Check the ${key.toLowerCase()} value.');
    }
    if (isWeight) return widget.units == _Units.metric ? value : value / 2.2046226218;
    return widget.units == _Units.metric ? value : value * 2.54;
  }

  void _save() {
    try {
      final initial = widget.initial;
      final weight = widget.includeWeight ? _parse('weight', isWeight: true) : initial?.weightKg;
      final waist = widget.includeMeasurements ? _parse('waist', isWeight: false) : initial?.waistCm;
      final chest = widget.includeMeasurements ? _parse('chest', isWeight: false) : initial?.chestCm;
      final leftArm = widget.includeMeasurements ? _parse('leftArm', isWeight: false) : initial?.leftArmCm;
      final rightArm = widget.includeMeasurements ? _parse('rightArm', isWeight: false) : initial?.rightArmCm;
      final hips = widget.includeMeasurements ? _parse('hips', isWeight: false) : initial?.hipsCm;
      final leftThigh = widget.includeMeasurements ? _parse('leftThigh', isWeight: false) : initial?.leftThighCm;
      final rightThigh = widget.includeMeasurements ? _parse('rightThigh', isWeight: false) : initial?.rightThighCm;
      if (weight == null && [waist, chest, leftArm, rightArm, hips, leftThigh, rightThigh].every((value) => value == null)) {
        setState(() => _error = 'Enter at least one value to save this entry.');
        return;
      }
      Navigator.of(context).pop(BodyMetricsEntry(
        id: initial?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        date: _date,
        weightKg: weight,
        waistCm: waist,
        chestCm: chest,
        leftArmCm: leftArm,
        rightArmCm: rightArm,
        hipsCm: hips,
        leftThighCm: leftThigh,
        rightThighCm: rightThigh,
      ));
    } on FormatException catch (error) {
      setState(() => _error = error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final unitLabel = widget.units == _Units.metric ? 'cm' : 'in';
    return AlertDialog(
      title: Text(widget.initial == null ? (widget.includeWeight ? 'Record weight' : 'Add measurements') : 'Edit entry'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OutlinedButton.icon(onPressed: _pickDate, icon: const Icon(Icons.calendar_today_outlined), label: Text('${_date.day}/${_date.month}/${_date.year}')),
              const SizedBox(height: 12),
              if (widget.includeWeight) _field('weight', widget.units == _Units.metric ? 'Weight (kg)' : 'Weight (lb)', Icons.scale_outlined),
              if (widget.includeMeasurements) ...[
                Text('Measurements ($unitLabel)', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                _field('waist', 'Waist', Icons.straighten_rounded),
                _field('chest', 'Chest', Icons.accessibility_new_rounded),
                Row(children: [Expanded(child: _field('leftArm', 'Left arm', Icons.fitness_center_rounded)), const SizedBox(width: 8), Expanded(child: _field('rightArm', 'Right arm', Icons.fitness_center_rounded))]),
                _field('hips', 'Hips', Icons.accessibility_new_rounded),
                Row(children: [Expanded(child: _field('leftThigh', 'Left thigh', Icons.directions_walk_rounded)), const SizedBox(width: 8), Expanded(child: _field('rightThigh', 'Right thigh', Icons.directions_walk_rounded))]),
              ],
              if (_error != null) ...[
                const SizedBox(height: 4),
                Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }

  Widget _field(String key, String label, IconData icon) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: TextField(
      controller: _controllers[key],
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon), isDense: true),
    ),
  );
}

class _WeightChart extends StatelessWidget {
  const _WeightChart({required this.entries, required this.valueLabel});

  final List<BodyMetricsEntry> entries;
  final String Function(double) valueLabel;

  @override
  Widget build(BuildContext context) {
    final values = entries.map((entry) => entry.weightKg!).toList();
    final min = values.reduce((first, second) => math.min(first, second).toDouble());
    final max = values.reduce((first, second) => math.max(first, second).toDouble());
    return CustomPaint(
      painter: _WeightChartPainter(
        values: values,
        minValue: min == max ? min - .5 : min,
        maxValue: min == max ? max + .5 : max,
        lineColor: Theme.of(context).colorScheme.primary,
        gridColor: Theme.of(context).colorScheme.outlineVariant,
      ),
      child: Align(
        alignment: Alignment.topLeft,
        child: Padding(
          padding: const EdgeInsets.only(left: 2, top: 1),
          child: Text('${valueLabel(max)}  /  ${valueLabel(min)}', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ),
      ),
    );
  }
}

class _WeightChartPainter extends CustomPainter {
  const _WeightChartPainter({required this.values, required this.minValue, required this.maxValue, required this.lineColor, required this.gridColor});

  final List<double> values;
  final double minValue;
  final double maxValue;
  final Color lineColor;
  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    const left = 5.0;
    const top = 26.0;
    const right = 5.0;
    const bottom = 9.0;
    final chart = Rect.fromLTRB(left, top, size.width - right, size.height - bottom);
    final grid = Paint()..color = gridColor.withValues(alpha: .65)..strokeWidth = 1;
    for (var index = 0; index < 3; index++) {
      final y = chart.top + chart.height * index / 2;
      canvas.drawLine(Offset(chart.left, y), Offset(chart.right, y), grid);
    }
    final points = <Offset>[];
    for (var index = 0; index < values.length; index++) {
      final x = values.length == 1 ? chart.center.dx : chart.left + chart.width * index / (values.length - 1);
      final fraction = (values[index] - minValue) / (maxValue - minValue);
      final y = chart.bottom - chart.height * fraction;
      points.add(Offset(x, y));
    }
    if (points.length > 1) {
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (var index = 1; index < points.length; index++) {
        path.lineTo(points[index].dx, points[index].dy);
      }
      canvas.drawPath(path, Paint()..color = lineColor..strokeWidth = 2.5..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round);
    }
    final dot = Paint()..color = lineColor;
    for (final point in points) {
      canvas.drawCircle(point, 4, Paint()..color = Colors.white);
      canvas.drawCircle(point, 3, dot);
    }
  }

  @override
  bool shouldRepaint(covariant _WeightChartPainter oldDelegate) => oldDelegate.values != values || oldDelegate.minValue != minValue || oldDelegate.maxValue != maxValue || oldDelegate.lineColor != lineColor;
}
