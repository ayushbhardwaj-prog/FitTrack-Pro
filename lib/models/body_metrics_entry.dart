class BodyMetricsEntry {
  const BodyMetricsEntry({
    required this.id,
    required this.date,
    this.weightKg,
    this.waistCm,
    this.chestCm,
    this.leftArmCm,
    this.rightArmCm,
    this.hipsCm,
    this.leftThighCm,
    this.rightThighCm,
  });

  final String id;
  final DateTime date;
  final double? weightKg;
  final double? waistCm;
  final double? chestCm;
  final double? leftArmCm;
  final double? rightArmCm;
  final double? hipsCm;
  final double? leftThighCm;
  final double? rightThighCm;

  bool get hasMeasurements => [
    waistCm, chestCm, leftArmCm, rightArmCm, hipsCm, leftThighCm, rightThighCm,
  ].any((value) => value != null);

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'weightKg': weightKg,
    'waistCm': waistCm,
    'chestCm': chestCm,
    'leftArmCm': leftArmCm,
    'rightArmCm': rightArmCm,
    'hipsCm': hipsCm,
    'leftThighCm': leftThighCm,
    'rightThighCm': rightThighCm,
  };

  factory BodyMetricsEntry.fromJson(Map<String, dynamic> json) {
    double? number(String key) => (json[key] as num?)?.toDouble();
    return BodyMetricsEntry(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      weightKg: number('weightKg'),
      waistCm: number('waistCm'),
      chestCm: number('chestCm'),
      leftArmCm: number('leftArmCm'),
      rightArmCm: number('rightArmCm'),
      hipsCm: number('hipsCm'),
      leftThighCm: number('leftThighCm'),
      rightThighCm: number('rightThighCm'),
    );
  }
}
