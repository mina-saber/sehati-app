import 'package:flutter/material.dart';

import '../data/progress_mock_data.dart';
import '../widgets/pt_app_header.dart';
import '../widgets/pt_bottom_nav.dart';
import '../widgets/pt_colors.dart';
import '../widgets/pt_metric_card.dart';
import '../widgets/weight_chart.dart';

/// Screen 18 – Weight Trajectory / Progress & Prediction.
///
/// Navigation is exposed through callbacks only; the Navigation owner wires
/// them later.
class Screen18ProgressAndPrediction extends StatefulWidget {
  const Screen18ProgressAndPrediction({
    super.key,
    this.onNotificationsTap,
    this.onProfileTap,
    this.onBottomNavTap,
    this.onWeightTrackerTap,
    this.onActivityTrackerTap,
    this.onMealPlannerTap,
    this.onHealthyAlternativesTap,
    this.showBottomNav = true,
  });

  final VoidCallback? onNotificationsTap;
  final VoidCallback? onProfileTap;

  /// Index: 0 Home, 1 Diary, 2 Scan AI, 3 Goals, 4 Profile.
  final ValueChanged<int>? onBottomNavTap;
  final VoidCallback? onWeightTrackerTap;
  final VoidCallback? onActivityTrackerTap;
  final VoidCallback? onMealPlannerTap;
  final VoidCallback? onHealthyAlternativesTap;

  /// Set to false if the app shell already provides the bottom bar.
  final bool showBottomNav;

  @override
  State<Screen18ProgressAndPrediction> createState() =>
      _Screen18ProgressAndPredictionState();
}

class _Screen18ProgressAndPredictionState
    extends State<Screen18ProgressAndPrediction> {
  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  int _rangeIndex = 1; // 3M
  int _deficit = mockWeightSummary.defaultDeficit;

  double get _velocity => _deficit * 0.0012; // 400 kcal/d -> 0.48 kg/week

  int get _weeks {
    final remaining = mockWeightSummary.current - mockWeightSummary.target;
    return (remaining / _velocity).ceil();
  }

  DateTime get _goalDate =>
      mockWeightSummary.baseDate.add(Duration(days: _weeks * 7));

  String get _shortDate => '${_months[_goalDate.month - 1]} ${_goalDate.day}';
  String get _longDate => '$_shortDate, ${_goalDate.year}';

  String get _velocityStatus {
    if (_velocity < 0.25) return 'Slow';
    if (_velocity > 0.9) return 'Aggressive';
    return 'Optimal';
  }

  @override
  Widget build(BuildContext context) {
    final summary = mockWeightSummary;
    final range = mockWeightRanges[_rangeIndex];

    return Scaffold(
      backgroundColor: PtColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            PtAppHeader(
              onNotificationsTap: widget.onNotificationsTap,
              onProfileTap: widget.onProfileTap,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _titleRow(),
                    const SizedBox(height: 16),
                    _rangeSelector(),
                    const SizedBox(height: 16),
                    WeightChartCard(
                      data: range,
                      currentWeight: summary.current,
                      targetWeight: summary.target,
                      deficit: _deficit,
                      endDateLabel: _shortDate,
                    ),
                    const SizedBox(height: 16),
                    PtMetricCard(
                      icon: Icons.speed,
                      iconBg: PtColors.mint,
                      title: 'Weight Velocity',
                      value: Text.rich(TextSpan(children: [
                        TextSpan(
                          text: '-${_velocity.toStringAsFixed(2)} kg',
                          style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w600,
                              color: PtColors.ink),
                        ),
                        const TextSpan(
                          text: ' / week',
                          style:
                              TextStyle(fontSize: 13, color: PtColors.body),
                        ),
                      ])),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: PtColors.mintChip,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.check_circle_outline,
                                size: 14, color: PtColors.ink),
                            const SizedBox(width: 5),
                            Text(_velocityStatus,
                                style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: PtColors.ink)),
                          ],
                        ),
                      ),
                    ),
                    PtMetricCard(
                      icon: Icons.fact_check_outlined,
                      iconBg: PtColors.teal,
                      title: 'Calorie Adherence',
                      value: Text.rich(TextSpan(children: [
                        TextSpan(
                          text: '${summary.adherencePercent}%',
                          style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
                              color: PtColors.ink),
                        ),
                        const TextSpan(
                          text: ' on-target',
                          style:
                              TextStyle(fontSize: 13, color: PtColors.body),
                        ),
                      ])),
                      trailing: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text('Last 21 Days',
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: PtColors.primary)),
                          const SizedBox(height: 6),
                          Container(
                            width: 62,
                            height: 5,
                            decoration: BoxDecoration(
                              color: PtColors.primary,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ],
                      ),
                    ),
                    PtMetricCard(
                      icon: Icons.flag_outlined,
                      iconBg: PtColors.lavender,
                      title: 'Goal Arrival',
                      value: Text.rich(TextSpan(children: [
                        TextSpan(
                          text: '$_weeks Weeks',
                          style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w600,
                              color: PtColors.ink),
                        ),
                        const TextSpan(
                          text: ' remaining',
                          style:
                              TextStyle(fontSize: 13, color: PtColors.body),
                        ),
                      ])),
                      trailing: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(_longDate,
                              style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: PtColors.indigo)),
                          const SizedBox(height: 2),
                          Text('${summary.target.toStringAsFixed(1)} kg Goal',
                              style: const TextStyle(
                                  fontSize: 12, color: PtColors.body)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    _noticeCard(),
                    const SizedBox(height: 22),
                    _primaryButton(),
                    const SizedBox(height: 10),
                    _exportButton(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: widget.showBottomNav
          ? PtBottomNav(currentIndex: 3, onTap: widget.onBottomNavTap)
          : null,
    );
  }

  // ───────────────────────── sections ─────────────────────────

  Widget _titleRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'METABOLIC INTELLIGENCE',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6,
                  color: PtColors.primary,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Weight Trajectory',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.w600,
                  color: PtColors.ink,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: PtColors.mintChip,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.circle, size: 8, color: PtColors.ink),
              SizedBox(width: 7),
              Text('Active Sync',
                  style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: PtColors.primary)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _rangeSelector() {
    return Container(
      height: 40,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: PtColors.lavenderSoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          for (var i = 0; i < mockWeightRanges.length; i++)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _rangeIndex = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == _rangeIndex ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: i == _rangeIndex
                        ? const [
                            BoxShadow(
                              color: Color(0x14191B24),
                              blurRadius: 6,
                              offset: Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Text(
                    mockWeightRanges[i].label,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight:
                          i == _rangeIndex ? FontWeight.w600 : FontWeight.w500,
                      color:
                          i == _rangeIndex ? PtColors.primary : PtColors.ink,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _noticeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: PtColors.infoBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
                color: PtColors.indigo, shape: BoxShape.circle),
            child: const Icon(Icons.psychology_outlined,
                size: 18, color: Colors.white),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('AI Bio-Prediction Notice',
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: PtColors.ink)),
                SizedBox(height: 4),
                Text(
                  'Projections are dynamic estimations calibrated against your '
                  'logged caloric deficit and basal metabolic rate. Daily '
                  'hydration and sodium can introduce benign water weight '
                  'variations.',
                  style: TextStyle(
                      fontSize: 13, height: 1.5, color: PtColors.body),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _primaryButton() {
    return Material(
      color: PtColors.primary,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: _openDeficitSheet,
        child: const SizedBox(
          height: 48,
          width: double.infinity,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.tune, size: 19, color: Colors.white),
              SizedBox(width: 10),
              Text('Adjust Daily Deficit Target',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _exportButton() {
    return Material(
      color: PtColors.lavenderSoft,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: _openExportDialog,
        child: const SizedBox(
          height: 46,
          width: double.infinity,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.ios_share, size: 18, color: PtColors.ink),
              SizedBox(width: 10),
              Text('Export Health Report',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: PtColors.ink)),
            ],
          ),
        ),
      ),
    );
  }

  // ───────────────────────── interactions ─────────────────────────

  Future<void> _openDeficitSheet() async {
    var temp = _deficit.toDouble();
    final result = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheet) {
            final v = temp * 0.0012;
            return Padding(
              padding: EdgeInsets.fromLTRB(
                  20, 14, 20, 20 + MediaQuery.of(ctx).viewInsets.bottom),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: PtColors.grid,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text('Daily Deficit Target',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: PtColors.ink)),
                  const SizedBox(height: 4),
                  Text(
                    'Estimated loss ≈ ${v.toStringAsFixed(2)} kg / week',
                    style: const TextStyle(fontSize: 13, color: PtColors.body),
                  ),
                  const SizedBox(height: 18),
                  Center(
                    child: Text('−${temp.round()} kcal / day',
                        style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: PtColors.primary)),
                  ),
                  Slider(
                    value: temp,
                    min: 200,
                    max: 800,
                    divisions: 12,
                    activeColor: PtColors.primary,
                    inactiveColor: PtColors.lavender,
                    label: '${temp.round()}',
                    onChanged: (x) => setSheet(() => temp = x),
                  ),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('200', style: TextStyle(color: PtColors.muted)),
                      Text('800', style: TextStyle(color: PtColors.muted)),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Material(
                    color: PtColors.primary,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => Navigator.of(ctx).pop(temp.round()),
                      child: const SizedBox(
                        height: 48,
                        width: double.infinity,
                        child: Center(
                          child: Text('Apply Target',
                              style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    if (result != null && mounted) {
      setState(() => _deficit = result);
    }
  }

  Future<void> _openExportDialog() async {
    var format = 'PDF';
    final chosen = await showDialog<String>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialog) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              title: const Text('Export Health Report',
                  style:
                      TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final f in const ['PDF', 'CSV'])
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: Text(f),
                      leading: Icon(
                        format == f
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        color: PtColors.primary,
                      ),
                      onTap: () => setDialog(() => format = f),
                    ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Cancel',
                      style: TextStyle(color: PtColors.muted)),
                ),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(format),
                  child: const Text('Export',
                      style: TextStyle(
                          color: PtColors.primary,
                          fontWeight: FontWeight.w600)),
                ),
              ],
            );
          },
        );
      },
    );
    if (chosen != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: PtColors.primary,
          content: Text('Health report exported as $chosen'),
        ),
      );
    }
  }
}
