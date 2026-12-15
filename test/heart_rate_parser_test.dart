import 'package:flutter_test/flutter_test.dart';
import 'package:sehati_app/domain/models/heart_rate_parser.dart';

void main() {
  group('HeartRateParser.parse', () {
    test('parses an unsigned 8-bit heart-rate value', () {
      expect(HeartRateParser.parse(<int>[0x00, 72]), 72);
    });

    test('parses a little-endian 16-bit heart-rate value', () {
      expect(HeartRateParser.parse(<int>[0x01, 0x34, 0x01]), 308);
    });

    test('returns null when the payload is too short', () {
      expect(HeartRateParser.parse(<int>[]), isNull);
      expect(HeartRateParser.parse(<int>[0x00]), isNull);
      expect(HeartRateParser.parse(<int>[0x01, 0x34]), isNull);
    });

    test('ignores flags other than the 16-bit value flag', () {
      expect(HeartRateParser.parse(<int>[0x08, 64]), 64);
    });
  });
}
