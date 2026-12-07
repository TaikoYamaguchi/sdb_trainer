import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Colors, MaterialStateProperty;

void main() {
  test('fixed alpha, SVG source-in filters, matrix scaling and button states match', () {
    for (final color in [Colors.grey, const Color(0xfff2f3f5)]) {
      for (final opacity in [0.0, 0.1, 0.3, 0.5, 0.618, 0.7, 0.9, 1.0]) {
        expect(color.withAlpha((255 * opacity).round()), color.withOpacity(opacity));
      }
      expect(SvgPicture.asset('icon.svg', color: color).colorFilter,
          SvgPicture.asset('icon.svg', colorFilter: ColorFilter.mode(color, BlendMode.srcIn)).colorFilter);
      expect(WidgetStateProperty.all(color).resolve({WidgetState.pressed}),
          MaterialStateProperty.all(color).resolve({WidgetState.pressed}));
    }
    expect((Matrix4.identity()..scale(1.4, 1.4, 1.0)).storage,
        (Matrix4.identity()..scaleByDouble(1.4, 1.4, 1.0, 1.0)).storage);
  });
}
