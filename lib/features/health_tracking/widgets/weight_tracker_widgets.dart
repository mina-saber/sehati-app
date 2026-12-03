part of '../screens/screen_17_weight_tracker.dart';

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
