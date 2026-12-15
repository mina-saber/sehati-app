import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/supabase/supabase_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/sehati_bottom_nav_bar.dart';
import '../../../shared/repositories/auth_repository.dart';
import '../../../shared/repositories/health_progress_repository.dart';
import '../data/health_tracking_mock_data.dart';

part '../widgets/weight_tracker_widgets.dart';
part '../widgets/weight_tracker_history_widgets.dart';
part '../widgets/weight_tracker_entry_widgets.dart';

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
  static const double _minimumWeight = 30.0;
  static const double _maximumWeight = 250.0;
  static final DateTime _demoDate = DateTime(2025, 10, 24);
  static const List<String> _availableContexts = <String>[
    'Fasted',
    'Morning',
    'Post Workout',
    'Evening',
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late List<WeightLogEntry> _entries;
  late DateTime _selectedDate;
  final Set<String> _selectedContexts = <String>{'Fasted'};
  final TextEditingController _noteController = TextEditingController(
    text: 'Morning check-in',
  );
  double _startingWeight = 64.5;
  double _goalWeight = 58.0;
  double _currentWeight = 61.2;
  late bool _isInitialLoading;

  @override
  void initState() {
    super.initState();
    _entries = List<WeightLogEntry>.of(
      HealthTrackingMockData.initialWeightEntries,
    );
    _selectedDate = SupabaseService.isInitialized ? DateTime.now() : _demoDate;
    _isInitialLoading =
        SupabaseService.isInitialized && AuthRepository.currentUser != null;
    _loadLiveWeightHistory();
  }

  Future<void> _loadLiveWeightHistory() async {
    if (!SupabaseService.isInitialized || AuthRepository.currentUser == null) {
      if (_isInitialLoading && mounted) {
        setState(() => _isInitialLoading = false);
      }
      return;
    }
    try {
      final WeightHistorySnapshot snapshot =
          await HealthProgressRepository.fetchWeightHistory();
      if (!mounted) return;
      setState(() {
        _startingWeight = snapshot.startingWeightKg;
        _goalWeight = snapshot.goalWeightKg;
        _currentWeight = snapshot.currentWeightKg;
        _entries = List<WeightLogEntry>.of(snapshot.entries);
        _isInitialLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isInitialLoading = false);
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  double get _progress {
    final double total = (_startingWeight - _goalWeight).abs();
    if (total < 0.1) return 0.0;
    return ((_startingWeight - _currentWeight).abs() / total).clamp(0.0, 1.0);
  }

  double get _remainingWeight => (_currentWeight - _goalWeight).abs();

  double get _previousWeight {
    if (_entries.isEmpty) return _currentWeight;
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

  void _toggleContext(String label) {
    setState(() {
      if (!_selectedContexts.add(label)) {
        _selectedContexts.remove(label);
      }
    });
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

  Future<void> _saveEntry() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    final double change = _currentWeight - _previousWeight;
    final String changeLabel = change == 0
        ? '0.0 kg'
        : '${change > 0 ? '+' : ''}${change.toStringAsFixed(1)} kg';
    final String note = _noteController.text.trim();
    final String normalizedNote = note.toLowerCase();
    final List<String> tags = <String>[
      for (final String selectedContext in _selectedContexts)
        if (!normalizedNote.contains(selectedContext.toLowerCase()))
          selectedContext,
    ];

    try {
      final WeightLogEntry entry = await HealthProgressRepository.logWeight(
        weightKg: _currentWeight,
        date: _selectedDate,
        contextTags: tags,
        note: note,
        changeLabel: changeLabel,
      );
      if (!mounted) return;
      setState(() {
        _entries.add(entry);
        _entries.sort(
          (WeightLogEntry a, WeightLogEntry b) => b.date.compareTo(a.date),
        );
      });
      _showMessage('Weight entry saved.');
    } catch (error) {
      if (!mounted) return;
      _showMessage(AuthRepository.friendlyErrorMessage(error));
    }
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
    final DateTime reference =
        SupabaseService.isInitialized ? DateTime.now() : _demoDate;
    if (_selectedDate.year == reference.year &&
        _selectedDate.month == reference.month &&
        _selectedDate.day == reference.day) {
      return 'Today, ${_formatDate(_selectedDate)}';
    }
    return _formatDate(_selectedDate);
  }

  void _showSettings() {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(context.tr('Weight goals', 'أهداف الوزن')),
        content: Text(
          context.tr(
            'Starting weight: ${_startingWeight.toStringAsFixed(1)} kg\n'
            'Target weight: ${_goalWeight.toStringAsFixed(1)} kg\n'
            'Units: kilograms',
            'وزن البداية: ${_startingWeight.toStringAsFixed(1)} كجم\n'
            'الوزن المستهدف: ${_goalWeight.toStringAsFixed(1)} كجم\n'
            'الوحدة: كيلوجرام',
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.tr('Done', 'تم')),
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
        title: Text(context.tr('Export weight history', 'تصدير سجل الوزن')),
        content: SizedBox(
          width: 360,
          child: SingleChildScrollView(child: SelectableText(csv.toString())),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.tr('Close', 'إغلاق')),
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
        title: Text(context.tr('Delete weigh-in?', 'حذف قياس الوزن؟')),
        content: Text(
          context.tr(
            'Remove the ${entry.weight.toStringAsFixed(1)} kg entry?',
            'هل تريد حذف قياس ${entry.weight.toStringAsFixed(1)} كجم؟',
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.tr('Cancel', 'إلغاء')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.tr('Delete', 'حذف')),
          ),
        ],
      ),
    );
    if (shouldDelete == true && mounted) {
      setState(
        () =>
            _entries.removeWhere((WeightLogEntry item) => item.id == entry.id),
      );
      if (SupabaseService.isInitialized && AuthRepository.currentUser != null) {
        try {
          await HealthProgressRepository.deleteWeightEntry(entry.id);
        } catch (error) {
          if (mounted) {
            _showMessage(AuthRepository.friendlyErrorMessage(error));
          }
          return;
        }
      }
      if (!mounted) return;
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
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            _BrandHeader(
              onNotificationTap: () => _showMessage('No new notifications.'),
            ),
            Expanded(
              child: _isInitialLoading
                  ? const Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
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
                    _WeightEntryCard(
                      formKey: _formKey,
                      currentWeight: _currentWeight,
                      difference: _currentWeight - _previousWeight,
                      dateLabel: _dateBadge,
                      availableContexts: _availableContexts,
                      selectedContexts: _selectedContexts,
                      noteController: _noteController,
                      canDecrease: _currentWeight > _minimumWeight,
                      canIncrease: _currentWeight < _maximumWeight,
                      onWeightChange: _changeWeight,
                      onContextToggle: _toggleContext,
                      onPickDate: _pickDate,
                      onSave: _saveEntry,
                    ),
                    const SizedBox(height: AppSpacing.space16),
                    _ForecastBanner(onTap: _showForecast),
                    const SizedBox(height: AppSpacing.space24),
                    _WeightHistoryHeading(
                      entryCount: _entries.length,
                      onExport: _exportCsv,
                    ),
                    const SizedBox(height: AppSpacing.space8),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _entries.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.space8),
                      itemBuilder: (BuildContext context, int index) {
                        final WeightLogEntry entry = _entries[index];
                        return _WeightHistoryTile(
                          entry: entry,
                          dateLabel: _formatDate(entry.date),
                          onDelete: () => _deleteEntry(entry),
                        );
                      },
                    ),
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
}
