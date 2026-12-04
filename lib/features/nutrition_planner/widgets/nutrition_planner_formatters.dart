/// Shared numeric formatting helpers for Nutrition Planner widgets and screens.
abstract final class NutritionPlannerFormatters {
  /// Formats an integer with thousands separators (e.g. `1750` -> `1,750`).
  static String formatNumber(int value) {
    final String sign = value < 0 ? '-' : '';
    final String digits = value.abs().toString();
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final int remaining = digits.length - i;
      if (i > 0 && remaining % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(digits[i]);
    }
    return '$sign${buffer.toString()}';
  }

  /// Formats water volume in liters without trailing zero when exact tenth
  /// (e.g. `1.80` -> `1.8L`, `2.05` -> `2.05L`).
  static String formatLiters(double liters) {
    final String fixed = liters.toStringAsFixed(2);
    return fixed.endsWith('0') ? '${liters.toStringAsFixed(1)}L' : '${fixed}L';
  }
}
