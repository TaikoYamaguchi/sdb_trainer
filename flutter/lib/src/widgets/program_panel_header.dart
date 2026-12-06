import 'package:expandable/expandable.dart';
import 'package:material_ui/material_ui.dart';

class ProgramPanelHeader extends StatelessWidget {
  const ProgramPanelHeader({
    super.key,
    required this.controller,
    required this.child,
  });

  final ExpandableController controller;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: controller.toggle,
      borderRadius: BorderRadius.zero,
      child: Row(
        children: [
          Expanded(child: child),
          Padding(
            padding: const EdgeInsets.all(8),
            child: ValueListenableBuilder<bool>(
              valueListenable: controller,
              builder: (context, expanded, icon) => AnimatedRotation(
                turns: expanded ? -.5 : 0,
                duration: const Duration(milliseconds: 300),
                child: icon,
              ),
              child: Icon(
                Icons.expand_more,
                size: 24,
                color: Theme.of(context).primaryColorLight,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
