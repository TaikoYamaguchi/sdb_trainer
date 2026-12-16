import 'package:flutter/foundation.dart' show debugPrintSynchronously;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

class CustomMotion extends StatefulWidget {
  final Function onOpen;
  final Function onClose;
  final Widget motionWidget;

  const CustomMotion(
      {super.key,
      required this.onOpen,
      required this.onClose,
      required this.motionWidget});

  @override
  CustomMotionState createState() => _CustomMotionState._();
}

typedef CustomMotionState = _CustomMotionState;

class _CustomMotionState extends State<CustomMotion> {
  _CustomMotionState._();

  dynamic controller;
  dynamic myListener;
  bool isClosed = true;

  void animationListener() {
    if ((controller.ratio == 0.8) && !isClosed) {
      isClosed = true;
      widget.onClose();
    }

    if ((controller.ratio == controller.startActionPaneExtentRatio) &&
        isClosed) {
      isClosed = false;
      widget.onOpen();
      controller.close(duration: const Duration(milliseconds: 3));
    }
  }

  @override
  void dispose() {
    controller.animation.removeListener(myListener);
    super.dispose();
  }

  @override
  void deactivate() {
    debugPrintSynchronously('deactivate');
    controller.animation.removeListener(myListener);
    super.deactivate();
  }

  @override
  Widget build(BuildContext context) {
    controller = Slidable.of(context);
    myListener = animationListener;

    controller.animation.addListener(myListener);

    return widget.motionWidget;
  }
}
