import 'package:flutter_test/flutter_test.dart';
import 'package:xygomobile/main.dart';

void main() {
  test('应用入口可构造', () {
    expect(const XygoApp(), isNotNull);
  });
}
