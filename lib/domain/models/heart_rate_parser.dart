abstract final class HeartRateParser {
  static int? parse(List<int> value) {
    if (value.length < 2) return null;

    final bool uses16BitValue = (value[0] & 0x01) != 0;
    if (uses16BitValue) {
      if (value.length < 3) return null;
      return value[1] | (value[2] << 8);
    }

    return value[1];
  }
}
