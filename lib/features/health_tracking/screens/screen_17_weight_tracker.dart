import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/health_tracking_mock_data.dart';

class Screen17WeightTracker extends StatefulWidget {
  const Screen17WeightTracker({
    super.key,
    this.onBack,
    this.onNavigationSelected,
    this.onForecastTap,
  });

  final VoidCallback? onBack;
  final ValueChanged<String>? onNavigationSelected;
  final VoidCallback? onForecastTap;

  @override
  State<Screen17WeightTracker> createState() => _Screen17WeightTrackerState();
}

class _Screen17WeightTrackerState extends State<Screen17WeightTracker> {
  static const double _startingWeight = 64.5;
  static const double _goalWeight = 58.0;
  static const double _minimumWeight = 30.0;
  static const double _maximumWeight = 250.0;
  static final DateTime _demoDate = DateTime(2025, 10, 24);
  static const List<String> _availableContexts = <String>[
    'Fasted',
    'Morning',
    'Post Workout',
    'Evening',
  ];

  late List<WeightLogEntry> _entries;
  late DateTime _selectedDate;
  final Set<String> _selectedContexts = <String>{'Fasted'};
  final TextEditingController _noteController = TextEditingController(
    text: 'Post morning workout, fasted',
  );
  double _currentWeight = 61.2;

  @override
  void initState() {
    super.initState();
    _entries = List<WeightLogEntry>.of(
      HealthTrackingMockData.initialWeightEntries,
    );
    _selectedDate = _demoDate;
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  double get _progress {
    return ((_startingWeight - _currentWeight) /
            (_startingWeight - _goalWeight))
        .clamp(0.0, 1.0);
  }

  double get _remainingWeight => (_currentWeight - _goalWeight).clamp(0, 250);

  double get _previousWeight {
    if (_entries.length > 1) return _entries[1].weight;
    return _entries.first.weight;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _changeWeight(double amount) {
    final double nextWeight =
        ((_currentWeight + amount) * 10).roundToDouble() / 10;
    if (nextWeight < _minimumWeight || nextWeight > _maximumWeight) return;
    setState(() => _currentWeight = nextWeight);
  }

  Future<void> _pickDate() async {
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
    );
    if (date != null) {
      setState(() => _selectedDate = date);
    }
  }

  void _saveEntry() {
    final double change = _currentWeight - _previousWeight;
    final String changeLabel = change == 0
        ? '0.0 kg'
        : '${change > 0 ? '+' : ''}${change.toStringAsFixed(1)} kg';
    final String note = _noteController.text.trim();
    final String normalizedNote = note.toLowerCase();
    final String contexts = <String>[
      for (final String selectedContext in _selectedContexts)
        if (!normalizedNote.contains(selectedContext.toLowerCase()))
          selectedContext,
      if (note.isNotEmpty) note,
    ].join(', ');
    final WeightLogEntry entry = WeightLogEntry(
      id: '${_selectedDate.millisecondsSinceEpoch}-${DateTime.now().microsecondsSinceEpoch}',
      weight: _currentWeight,
      date: _selectedDate,
      context: contexts.isEmpty ? 'No context added' : contexts,
      changeLabel: changeLabel,
    );

    setState(() {
      _entries.add(entry);
      _entries.sort(
        (WeightLogEntry a, WeightLogEntry b) => b.date.compareTo(a.date),
      );
    });
    _showMessage('Weight entry saved.');
  }

  String _formatDate(DateTime date) {
    const List<String> months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}';
  }

  String get _dateBadge {
    if (_selectedDate.year == _demoDate.year &&
        _selectedDate.month == _demoDate.month &&
        _selectedDate.day == _demoDate.day) {
      return 'Today, ${_formatDate(_selectedDate)}';
    }
    return _formatDate(_selectedDate);
  }

  void _showSettings() {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Weight goals'),
        content: const Text(
          'Starting weight: 64.5 kg\nTarget weight: 58.0 kg\n'
          'Units: kilograms',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  void _showForecast() {
    final VoidCallback? onForecastTap = widget.onForecastTap;
    if (onForecastTap != null) {
      onForecastTap();
      return;
    }
    showDialog<void>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Weight forecast preview'),
        content: const Text(
          'This is a simulated preview. No AI or prediction service is '
          'connected in this UI-only build.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _exportCsv() async {
    final StringBuffer csv = StringBuffer('Date,Weight (kg),Context\n');
    for (final WeightLogEntry entry in _entries) {
      csv.writeln(
        '${_formatDate(entry.date)},${entry.weight.toStringAsFixed(1)},'
        '"${entry.context.replaceAll('"', '""')}"',
      );
    }
    await showDialog<void>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Export weight history'),
        content: SizedBox(
          width: 360,
          child: SingleChildScrollView(child: SelectableText(csv.toString())),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteEntry(WeightLogEntry entry) async {
    if (entry.isBaseline) return;
    final bool? shouldDelete = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Delete weigh-in?'),
        content: Text(
          'Remove the ${entry.weight.toStringAsFixed(1)} kg entry?',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (shouldDelete == true && mounted) {
      setState(
        () =>
            _entries.removeWhere((WeightLogEntry item) => item.id == entry.id),
      );
      _showMessage('Weight entry deleted.');
    }
  }

  void _requestNavigation(String destination) {
    final ValueChanged<String>? onNavigationSelected =
        widget.onNavigationSelected;
    if (onNavigationSelected == null) {
      _showMessage('Navigation will be connected by the app integrator.');
      return;
    }
    onNavigationSelected(destination);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            _BrandHeader(
              onNotificationTap: () => _showMessage('No new notifications.'),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenMargin,
                  AppSpacing.space8,
                  AppSpacing.screenMargin,
                  AppSpacing.space24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _TrackerTitleRow(
                      onBack:
                          widget.onBack ?? () => Navigator.maybePop(context),
                      onSettings: _showSettings,
                    ),
                    const SizedBox(height: AppSpacing.space16),
                    _WeightOverviewCard(
                      currentWeight: _currentWeight,
                      progress: _progress,
                      remainingWeight: _remainingWeight,
                      recordedDate: _entries.isEmpty
                          ? _formatDate(_selectedDate)
                          : _formatDate(_entries.first.date),
                    ),
                    const SizedBox(height: AppSpacing.space16),
                    _buildEntryCard(),
                    const SizedBox(height: AppSpacing.space16),
                    _ForecastBanner(onTap: _showForecast),
                    const SizedBox(height: AppSpacing.space24),
                    _buildHistoryHeading(),
                    const SizedBox(height: AppSpacing.space8),
                    for (final WeightLogEntry entry in _entries) ...<Widget>[
                      _WeightHistoryTile(
                        entry: entry,
                        dateLabel: _formatDate(entry.date),
                        onDelete: () => _deleteEntry(entry),
                      ),
                      const SizedBox(height: AppSpacing.space8),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _GoalsNavigationBar(onSelected: _requestNavigation),
    );
  }

  Widget _buildEntryCard() {
    final double difference = _currentWeight - _previousWeight;
    final String differenceLabel =
        '${difference > 0 ? '+' : ''}${difference.toStringAsFixed(1)} kg vs previous';

    return Container(
      padding: const EdgeInsets.all(AppSpacing.space16),
      decoration: _weightCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(AppRadius.xs),
                ),
                child: const Icon(
                  Icons.scale,
                  size: 20,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(width: AppSpacing.space8),
              const Expanded(
                child: Text(
                  'Log New Weigh-In',
                  style: AppTextStyles.titleLarge,
                ),
              ),
              TextButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.event, size: 17),
                label: Text(_dateBadge),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space8,
                  ),
                  textStyle: AppTextStyles.labelSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space12),
          Container(
            padding: const EdgeInsets.all(AppSpacing.space8),
            decoration: BoxDecoration(
              color: AppColors.accentAIContainer,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                IconButton.filledTonal(
                  tooltip: 'Decrease weight by 0.1 kg',
                  onPressed: _currentWeight <= _minimumWeight
                      ? null
                      : () => _changeWeight(-0.1),
                  icon: const Icon(Icons.remove),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.surface,
                    foregroundColor: AppColors.textPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    children: <Widget>[
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: <Widget>[
                            Text(
                              _currentWeight.toStringAsFixed(1),
                              style: AppTextStyles.metricDisplay,
                            ),
                            const SizedBox(width: AppSpacing.space4),
                            Text('kg', style: AppTextStyles.titleMedium),
                          ],
                        ),
                      ),
                      Text(
                        differenceLabel,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.labelSmall.copyWith(
                          color: difference <= 0
                              ? AppColors.primaryDark
                              : AppColors.warning,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Increase weight by 0.1 kg',
                  onPressed: _currentWeight >= _maximumWeight
                      ? null
                      : () => _changeWeight(0.1),
                  icon: const Icon(Icons.add),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.surface,
                    foregroundColor: AppColors.textPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.space12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                for (final String label in _availableContexts) ...<Widget>[
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.space8),
                    child: FilterChip(
                      label: Text(label),
                      selected: _selectedContexts.contains(label),
                      showCheckmark: false,
                      labelStyle: AppTextStyles.labelSmall.copyWith(
                        color: _selectedContexts.contains(label)
                            ? AppColors.primaryDark
                            : AppColors.textSecondary,
                      ),
                      backgroundColor: AppColors.surfaceVariant,
                      selectedColor: AppColors.primaryContainer,
                      onSelected: (bool selected) {
                        setState(() {
                          if (selected) {
                            _selectedContexts.add(label);
                          } else {
                            _selectedContexts.remove(label);
                          }
                        });
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
          TextField(
            controller: _noteController,
            decoration: const InputDecoration(
              hintText: 'Add context note (e.g. hydration, workout)...',
              prefixIcon: Icon(Icons.edit_note),
              isDense: true,
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.all(Radius.circular(AppRadius.sm)),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.space12),
          SizedBox(
            height: AppConstants.primaryButtonHeight,
            child: ElevatedButton.icon(
              onPressed: _saveEntry,
              icon: const Icon(Icons.check),
              label: const Text('Save Weight Entry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryDark,
                foregroundColor: AppColors.onPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                elevation: 2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryHeading() {
    return Row(
      children: <Widget>[
        const Expanded(
          child: Text('Log History', style: AppTextStyles.titleLarge),
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.space8,
            vertical: AppSpacing.space4,
          ),
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: AppRadius.pillBorderRadius,
          ),
          child: Text(
            '${_entries.length} entries',
            style: AppTextStyles.labelSmall,
          ),
        ),
        const SizedBox(width: AppSpacing.space8),
        TextButton(
          onPressed: _exportCsv,
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: const Size(48, 40),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: const Text('Export CSV'),
        ),
      ],
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader({required this.onNotificationTap});

  final VoidCallback onNotificationTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenMargin),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.xs),
            child: Image.asset(
              AppConstants.sehatiLogoPath,
              width: 32,
              height: 32,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: AppSpacing.space8),
          const Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text('SEHATI', style: AppTextStyles.titleMedium),
                    SizedBox(width: AppSpacing.space4),
                    Icon(Icons.circle, size: 6, color: AppColors.primary),
                  ],
                ),
                Text(
                  'Vitality & Metabolic Track',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelSmall,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Notifications',
            onPressed: onNotificationTap,
            icon: const Icon(Icons.notifications_none),
          ),
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: AppColors.primaryDark,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person_outline,
              size: 19,
              color: AppColors.onPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _TrackerTitleRow extends StatelessWidget {
  const _TrackerTitleRow({required this.onBack, required this.onSettings});

  final VoidCallback onBack;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        IconButton(
          tooltip: 'Go back',
          onPressed: onBack,
          style: IconButton.styleFrom(
            backgroundColor: AppColors.accentAIContainer,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
          ),
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
        ),
        const SizedBox(width: AppSpacing.space8),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Weight Tracker', style: AppTextStyles.headlineMedium),
              Text(
                'Metabolic trend & body mass progress',
                style: AppTextStyles.bodySmall,
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Weight tracker settings',
          onPressed: onSettings,
          style: IconButton.styleFrom(
            backgroundColor: AppColors.accentAIContainer,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
          ),
          icon: const Icon(Icons.tune),
        ),
      ],
    );
  }
}

class _WeightOverviewCard extends StatelessWidget {
  const _WeightOverviewCard({
    required this.currentWeight,
    required this.progress,
    required this.remainingWeight,
    required this.recordedDate,
  });

  final double currentWeight;
  final double progress;
  final double remainingWeight;
  final String recordedDate;

  @override
  Widget build(BuildContext context) {
    final double lost = _startingWeightValue - currentWeight;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.space20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppColors.surface, Color(0xFFE9FFF6)],
        ),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space8,
                    vertical: AppSpacing.space4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: AppRadius.pillBorderRadius,
                  ),
                  child: const Row(
                    children: <Widget>[
                      Icon(
                        Icons.trending_down,
                        size: 15,
                        color: AppColors.primaryDark,
                      ),
                      SizedBox(width: AppSpacing.space4),
                      Flexible(
                        child: Text(
                          'Steady Pace (0.8 kg/wk)',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.labelSmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.space8),
              Text('Target: Dec 15', style: AppTextStyles.bodySmall),
            ],
          ),
          const SizedBox(height: AppSpacing.space16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'CURRENT WEIGHT',
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.textSecondary,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: <Widget>[
                          Text(
                            currentWeight.toStringAsFixed(1),
                            style: AppTextStyles.metricDisplay,
                          ),
                          const SizedBox(width: AppSpacing.space4),
                          Text('kg', style: AppTextStyles.titleMedium),
                        ],
                      ),
                    ),
                    Text(
                      'Recorded $recordedDate',
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Icon(
                        Icons.verified,
                        size: 19,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: AppSpacing.space4),
                      Text(
                        '${lost >= 0 ? '-' : '+'}${lost.abs().toStringAsFixed(1)} kg',
                        style: AppTextStyles.titleLarge.copyWith(
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '${(progress * 100).round()}% completed',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.primaryDark,
                    ),
                  ),
                  Text(
                    '${remainingWeight.toStringAsFixed(1)} kg remaining',
                    style: AppTextStyles.bodySmall,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space16),
          ClipRRect(
            borderRadius: AppRadius.pillBorderRadius,
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: AppColors.accentAIContainer,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: AppSpacing.space8),
          const Row(
            children: <Widget>[
              Icon(Icons.circle, size: 8, color: AppColors.textMuted),
              SizedBox(width: AppSpacing.space4),
              Expanded(
                child: Text(
                  'Start: 64.5 kg (Oct 01)',
                  style: AppTextStyles.labelSmall,
                ),
              ),
              Icon(Icons.circle, size: 8, color: AppColors.primary),
              SizedBox(width: AppSpacing.space4),
              Text('Goal: 58.0 kg', style: AppTextStyles.labelSmall),
            ],
          ),
          const SizedBox(height: AppSpacing.space12),
          Container(
            padding: const EdgeInsets.all(AppSpacing.space12),
            decoration: BoxDecoration(
              color: AppColors.accentAIContainer.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Row(
              children: <Widget>[
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('24-Day Journey', style: AppTextStyles.labelChip),
                      SizedBox(height: AppSpacing.space4),
                      Text(
                        '4 official weigh-ins completed',
                        style: AppTextStyles.bodySmall,
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 112,
                  height: 36,
                  child: CustomPaint(painter: _JourneyLinePainter()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

const double _startingWeightValue = 64.5;

class _JourneyLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint linePaint = Paint()
      ..color = AppColors.primaryDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    final List<Offset> points = <Offset>[
      Offset(0, size.height * 0.16),
      Offset(size.width * 0.32, size.height * 0.33),
      Offset(size.width * 0.66, size.height * 0.62),
      Offset(size.width, size.height * 0.9),
    ];
    final Path path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    canvas.drawPath(path, linePaint);

    final Paint pointPaint = Paint()..color = AppColors.primaryDark;
    for (final Offset point in points) {
      canvas.drawCircle(point, 3, pointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _JourneyLinePainter oldDelegate) => false;
}

class _ForecastBanner extends StatelessWidget {
  const _ForecastBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.accentAI,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space16),
          child: Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.onPrimary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: const Icon(
                  Icons.auto_graph,
                  color: AppColors.onPrimary,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppSpacing.space12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            'ML Weight Forecast',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: AppTextStyles.headingFontFamily,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.onPrimary,
                            ),
                          ),
                        ),
                        SizedBox(width: AppSpacing.space4),
                        _AiBadge(),
                      ],
                    ),
                    Text(
                      'Predictive trajectory & metabolic velocity',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.space8),
              const Icon(Icons.arrow_forward, color: AppColors.onPrimary),
            ],
          ),
        ),
      ),
    );
  }
}

class _AiBadge extends StatelessWidget {
  const _AiBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space4,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.accentAIContainer,
        borderRadius: AppRadius.pillBorderRadius,
      ),
      child: Text(
        'AI',
        style: AppTextStyles.labelSmall.copyWith(color: AppColors.accentAI),
      ),
    );
  }
}

class _WeightHistoryTile extends StatelessWidget {
  const _WeightHistoryTile({
    required this.entry,
    required this.dateLabel,
    required this.onDelete,
  });

  final WeightLogEntry entry;
  final String dateLabel;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final Color iconBackground = entry.isBaseline
        ? AppColors.secondaryContainer
        : AppColors.primaryContainer;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space12,
        vertical: AppSpacing.space12,
      ),
      decoration: _weightCardDecoration(),
      child: Row(
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(
              entry.isBaseline ? Icons.flag_outlined : Icons.calendar_today,
              size: 20,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(width: AppSpacing.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.space8,
                  runSpacing: AppSpacing.space4,
                  children: <Widget>[
                    Text(
                      '${entry.weight.toStringAsFixed(1)} kg',
                      style: AppTextStyles.titleMedium,
                    ),
                    if (entry.changeLabel != null) ...<Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer,
                          borderRadius: AppRadius.pillBorderRadius,
                        ),
                        child: Text(
                          entry.changeLabel!,
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                    ] else if (entry.isBaseline) ...<Widget>[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: AppRadius.pillBorderRadius,
                        ),
                        child: const Text(
                          'Baseline',
                          style: AppTextStyles.labelSmall,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppSpacing.space4),
                Text(
                  '$dateLabel • ${entry.context}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Entry options',
            onSelected: (String value) {
              if (value == 'delete') onDelete();
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'delete',
                enabled: !entry.isBaseline,
                child: const Text('Delete entry'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GoalsNavigationBar extends StatelessWidget {
  const _GoalsNavigationBar({required this.onSelected});

  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        height: 64,
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.96),
          border: const Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: <Widget>[
            _NavigationItem(
              label: 'Home',
              icon: Icons.home_outlined,
              onTap: () => onSelected('home'),
            ),
            _NavigationItem(
              label: 'Diary',
              icon: Icons.menu_book_outlined,
              onTap: () => onSelected('diary'),
            ),
            _ScanNavigationItem(onTap: () => onSelected('scan-ai')),
            _NavigationItem(
              label: 'Goals',
              icon: Icons.insights,
              selected: true,
              onTap: () => onSelected('goals'),
            ),
            _NavigationItem(
              label: 'Profile',
              icon: Icons.account_circle_outlined,
              onTap: () => onSelected('profile'),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem({
    required this.label,
    required this.icon,
    required this.onTap,
    this.selected = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final Color color = selected
        ? AppColors.primaryDark
        : AppColors.textSecondary;
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        width: 58,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 2),
            Text(label, style: AppTextStyles.labelSmall.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}

class _ScanNavigationItem extends StatelessWidget {
  const _ScanNavigationItem({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        width: 58,
        height: 64,
        child: Stack(
          clipBehavior: Clip.none,
          children: <Widget>[
            Positioned(
              top: -8,
              left: 6,
              child: Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(
                  color: AppColors.accentAI,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.camera_alt_outlined,
                  color: AppColors.onPrimary,
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Text(
                'Scan AI',
                textAlign: TextAlign.center,
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.accentAI,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

BoxDecoration _weightCardDecoration() {
  return BoxDecoration(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(AppRadius.lg),
    border: Border.all(color: AppColors.border),
    boxShadow: <BoxShadow>[
      BoxShadow(
        color: AppColors.textPrimary.withValues(alpha: 0.035),
        blurRadius: 8,
        offset: const Offset(0, 2),
      ),
    ],
  );
}
