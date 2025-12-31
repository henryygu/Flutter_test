import 'package:flutter/material.dart';
import '../models/mct_models.dart';
import '../services/storage_service.dart';
import '../services/prediction_service.dart';

class TrackerProvider with ChangeNotifier {
  final StorageService _storage = StorageService();

  List<Period> _history = [];
  bool _isLoading = true;

  List<Period> get history => _history;
  bool get isLoading => _isLoading;

  TrackerProvider() {
    _init();
  }

  Future<void> _init() async {
    _history = await _storage.loadPeriods();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addPeriod(Period period) async {
    _history.add(period);
    _history.sort((a, b) => b.startDate.compareTo(a.startDate));
    await _storage.savePeriods(_history);
    notifyListeners();
  }

  Future<void> removePeriod(Period period) async {
    _history.removeWhere(
      (p) => p.startDate == period.startDate && p.endDate == period.endDate,
    );
    await _storage.savePeriods(_history);
    notifyListeners();
  }

  // Calculated values from actual data
  int get averageCycleLength =>
      PredictionService.calculateAverageCycleLength(_history);
  int get averagePeriodLength =>
      PredictionService.calculateAveragePeriodLength(_history);

  DateTime get nextPredictedPeriod =>
      PredictionService.predictNextPeriod(_history);

  List<DateTimeRange> get futurePredictions =>
      PredictionService.predictFuturePeriods(_history);

  List<DateTimeRange> get fertileWindows =>
      PredictionService.predictFertileWindows(_history);

  int get daysUntilNextPeriod =>
      PredictionService.getDaysUntilNextPeriod(_history);

  bool get isOnPeriod => PredictionService.isCurrentlyOnPeriod(_history);

  int get currentPeriodDay => PredictionService.getCurrentPeriodDay(_history);

  /// Check if a date is a confirmed period day
  bool isConfirmedPeriodDay(DateTime date) {
    final checkDate = DateTime(date.year, date.month, date.day);
    for (var period in _history) {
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
          : start.add(Duration(days: averagePeriodLength - 1));

      if (!checkDate.isBefore(start) && !checkDate.isAfter(end)) {
        return true;
      }
    }
    return false;
  }

  /// Check if a date is a predicted period day
  bool isPredictedPeriodDay(DateTime date) {
    final checkDate = DateTime(date.year, date.month, date.day);
    for (var prediction in futurePredictions) {
      final start = DateTime(
        prediction.start.year,
        prediction.start.month,
        prediction.start.day,
      );
      final end = DateTime(
        prediction.end.year,
        prediction.end.month,
        prediction.end.day,
      );

      if (!checkDate.isBefore(start) && !checkDate.isAfter(end)) {
        return true;
      }
    }
    return false;
  }

  /// Check if a date is a fertile window day
  bool isFertileDay(DateTime date) {
    final checkDate = DateTime(date.year, date.month, date.day);
    for (var window in fertileWindows) {
      final start = DateTime(
        window.start.year,
        window.start.month,
        window.start.day,
      );
      final end = DateTime(window.end.year, window.end.month, window.end.day);

      if (!checkDate.isBefore(start) && !checkDate.isAfter(end)) {
        return true;
      }
    }
    return false;
  }

  /// Check if a date is ovulation day
  bool isOvulationDay(DateTime date) {
    final checkDate = DateTime(date.year, date.month, date.day);
    for (var window in fertileWindows) {
      final ovulation = DateTime(
        window.end.year,
        window.end.month,
        window.end.day,
      );
      if (checkDate == ovulation) {
        return true;
      }
    }
    return false;
  }
}
