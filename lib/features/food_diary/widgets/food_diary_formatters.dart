/// Formatting helpers for numbers and nutrition macros in `food_diary`.
abstract final class FoodDiaryFormatters {
  /// Formats an integer with US thousands commas (e.g. `1750` -> `1,750`).
  static String formatCommaInt(int value) {
    final bool isNegative = value < 0;
    final String digits = value.abs().toString();
    final StringBuffer buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      final int remaining = digits.length - i;
      buffer.write(digits[i]);
      if (remaining > 1 && remaining % 3 == 1) {
        buffer.write(',');
      }
    }
    return isNegative ? '-$buffer' : buffer.toString();
  }

  /// Formats macro gram quantities cleanly (`42.0` -> `42`, `0.4` -> `0.4`).
  static String formatMacro(double value) {
    if ((value - value.roundToDouble()).abs() < 0.05) {
      return value.round().toString();
    }
    return value.toStringAsFixed(1);
  }
}
