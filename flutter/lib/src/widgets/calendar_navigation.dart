import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoButton;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class CalendarNavigation extends StatelessWidget {
  const CalendarNavigation({
    super.key,
    required this.month,
    required this.pages,
    required this.style,
  });

  final DateTime month;
  final PageController? Function() pages;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final platform = Theme.of(context).platform;
    Widget chevron(IconData icon, String label, VoidCallback tap) {
      final child = Icon(icon, color: style.color, semanticLabel: label);
      const padding = EdgeInsets.all(12);
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child:
            !kIsWeb &&
                (platform == TargetPlatform.iOS ||
                    platform == TargetPlatform.macOS)
            ? CupertinoButton(onPressed: tap, padding: padding, child: child)
            : InkWell(
                onTap: tap,
                borderRadius: BorderRadius.circular(100),
                child: Padding(padding: padding, child: child),
              ),
      );
    }

    const duration = Duration(milliseconds: 300);
    const curve = Curves.easeOut;
    return Row(
      children: [
        chevron(
          Icons.arrow_left,
          '이전 달',
          () => pages()?.previousPage(duration: duration, curve: curve),
        ),
        Expanded(
          child: Text(
            DateFormat.yMMMM('ko_KR').format(month),
            textAlign: TextAlign.center,
            style: style,
          ),
        ),
        chevron(
          Icons.arrow_right,
          '다음 달',
          () => pages()?.nextPage(duration: duration, curve: curve),
        ),
      ],
    );
  }
}
