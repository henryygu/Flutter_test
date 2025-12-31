import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/tracker_provider.dart';
import '../models/mct_models.dart';
import 'package:intl/intl.dart';

class DashboardView extends StatelessWidget {
  final VoidCallback? onLogPeriodPressed;

  const DashboardView({super.key, this.onLogPeriodPressed});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TrackerProvider>(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello!',
                style: Theme.of(
                  context,
                ).textTheme.headlineSmall?.copyWith(color: Colors.grey[600]),
              ),
              const SizedBox(height: 8),
              Text(
                'Your Cycle Today',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF424242),
                ),
              ),
              const SizedBox(height: 40),
              Center(child: _buildCycleVisualizer(context, provider)),
              const SizedBox(height: 40),
              _buildLogPeriodButton(context),
              const SizedBox(height: 24),
              _buildInfoCards(context, provider),
              const SizedBox(height: 24),
              _buildStatsSection(context, provider),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCycleVisualizer(BuildContext context, TrackerProvider provider) {
    final daysUntil = provider.daysUntilNextPeriod;
    final isOnPeriod = provider.isOnPeriod;
    final currentDay = provider.currentPeriodDay;

    return Container(
      width: 280,
      height: 280,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
            blurRadius: 30,
            spreadRadius: 10,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 240,
            height: 240,
            child: CircularProgressIndicator(
              value: isOnPeriod
                  ? currentDay / provider.averagePeriodLength
                  : 1 - (daysUntil / provider.averageCycleLength).clamp(0, 1),
              strokeWidth: 12,
              backgroundColor: Colors.grey[100],
              valueColor: AlwaysStoppedAnimation<Color>(
                isOnPeriod ? const Color(0xFFE8A0BF) : const Color(0xFFBA94D1),
              ),
              strokeCap: StrokeCap.round,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isOnPeriod ? 'Period' : (daysUntil <= 0 ? 'Late' : 'Days'),
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(color: Colors.grey[600]),
              ),
              Text(
                isOnPeriod ? 'Day $currentDay' : '${daysUntil.abs()}',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF424242),
                ),
              ),
              if (!isOnPeriod)
                Text(
                  daysUntil <= 0 ? 'days late' : 'until period',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLogPeriodButton(BuildContext context) {
    return Center(
      child: ElevatedButton.icon(
        onPressed: onLogPeriodPressed ?? () => _showSmartPeriodDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Log Period'),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFE8A0BF),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
      ),
    );
  }

  void _showSmartPeriodDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const SmartPeriodSelector(),
    );
  }

  Widget _buildInfoCards(BuildContext context, TrackerProvider provider) {
    final nextPeriod = provider.nextPredictedPeriod;
    final fertileWindows = provider.fertileWindows;
    DateTime? nextOvulation;
    if (fertileWindows.isNotEmpty) {
      nextOvulation = fertileWindows.first.end;
    }

    return Column(
      children: [
        _buildSmallCard(
          context,
          'Next Period',
          DateFormat('MMM d').format(nextPeriod),
          Icons.calendar_today,
          const Color(0xFFE8A0BF),
        ),
        const SizedBox(height: 16),
        _buildSmallCard(
          context,
          'Next Ovulation',
          nextOvulation != null
              ? DateFormat('MMM d').format(nextOvulation)
              : 'Log more data',
          Icons.wb_sunny_outlined,
          const Color(0xFFBA94D1),
        ),
      ],
    );
  }

  Widget _buildStatsSection(BuildContext context, TrackerProvider provider) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your Averages',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: const Color(0xFF424242),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                context,
                '${provider.averageCycleLength}',
                'Cycle Length',
              ),
              _buildStatItem(
                context,
                '${provider.averagePeriodLength}',
                'Period Length',
              ),
              _buildStatItem(
                context,
                '${provider.history.length}',
                'Periods Logged',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: const Color(0xFFE8A0BF),
          ),
        ),
        Text(
          label,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildSmallCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
              ),
              Text(
                value,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF424242),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SmartPeriodSelector extends StatefulWidget {
  const SmartPeriodSelector({super.key});

  @override
  State<SmartPeriodSelector> createState() => _SmartPeriodSelectorState();
}

class _SmartPeriodSelectorState extends State<SmartPeriodSelector> {
  late DateTime _startDate;
  late DateTime _endDate;
  late int _averagePeriodLength;

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<TrackerProvider>(context, listen: false);
    _averagePeriodLength = provider.averagePeriodLength;
    _startDate = DateTime.now();
    _endDate = _startDate.add(Duration(days: _averagePeriodLength - 1));
  }

  void _updateDates(DateTime newStart) {
    setState(() {
      _startDate = newStart;
      _endDate = newStart.add(Duration(days: _averagePeriodLength - 1));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Log Your Period',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: const Color(0xFF424242),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Adjust the dates if needed',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
          ),
          const SizedBox(height: 24),
          _buildDateSelector(context, 'Start Date', _startDate, (date) {
            _updateDates(date);
          }),
          const SizedBox(height: 16),
          _buildDateSelector(context, 'End Date', _endDate, (date) {
            setState(() {
              _endDate = date;
            });
          }),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFE8A0BF).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: Color(0xFFE8A0BF)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Duration: ${_endDate.difference(_startDate).inDays + 1} days',
                    style: const TextStyle(color: Color(0xFF424242)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                final provider = Provider.of<TrackerProvider>(
                  context,
                  listen: false,
                );
                provider.addPeriod(
                  Period(startDate: _startDate, endDate: _endDate),
                );
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Period logged! Predictions updated.'),
                    backgroundColor: Color(0xFFE8A0BF),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE8A0BF),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Save Period', style: TextStyle(fontSize: 16)),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildDateSelector(
    BuildContext context,
    String label,
    DateTime date,
    Function(DateTime) onChanged,
  ) {
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: DateTime.now().subtract(const Duration(days: 365)),
          lastDate: DateTime.now().add(const Duration(days: 30)),
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: const ColorScheme.light(
                  primary: Color(0xFFE8A0BF),
                ),
              ),
              child: child!,
            );
          },
        );
        if (picked != null) {
          onChanged(picked);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('EEEE, MMM d, yyyy').format(date),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF424242),
                  ),
                ),
              ],
            ),
            const Icon(Icons.calendar_today, color: Color(0xFFE8A0BF)),
          ],
        ),
      ),
    );
  }
}
