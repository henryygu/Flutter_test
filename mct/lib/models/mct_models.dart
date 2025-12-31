class Period {
  final DateTime startDate;
  final DateTime? endDate;
  final List<String> symptoms;

  Period({required this.startDate, this.endDate, this.symptoms = const []});

  bool get isOngoing => endDate == null;

  Map<String, dynamic> toJson() => {
    'startDate': startDate.toIso8601String(),
    'endDate': endDate?.toIso8601String(),
    'symptoms': symptoms,
  };

  factory Period.fromJson(Map<String, dynamic> json) => Period(
    startDate: DateTime.parse(json['startDate']),
    endDate: json['endDate'] != null ? DateTime.parse(json['endDate']) : null,
    symptoms: List<String>.from(json['symptoms'] ?? []),
  );
}

class CycleSettings {
  final int averageCycleLength;
  final int averagePeriodLength;
  final int lutealPhaseLength;

  CycleSettings({
    this.averageCycleLength = 28,
    this.averagePeriodLength = 5,
    this.lutealPhaseLength = 14,
  });

  Map<String, dynamic> toJson() => {
    'averageCycleLength': averageCycleLength,
    'averagePeriodLength': averagePeriodLength,
    'lutealPhaseLength': lutealPhaseLength,
  };

  factory CycleSettings.fromJson(Map<String, dynamic> json) => CycleSettings(
    averageCycleLength: json['averageCycleLength'] ?? 28,
    averagePeriodLength: json['averagePeriodLength'] ?? 5,
    lutealPhaseLength: json['lutealPhaseLength'] ?? 14,
  );

  CycleSettings copyWith({
    int? averageCycleLength,
    int? averagePeriodLength,
    int? lutealPhaseLength,
  }) {
    return CycleSettings(
      averageCycleLength: averageCycleLength ?? this.averageCycleLength,
      averagePeriodLength: averagePeriodLength ?? this.averagePeriodLength,
      lutealPhaseLength: lutealPhaseLength ?? this.lutealPhaseLength,
    );
  }
}
