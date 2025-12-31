import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/tracker_provider.dart';
import '../models/mct_models.dart';
import 'package:intl/intl.dart';

class MCTCalendarView extends StatefulWidget {
  const MCTCalendarView({super.key});

  @override
  State<MCTCalendarView> createState() => _MCTCalendarViewState();
}

class _MCTCalendarViewState extends State<MCTCalendarView> {
  bool _isEditMode = false;
  final Set<DateTime> _selectedDates = {};
  late ScrollController _scrollController;
  late DateTime _startMonth;
  late DateTime _endMonth;

  // Colors for different states
  static const Color confirmedPeriodColor = Color(0xFFE8A0BF); // Pink
  static const Color predictedPeriodColor = Color(0xFFFFB6C1); // Light pink
  static const Color fertileColor = Color(0xFF98D8AA); // Light green
  static const Color ovulationColor = Color(0xFF4CAF50); // Green
  static const Color selectedColor = Color(0xFFBA94D1); // Purple

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _startMonth = DateTime(DateTime.now().year - 1, DateTime.now().month, 1);
    _endMonth = DateTime(DateTime.now().year + 1, DateTime.now().month, 1);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _toggleDateSelection(DateTime date) {
    setState(() {
      final normalizedDate = DateTime(date.year, date.month, date.day);
      if (_selectedDates.contains(normalizedDate)) {
        _selectedDates.remove(normalizedDate);
      } else {
        _selectedDates.add(normalizedDate);
      }
    });
  }

  void _toggleEditMode() {
    setState(() {
      _isEditMode = !_isEditMode;
      if (!_isEditMode) {
        _selectedDates.clear();
      }
    });
  }

  void _savePeriodFromSelection() {
    if (_selectedDates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one date')),
      );
      return;
    }

    final sortedDates = _selectedDates.toList()..sort();
    final startDate = sortedDates.first;
    final endDate = sortedDates.last;

    final provider = Provider.of<TrackerProvider>(context, listen: false);
    provider.addPeriod(Period(startDate: startDate, endDate: endDate));

    setState(() {
      _isEditMode = false;
      _selectedDates.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Period logged! Predictions updated.'),
        backgroundColor: confirmedPeriodColor,
      ),
    );
  }

  List<DateTime> _getMonthsList() {
    List<DateTime> months = [];
    DateTime current = _startMonth;
    while (current.isBefore(_endMonth) || current.isAtSameMomentAs(_endMonth)) {
      months.add(current);
      current = DateTime(current.year, current.month + 1, 1);
    }
    return months;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Select Period Dates' : 'Calendar'),
        actions: [
          if (_isEditMode)
            TextButton(
              onPressed: () {
                setState(() {
                  _isEditMode = false;
                  _selectedDates.clear();
                });
              },
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showLegendDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildLegend(),
          Expanded(
            child: Consumer<TrackerProvider>(
              builder: (context, provider, child) {
                final months = _getMonthsList();

                return ListView.builder(
                  controller: _scrollController,
                  itemCount: months.length,
                  itemBuilder: (context, index) {
                    return _buildMonthCalendar(months[index], provider);
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: _isEditMode
          ? FloatingActionButton.extended(
              onPressed: _savePeriodFromSelection,
              backgroundColor: confirmedPeriodColor,
              icon: const Icon(Icons.check),
              label: Text('Save (${_selectedDates.length} days)'),
            )
          : FloatingActionButton.extended(
              onPressed: _toggleEditMode,
              backgroundColor: confirmedPeriodColor,
              icon: const Icon(Icons.edit),
              label: const Text('Log Period'),
            ),
    );
  }

  Widget _buildMonthCalendar(DateTime month, TrackerProvider provider) {
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final firstDayOfMonth = DateTime(month.year, month.month, 1);
    final startingWeekday = firstDayOfMonth.weekday % 7; // Sunday = 0

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            child: Text(
              DateFormat('MMMM yyyy').format(month),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF424242),
                fontSize: 16,
              ),
            ),
          ),
          // Weekday headers
          Row(
            children: ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                .map(
                  (day) => Expanded(
                    child: Center(
                      child: Text(
                        day,
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 4),
          // Calendar grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1.0,
              crossAxisSpacing: 2,
              mainAxisSpacing: 2,
            ),
            itemCount: startingWeekday + daysInMonth,
            itemBuilder: (context, index) {
              if (index < startingWeekday) {
                return const SizedBox();
              }
              final day = index - startingWeekday + 1;
              final date = DateTime(month.year, month.month, day);
              return _buildDayCell(date, provider);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildLegendItem('Period', confirmedPeriodColor, false),
          _buildLegendItem('Predicted', predictedPeriodColor, true),
          _buildLegendItem('Fertile', fertileColor, false),
          _buildLegendItem('Ovulation', ovulationColor, false),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color, bool isDotted) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: isDotted ? Colors.transparent : color,
            shape: BoxShape.circle,
            border: isDotted ? Border.all(color: color, width: 1.5) : null,
          ),
        ),
        const SizedBox(width: 3),
        Text(label, style: TextStyle(fontSize: 9, color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildDayCell(DateTime date, TrackerProvider provider) {
    final normalizedDate = DateTime(date.year, date.month, date.day);
    final isToday = _isToday(date);

    Color? backgroundColor;
    Color textColor = const Color(0xFF424242);
    bool isBold = false;
    bool isDottedBorder = false;
    Color? borderColor;

    // Check if this date is selected in edit mode
    final isSelectedInEditMode = _selectedDates.contains(normalizedDate);

    // Always check for confirmed periods (even in edit mode)
    final isConfirmed = provider.isConfirmedPeriodDay(date);
    final isPredicted = provider.isPredictedPeriodDay(date);
    final isOvulation = provider.isOvulationDay(date);
    final isFertile = provider.isFertileDay(date);

    if (isConfirmed) {
      backgroundColor = confirmedPeriodColor;
      textColor = Colors.white;
      isBold = true;
    } else if (isPredicted) {
      // Dotted border for predicted
      isDottedBorder = true;
      borderColor = predictedPeriodColor;
      textColor = predictedPeriodColor;
    } else if (isOvulation) {
      isDottedBorder = true;
      borderColor = ovulationColor;
      backgroundColor = ovulationColor;
      textColor = Colors.white;
      isBold = true;
    } else if (isFertile) {
      isDottedBorder = true;
      borderColor = fertileColor;
      backgroundColor = fertileColor.withValues(alpha: 0.3);
      textColor = const Color(0xFF2E7D32);
    }

    // Override with selection in edit mode
    if (_isEditMode && isSelectedInEditMode) {
      backgroundColor = selectedColor;
      textColor = Colors.white;
      isBold = true;
      isDottedBorder = false;
    }

    return GestureDetector(
      onTap: () {
        if (_isEditMode) {
          _toggleDateSelection(date);
        } else {
          _showDayInfoDialog(context, date, provider);
        }
      },
      child: Container(
        margin: const EdgeInsets.all(1),
        decoration: BoxDecoration(
          color: backgroundColor ?? Colors.transparent,
          shape: BoxShape.circle,
          border: isDottedBorder
              ? Border.all(color: borderColor ?? Colors.transparent, width: 1.5)
              : isToday
              ? Border.all(color: const Color(0xFF424242), width: 1)
              : null,
        ),
        child: Center(
          child: Text(
            '${date.day}',
            style: TextStyle(
              color: textColor,
              fontWeight: isBold || isToday
                  ? FontWeight.bold
                  : FontWeight.normal,
              fontSize: 11,
            ),
          ),
        ),
      ),
    );
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  void _showDayInfoDialog(
    BuildContext context,
    DateTime date,
    TrackerProvider provider,
  ) {
    final isConfirmed = provider.isConfirmedPeriodDay(date);
    final isPredicted = provider.isPredictedPeriodDay(date);
    final isFertile = provider.isFertileDay(date);
    final isOvulation = provider.isOvulationDay(date);

    String status = 'Regular day';
    Color statusColor = Colors.grey;

    if (isConfirmed) {
      status = 'Confirmed Period';
      statusColor = confirmedPeriodColor;
    } else if (isPredicted) {
      status = 'Predicted Period';
      statusColor = predictedPeriodColor;
    } else if (isOvulation) {
      status = 'Ovulation Day';
      statusColor = ovulationColor;
    } else if (isFertile) {
      status = 'Fertile Window';
      statusColor = fertileColor;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(DateFormat('MMM d, yyyy').format(date)),
        content: Row(
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: statusColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Text(status),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showLegendDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Calendar Legend'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildLegendDialogItem(
              'Confirmed Period',
              confirmedPeriodColor,
              'Days you have logged',
              false,
            ),
            const SizedBox(height: 12),
            _buildLegendDialogItem(
              'Predicted Period',
              predictedPeriodColor,
              'Estimated future periods (dotted)',
              true,
            ),
            const SizedBox(height: 12),
            _buildLegendDialogItem(
              'Fertile Window',
              fertileColor,
              'High chance of conception',
              false,
            ),
            const SizedBox(height: 12),
            _buildLegendDialogItem(
              'Ovulation',
              ovulationColor,
              'Peak fertility day',
              false,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendDialogItem(
    String title,
    Color color,
    String description,
    bool isDotted,
  ) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: isDotted ? Colors.transparent : color,
            borderRadius: BorderRadius.circular(12),
            border: isDotted ? Border.all(color: color, width: 2) : null,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(
                description,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
