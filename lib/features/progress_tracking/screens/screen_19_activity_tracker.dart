import 'package:flutter/material.dart';

import '../data/progress_mock_data.dart';
import '../widgets/burn_summary_card.dart';
import '../widgets/log_workout_sheet.dart';
import '../widgets/pt_colors.dart';
import '../widgets/quick_activity_log.dart';
import '../widgets/weekly_rhythm_card.dart';
import '../widgets/workout_tile.dart';

/// Screen 19 – Activity Tracker.
///
/// Navigation is exposed through callbacks only.
class Screen19ActivityTracker extends StatefulWidget {
  const Screen19ActivityTracker({
    super.key,
    this.onBack,
    this.onProfileTap,
    this.title = 'Activity Tracker',
  });

  final VoidCallback? onBack;
  final VoidCallback? onProfileTap;
  final String title;

  @override
  State<Screen19ActivityTracker> createState() =>
      _Screen19ActivityTrackerState();
}

class _Screen19ActivityTrackerState extends State<Screen19ActivityTracker> {
  late final List<WorkoutEntry> _workouts = List.of(mockTodayWorkouts);
  int _activeMinutes = mockBaseActiveMinutes;
  int _steps = mockBaseSteps;
  String _syncLabel = '12m ago';

  int get _burned => _workouts.fold(0, (sum, w) => sum + w.kcal);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PtColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _appBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _syncBanner(),
                    const SizedBox(height: 16),
                    BurnSummaryCard(
                      burned: _burned,
                      goal: mockBurnGoal,
                      activeMinutes: _activeMinutes,
                      steps: _steps,
                    ),
                    const SizedBox(height: 22),
                    QuickActivityLog(onPresetTap: (p) => _openSheet(preset: p)),
                    const SizedBox(height: 14),
                    const WeeklyRhythmCard(),
                    const SizedBox(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Today's Completed Workouts",
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w500,
                            color: PtColors.ink,
                          ),
                        ),
                        Text(
                          '${_workouts.length} ${_workouts.length == 1 ? 'item' : 'items'}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: PtColors.body,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (_workouts.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 28),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: PtColors.cardShadow,
                        ),
                        child: const Center(
                          child: Text(
                            'No workouts logged yet today',
                            style: TextStyle(color: PtColors.body),
                          ),
                        ),
                      ),
                    for (final w in _workouts)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Dismissible(
                          key: ValueKey(w.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 22),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFDAD6),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.delete_outline,
                              color: Color(0xFFBA1A1A),
                            ),
                          ),
                          onDismissed: (_) => _removeWorkout(w),
                          child: WorkoutTile(entry: w),
                        ),
                      ),
                    const SizedBox(height: 14),
                    Material(
                      color: PtColors.primary,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: () => _openSheet(),
                        child: const SizedBox(
                          height: 52,
                          width: double.infinity,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_circle_outline,
                                size: 20,
                                color: Colors.white,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Log Custom Workout',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ───────────────────────── sections ─────────────────────────

  Widget _appBar() {
    return SizedBox(
      height: 64,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          children: [
            IconButton(
              onPressed: widget.onBack ?? () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back, color: PtColors.ink),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                widget.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  color: PtColors.ink,
                ),
              ),
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: PtColors.ink),
              color: Colors.white,
              onSelected: (v) {
                if (v == 'sync') {
                  setState(() => _syncLabel = 'just now');
                  _toast('Synced with Apple Health & Google Connect');
                } else if (v == 'reset') {
                  setState(() {
                    _workouts
                      ..clear()
                      ..addAll(mockTodayWorkouts);
                    _activeMinutes = mockBaseActiveMinutes;
                    _steps = mockBaseSteps;
                  });
                  _toast('Today reset to defaults');
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'sync', child: Text('Sync now')),
                PopupMenuItem(value: 'reset', child: Text('Reset today')),
              ],
            ),
            GestureDetector(
              onTap: widget.onProfileTap,
              child: Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: PtColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person, size: 19, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _syncBanner() {
    return Container(
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: PtColors.lavenderSoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            height: 28,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    color: PtColors.mint,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.health_and_safety_outlined,
                    size: 16,
                    color: Color(0xFF0B3D2E),
                  ),
                ),
                Positioned(
                  top: -1,
                  right: -1,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: const BoxDecoration(
                      color: PtColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Apple Health & Google Connect synced',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12.5, color: PtColors.ink),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            _syncLabel,
            style: const TextStyle(fontSize: 12.5, color: PtColors.body),
          ),
        ],
      ),
    );
  }

  // ───────────────────────── interactions ─────────────────────────

  Future<void> _openSheet({ActivityPreset? preset}) async {
    final entry = await showModalBottomSheet<WorkoutEntry>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LogWorkoutSheet(preset: preset),
    );
    if (entry == null || !mounted) return;
    setState(() {
      _workouts.insert(0, entry);
      _activeMinutes += entry.minutes;
      _steps += entry.steps;
    });
    _toast('${entry.title} logged • ${entry.kcal} kcal');
  }

  void _removeWorkout(WorkoutEntry w) {
    final index = _workouts.indexWhere((e) => e.id == w.id);
    if (index < 0) return;
    setState(() {
      _workouts.removeAt(index);
      _activeMinutes = (_activeMinutes - w.minutes).clamp(0, 100000).toInt();
      _steps = (_steps - w.steps).clamp(0, 1000000).toInt();
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: PtColors.ink,
          content: Text('${w.title} removed'),
          action: SnackBarAction(
            label: 'Undo',
            textColor: PtColors.mint,
            onPressed: () {
              setState(() {
                _workouts.insert(index.clamp(0, _workouts.length).toInt(), w);
                _activeMinutes += w.minutes;
                _steps += w.steps;
              });
            },
          ),
        ),
      );
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: PtColors.primary,
          content: Text(msg),
        ),
      );
  }
}
