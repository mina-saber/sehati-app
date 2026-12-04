import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../data/health_tracking_mock_data.dart';

part '../widgets/healthy_alternatives_widgets.dart';
part '../widgets/healthy_alternative_cards.dart';

class Screen16HealthyAlternatives extends StatefulWidget {
  const Screen16HealthyAlternatives({
    super.key,
    this.onBack,
    this.onProfileTap,
    this.onLogDiary,
  });

  final VoidCallback? onBack;
  final VoidCallback? onProfileTap;
  final ValueChanged<FoodAlternative>? onLogDiary;

  @override
  State<Screen16HealthyAlternatives> createState() =>
      _Screen16HealthyAlternativesState();
}

class _Screen16HealthyAlternativesState
    extends State<Screen16HealthyAlternatives> {
  int? _selectedAlternative;

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _selectAlternative(int index) {
    setState(() => _selectedAlternative = index);
    _showMessage(
      'Selected: ${HealthTrackingMockData.foodAlternatives[index].title}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<FoodAlternative> alternatives =
        HealthTrackingMockData.foodAlternatives;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            _HealthyAlternativesHeader(
              onBack: widget.onBack,
              onProfileTap: widget.onProfileTap,
              onMoreTap: () => showModalBottomSheet<void>(
                context: context,
                builder: (BuildContext context) => SafeArea(
                  child: ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: const Text('Nutrition values are sample data'),
                    onTap: () => Navigator.pop(context),
                  ),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenMargin,
                  AppSpacing.space16,
                  AppSpacing.screenMargin,
                  AppSpacing.space32,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const _GoalBanner(),
                    const SizedBox(height: AppSpacing.space16),
                    const _CurrentMealCard(),
                    const SizedBox(height: AppSpacing.space24),
                    const _AlternativesHeading(),
                    const SizedBox(height: AppSpacing.space12),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: alternatives.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.space16),
                      itemBuilder: (BuildContext context, int index) {
                        final FoodAlternative item = alternatives[index];
                        if (index == 0) {
                          return _FeaturedAlternativeCard(
                            alternative: item,
                            isSelected: _selectedAlternative == index,
                            onSelect: () => _selectAlternative(index),
                            onLogDiary: () {
                              widget.onLogDiary?.call(item);
                              _showMessage(
                                'Logged ${item.title} to today’s diary (+${item.protein}g protein).',
                              );
                            },
                          );
                        }
                        return _CompactAlternativeCard(
                          alternative: item,
                          isSelected: _selectedAlternative == index,
                          onSelect: () => _selectAlternative(index),
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.space24),
                    const _SimulationDisclaimer(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
