import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/tracker_provider.dart';
import '../models/mct_models.dart';
import 'package:intl/intl.dart';

class MCTCalendarView extends StatefulWidget {
  const MCTCalendarView({super.key});

  @override
  State<MCTCalendarView> createState() => MCTCalendarViewState();
}

class MCTCalendarViewState extends State<MCTCalendarView> {
  void startEditMode() {
    setState(() {
      _isEditMode = true;
      _selectedDates.clear();
      _autoSelectedDates.clear();
      _primarySelectedDate = null;
    });
  }

  bool _isEditMode = false;
  final Set<DateTime> _selectedDates = {};
  final Set<DateTime> _autoSelectedDates = {};
  DateTime? _primarySelectedDate;
  late ScrollController _scrollController;
  late DateTime _startMonth;
  late DateTime _endMonth;
  bool _showScrollToTodayButton = false;

  // Premium Colors
  static const Color confirmedPeriodColor = Color(0xFFE8A0BF);
  static const Color predictedPeriodColor = Color(0xFFFFB6C1);
  static const Color fertileColor = Color(0xFF98D8AA);
  static const Color ovulationColor = Color(0xFF4CAF50);
  static const Color selectedColor = Color(0xFFBA94D1);

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _startMonth = DateTime(DateTime.now().year - 1, DateTime.now().month, 1);
    _endMonth = DateTime(DateTime.now().year + 1, DateTime.now().month, 1);
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToCurrentMonth();
    });
  }

  void _onScroll() {
    final months = _getMonthsList();
    final currentMonthIndex = months.indexWhere(
      (m) => m.year == DateTime.now().year && m.month == DateTime.now().month,
    );
    final estimatedPosition = currentMonthIndex * 340.0; // Adjusted for padding
    final scrollPosition = _scrollController.position.pixels;
    final shouldShowButton = (scrollPosition - estimatedPosition).abs() > 500;
    if (shouldShowButton != _showScrollToTodayButton) {
      setState(() {
        _showScrollToTodayButton = shouldShowButton;
      });
    }
  }

  void _scrollToCurrentMonth() {
    final months = _getMonthsList();
    final currentMonthIndex = months.indexWhere(
      (m) => m.year == DateTime.now().year && m.month == DateTime.now().month,
    );
    if (currentMonthIndex >= 0 && _scrollController.hasClients) {
      final targetPosition = currentMonthIndex * 340.0; // Adjusted for padding
      _scrollController.animateTo(
        targetPosition,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutQuart,
      );
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _handleDateTap(DateTime date) {
    // ... logic remains same ...
    final provider = Provider.of<TrackerProvider>(context, listen: false);
    final avgPeriodLength = provider.averagePeriodLength;

    setState(() {
      final normalizedDate = DateTime(date.year, date.month, date.day);
      if (_primarySelectedDate != null &&
          _primarySelectedDate!.year == normalizedDate.year &&
          _primarySelectedDate!.month == normalizedDate.month &&
          _primarySelectedDate!.day == normalizedDate.day) {
        _selectedDates.clear();
        _autoSelectedDates.clear();
        _primarySelectedDate = null;
        return;
      }
      if (_autoSelectedDates.contains(normalizedDate)) {
        _autoSelectedDates.remove(normalizedDate);
        return;
      }
      if (_selectedDates.contains(normalizedDate) &&
          _primarySelectedDate != normalizedDate) {
        _selectedDates.remove(normalizedDate);
        return;
      }
      _selectedDates.clear();
      _autoSelectedDates.clear();
      _primarySelectedDate = normalizedDate;
      _selectedDates.add(normalizedDate);
      for (int i = 1; i < avgPeriodLength; i++) {
        _autoSelectedDates.add(normalizedDate.add(Duration(days: i)));
      }
    });
  }

  void _toggleEditMode() {
    setState(() {
      _isEditMode = !_isEditMode;
      if (!_isEditMode) {
        _selectedDates.clear();
        _autoSelectedDates.clear();
        _primarySelectedDate = null;
      }
    });
  }

  void _savePeriodFromSelection() {
    // ... logic remains same ...
    final allDates = {..._selectedDates, ..._autoSelectedDates};
    if (allDates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one date')),
      );
      return;
    }
    final sortedDates = allDates.toList()..sort();
    final startDate = sortedDates.first;
    final endDate = sortedDates.last; // Corrected endDate logic

    // Fix: Ensure endDate is correctly set to the last selected date
    // Previously it might have been picking just one date if multiple were selected?
    // Actually the previous logic was: final startDate = sortedDates.first; final endDate = sortedDates.last;
    // That is correct for a continuous range.

    final provider = Provider.of<TrackerProvider>(context, listen: false);
    provider.addPeriod(Period(startDate: startDate, endDate: endDate));
    setState(() {
      _isEditMode = false;
      _selectedDates.clear();
      _autoSelectedDates.clear();
      _primarySelectedDate = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Period logged! Results updated.'),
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
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          _isEditMode ? 'Select Dates' : 'Calendar',
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        actions: [
          if (_isEditMode)
            TextButton(
              onPressed: () {
                setState(() {
                  _isEditMode = false;
                  _selectedDates.clear();
                  _autoSelectedDates.clear();
                  _primarySelectedDate = null;
                });
              },
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.info_outline_rounded),
            onPressed: () => _showLegendDialog(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              _buildLegend(),
              if (_isEditMode)
                Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: confirmedPeriodColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: confirmedPeriodColor.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.touch_app_rounded,
                        size: 20,
                        color: Color(0xFF424242),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Tap start date to auto-fill. Tap again to adjust.',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[800],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: Consumer<TrackerProvider>(
                  builder: (context, provider, child) {
                    final months = _getMonthsList();
                    return ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.only(
                        bottom: 100,
                      ), // Space for FAB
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
          if (_showScrollToTodayButton && !_isEditMode)
            Positioned(
              bottom: 30,
              left: 0,
              right: 0,
              child: Center(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 300),
                  builder: (context, val, child) =>
                      Transform.scale(scale: val, child: child),
                  child: FloatingActionButton.extended(
                    heroTag: 'scrollToToday',
                    onPressed: _scrollToCurrentMonth,
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF424242),
                    elevation: 4,
                    icon: const Icon(Icons.calendar_today_rounded, size: 18),
                    label: const Text(
                      'Back to Today',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: _isEditMode
          ? FloatingActionButton.extended(
              onPressed: _savePeriodFromSelection,
              backgroundColor: confirmedPeriodColor,
              elevation: 4,
              icon: const Icon(Icons.check_rounded),
              label: Text(
                'Save (${_selectedDates.length + _autoSelectedDates.length} days)',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            )
          : FloatingActionButton.extended(
              onPressed: _toggleEditMode,
              backgroundColor: confirmedPeriodColor,
              elevation: 4,
              icon: const Icon(Icons.edit_calendar_rounded),
              label: const Text(
                'Log Period',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
    );
  }

  Widget _buildMonthCalendar(DateTime month, TrackerProvider provider) {
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final firstDayOfMonth = DateTime(month.year, month.month, 1);
    final startingWeekday = firstDayOfMonth.weekday % 7;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 16),
            child: Text(
              DateFormat('MMMM yyyy').format(month).toUpperCase(),
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: Color(0xFF2D2D2D),
                fontSize: 14,
                letterSpacing: 1.0,
              ),
            ),
          ),
          Row(
            children: ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                .map(
                  (day) => Expanded(
                    child: Center(
                      child: Text(
                        day,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[400],
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1.0,
              crossAxisSpacing: 6,
              mainAxisSpacing: 6,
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
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.withValues(alpha: 0.1)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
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
    return Column(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: isDotted ? Colors.transparent : color,
            shape: BoxShape.circle,
            border: isDotted ? Border.all(color: color, width: 2) : null,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey[500],
            fontWeight: FontWeight.w600,
          ),
        ),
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

    final isManuallySelected = _selectedDates.contains(normalizedDate);
    final isAutoSelected = _autoSelectedDates.contains(normalizedDate);

    final isConfirmed = provider.isConfirmedPeriodDay(date);
    final isPredicted = provider.isPredictedPeriodDay(date);
    final isOvulation = provider.isOvulationDay(date);
    final isFertile = provider.isFertileDay(date);

    if (!_isEditMode) {
      if (isConfirmed) {
        backgroundColor = confirmedPeriodColor;
        textColor = Colors.white;
        isBold = true;
      } else if (isPredicted) {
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
        backgroundColor = fertileColor.withValues(
          alpha: 0.15,
        ); // Lighter for premium feel
        textColor = const Color(0xFF538D56);
      }
    } else {
      if (isConfirmed) {
        backgroundColor = confirmedPeriodColor.withValues(alpha: 0.3);
        textColor = confirmedPeriodColor;
      }

      if (isManuallySelected) {
        backgroundColor = selectedColor;
        textColor = Colors.white;
        isBold = true;
      } else if (isAutoSelected) {
        isDottedBorder = true;
        borderColor = selectedColor;
        textColor = selectedColor;
      }
    }

    return GestureDetector(
      onTap: () {
        if (_isEditMode) {
          _handleDateTap(date);
        } else {
          _showDayInfoDialog(context, date, provider);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color:
              backgroundColor ??
              (isToday
                  ? Colors.grey[100]
                  : Colors.transparent), // Tiny BG for today
          shape: BoxShape.circle,
          border: isDottedBorder
              ? Border.all(color: borderColor ?? Colors.transparent, width: 1.5)
              : null,
        ),
        child: Center(
          child: Text(
            '${date.day}',
            style: TextStyle(
              color: textColor,
              fontWeight: isBold || isToday
                  ? FontWeight.w800
                  : FontWeight.normal,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }

  // ... Rest is helper methods (dialogs) which can be styled if needed ...
  // Keeping _isToday and dialogs simple but ensuring correct imports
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
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          DateFormat('MMMM d, yyyy').format(date),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: statusColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Text(status, style: const TextStyle(fontSize: 16)),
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
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Calendar Key",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
            const SizedBox(height: 24),
            _buildLegendDialogItem(
              'Confirmed Period',
              confirmedPeriodColor,
              'Days you have logged',
              false,
            ),
            const SizedBox(height: 16),
            _buildLegendDialogItem(
              'Predicted Period',
              predictedPeriodColor,
              'Estimated future periods (dotted)',
              true,
            ),
            const SizedBox(height: 16),
            _buildLegendDialogItem(
              'Fertile Window',
              fertileColor,
              'High chance of conception',
              false,
            ),
            const SizedBox(height: 16),
            _buildLegendDialogItem(
              'Ovulation',
              ovulationColor,
              'Peak fertility day',
              false,
            ),
            const SizedBox(height: 24),
          ],
        ),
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
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isDotted ? Colors.transparent : color.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(12),
            border: isDotted ? Border.all(color: color, width: 2) : null,
          ),
          child: Center(
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Text(
                description,
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
