import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/tracker_provider.dart';
import 'package:intl/intl.dart';

class DashboardView extends StatelessWidget {
  final VoidCallback? onLogPeriodPressed;

  const DashboardView({super.key, this.onLogPeriodPressed});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TrackerProvider>(context);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 600;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context),
                  const SizedBox(height: 40),
                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              _buildCycleVisualizer(context, provider),
                              const SizedBox(height: 40),
                              _buildLogPeriodButton(context),
                            ],
                          ),
                        ),
                        const SizedBox(width: 40),
                        Expanded(
                          child: Column(
                            children: [
                              _buildInfoCards(context, provider),
                              const SizedBox(height: 24),
                              _buildStatsSection(context, provider),
                            ],
                          ),
                        ),
                      ],
                    )
                  else ...[
                    Center(child: _buildCycleVisualizer(context, provider)),
                    const SizedBox(height: 40),
                    _buildLogPeriodButton(context),
                    const SizedBox(height: 24),
                    _buildInfoCards(context, provider),
                    const SizedBox(height: 24),
                    _buildStatsSection(context, provider),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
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
        ],
      ),
    );
  }

  Widget _buildCycleVisualizer(BuildContext context, TrackerProvider provider) {
    final daysUntil = provider.daysUntilNextPeriod;
    final isOnPeriod = provider.isOnPeriod;
    final currentDay = provider.currentPeriodDay;

    // Animate the progress value
    final targetProgress = isOnPeriod
        ? currentDay / provider.averagePeriodLength
        : 1 - (daysUntil / provider.averageCycleLength).clamp(0.0, 1.0);

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) {
        return Transform.scale(
          scale: scale,
          child: Container(
            width: 280,
            height: 280,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Theme.of(
                    context,
                  ).colorScheme.primary.withValues(alpha: 0.15),
                  blurRadius: 30,
                  spreadRadius: 10,
                ),
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.8),
                  blurRadius: 20,
                  spreadRadius: -5,
                  offset: const Offset(-5, -5),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 240,
                  height: 240,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: targetProgress),
                    duration: const Duration(milliseconds: 1000),
                    curve: Curves.easeInOut,
                    builder: (context, value, _) {
                      return CircularProgressIndicator(
                        value: value.clamp(0.0, 1.0), // Ensure valid range
                        strokeWidth: 12,
                        backgroundColor: Colors.grey[100],
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isOnPeriod
                              ? const Color(0xFFE8A0BF)
                              : const Color(0xFFBA94D1),
                        ),
                        strokeCap: StrokeCap.round,
                      );
                    },
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isOnPeriod
                          ? 'Period'
                          : (daysUntil <= 0 ? 'Late' : 'Days'),
                      style: Theme.of(
                        context,
                      ).textTheme.titleLarge?.copyWith(color: Colors.grey[600]),
                    ),
                    const SizedBox(height: 4),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder:
                          (Widget child, Animation<double> animation) {
                            return ScaleTransition(
                              scale: animation,
                              child: child,
                            );
                          },
                      child: Text(
                        isOnPeriod ? 'Day $currentDay' : '${daysUntil.abs()}',
                        key: ValueKey('${isOnPeriod}_${currentDay}_$daysUntil'),
                        style: Theme.of(context).textTheme.displayLarge
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF424242),
                            ),
                      ),
                    ),
                    if (!isOnPeriod)
                      Text(
                        daysUntil <= 0 ? 'days late' : 'until period',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLogPeriodButton(BuildContext context) {
    return Center(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        child: ElevatedButton.icon(
          onPressed:
              onLogPeriodPressed ?? () => _showSmartPeriodDialog(context),
          icon: const Icon(Icons.add),
          label: const Text('Log Period'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFE8A0BF),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
            elevation: 4,
            shadowColor: const Color(0xFFE8A0BF).withValues(alpha: 0.4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
        ),
      ),
    );
  }

  void _showSmartPeriodDialog(BuildContext context) {
    // Original logic or placeholder if navigation handles it usually.
    // Since navigation callback is preferred, keeping this simple.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Use the Calendar to log periods.")),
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
          0,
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
          1,
        ),
      ],
    );
  }

  Widget _buildStatsSection(BuildContext context, TrackerProvider provider) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 15,
              offset: const Offset(0, 8),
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
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  context,
                  '${provider.averageCycleLength}',
                  'Cycle Length',
                ),
                Container(width: 1, height: 40, color: Colors.grey[200]),
                _buildStatItem(
                  context,
                  '${provider.averagePeriodLength}',
                  'Period Length',
                ),
                Container(width: 1, height: 40, color: Colors.grey[200]),
                _buildStatItem(
                  context,
                  '${provider.history.length}',
                  'Periods Logged',
                ),
              ],
            ),
          ],
        ),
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
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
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
    int index,
  ) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 600 + (index * 200)),
      curve: Curves.easeOutQuad,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(20 * (1 - value), 0),
            child: child,
          ),
        );
      },
      child: Container(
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
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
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
      ),
    );
  }
}
