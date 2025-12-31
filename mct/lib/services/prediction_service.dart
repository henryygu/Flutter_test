import 'package:flutter/material.dart';
import '../models/mct_models.dart';

class PredictionService {
  /// Calculates average cycle length from historical data
  static int calculateAverageCycleLength(List<Period> history) {
    if (history.length < 2) return 28; // Default fallback

    final sorted = List<Period>.from(history)
      ..sort((a, b) => a.startDate.compareTo(b.startDate));

    List<int> lengths = [];
    for (int i = 0; i < sorted.length - 1; i++) {
      final daysBetween = sorted[i + 1].startDate
          .difference(sorted[i].startDate)
          .inDays;
      // Only count reasonable cycle lengths (15-60 days)
      if (daysBetween >= 15 && daysBetween <= 60) {
        lengths.add(daysBetween);
      }
    }

    if (lengths.isEmpty) return 28;
    return (lengths.reduce((a, b) => a + b) / lengths.length).round();
  }

  /// Calculates average period length from historical data
  static int calculateAveragePeriodLength(List<Period> history) {
    if (history.isEmpty) return 5; // Default fallback

    List<int> lengths = [];
    for (var period in history) {
      if (period.endDate != null) {
        final length = period.endDate!.difference(period.startDate).inDays + 1;
        if (length >= 1 && length <= 14) {
          lengths.add(length);
        }
      }
    }

    if (lengths.isEmpty) return 5;
    return (lengths.reduce((a, b) => a + b) / lengths.length).round();
  }

  /// Calculates the next predicted period date based on historical data
  static DateTime predictNextPeriod(List<Period> history) {
    if (history.isEmpty) {
      return DateTime.now().add(const Duration(days: 28));
    }

    final sorted = List<Period>.from(history)
      ..sort((a, b) => b.startDate.compareTo(a.startDate));
    final lastPeriod = sorted.first;
    final avgCycle = calculateAverageCycleLength(history);

    DateTime predicted = lastPeriod.startDate.add(Duration(days: avgCycle));

    // If predicted is in the past, keep adding cycles until it's in the future
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    while (predicted.isBefore(today)) {
      predicted = predicted.add(Duration(days: avgCycle));
    }

    return predicted;
  }

  /// Calculates predicted future periods for a given range
  static List<DateTimeRange> predictFuturePeriods(
    List<Period> history, {
    int count = 6,
  }) {
    if (history.isEmpty) {
      return [];
    }

    List<DateTimeRange> predictions = [];
    int avgCycle = calculateAverageCycleLength(history);
    int avgPeriod = calculateAveragePeriodLength(history);

    final sorted = List<Period>.from(history)
      ..sort((a, b) => b.startDate.compareTo(a.startDate));
    final lastPeriod = sorted.first;

    // Start predicting from the last logged period
    DateTime nextStart = lastPeriod.startDate.add(Duration(days: avgCycle));

    for (int i = 0; i < count; i++) {
      // Skip if this prediction overlaps with a confirmed period
      bool overlapsConfirmed = false;
      for (var period in history) {
        final periodEnd =
            period.endDate ??
            period.startDate.add(Duration(days: avgPeriod - 1));
        if (!(nextStart.isAfter(periodEnd) ||
            nextStart
                .add(Duration(days: avgPeriod - 1))
                .isBefore(period.startDate))) {
          overlapsConfirmed = true;
          break;
        }
      }

      if (!overlapsConfirmed) {
        predictions.add(
          DateTimeRange(
            start: nextStart,
            end: nextStart.add(Duration(days: avgPeriod - 1)),
          ),
        );
      }
      nextStart = nextStart.add(Duration(days: avgCycle));
    }

    return predictions;
  }

  /// Calculates fertile windows for predicted periods
  static List<DateTimeRange> predictFertileWindows(
    List<Period> history, {
    int count = 6,
  }) {
    if (history.isEmpty) {
      return [];
    }

    List<DateTimeRange> fertileWindows = [];
    int avgCycle = calculateAverageCycleLength(history);
    int lutealPhase = 14; // Standard luteal phase

    final sorted = List<Period>.from(history)
      ..sort((a, b) => b.startDate.compareTo(a.startDate));
    final lastPeriod = sorted.first;

    DateTime nextPeriodStart = lastPeriod.startDate.add(
      Duration(days: avgCycle),
    );

    for (int i = 0; i < count; i++) {
      // Ovulation is typically 14 days before next period
      final ovulationDate = nextPeriodStart.subtract(
        Duration(days: lutealPhase),
      );
      // Fertile window is 5 days before ovulation plus ovulation day
      final fertileStart = ovulationDate.subtract(const Duration(days: 5));

      fertileWindows.add(
        DateTimeRange(start: fertileStart, end: ovulationDate),
      );

      nextPeriodStart = nextPeriodStart.add(Duration(days: avgCycle));
    }

    return fertileWindows;
  }

  /// Get days until next period
  static int getDaysUntilNextPeriod(List<Period> history) {
    final nextPeriod = predictNextPeriod(history);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final nextDate = DateTime(
      nextPeriod.year,
      nextPeriod.month,
      nextPeriod.day,
    );
    return nextDate.difference(today).inDays;
  }

  /// Check if currently on period
  static bool isCurrentlyOnPeriod(List<Period> history) {
    if (history.isEmpty) return false;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    for (var period in history) {
      final start = DateTime(
        period.startDate.year,
        period.startDate.month,
        period.startDate.day,
      );
      final end = period.endDate != null
          ? DateTime(
              period.endDate!.year,
              period.endDate!.month,
              period.endDate!.day,
            )
          : start.add(
              Duration(days: calculateAveragePeriodLength(history) - 1),
            );

      if (!today.isBefore(start) && !today.isAfter(end)) {
        return true;
      }
    }
    return false;
  }

  /// Get current period day (1-indexed)
  static int getCurrentPeriodDay(List<Period> history) {
    if (history.isEmpty) return 0;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final sorted = List<Period>.from(history)
      ..sort((a, b) => b.startDate.compareTo(a.startDate));

    for (var period in sorted) {
      final start = DateTime(
        period.startDate.year,
        period.startDate.month,
        period.startDate.day,
      );
      final end = period.endDate != null
          ? DateTime(
              period.endDate!.year,
              period.endDate!.month,
              period.endDate!.day,
            )
          : start.add(
              Duration(days: calculateAveragePeriodLength(history) - 1),
            );

      if (!today.isBefore(start) && !today.isAfter(end)) {
        return today.difference(start).inDays + 1;
      }
    }
    return 0;
  }
}
