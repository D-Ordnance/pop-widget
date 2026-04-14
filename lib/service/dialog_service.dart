import 'dart:async';

import 'package:flutter/material.dart';

enum TopDialogType { success, error, info }

class DialogService {
  static void showTopDialog({
    required String message,
    required BuildContext context,
    TopDialogType topDialogType = TopDialogType.info,
    Duration duration = const Duration(milliseconds: 3000),
  }) {
    final overlay = Overlay.of(context);
    late OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => _TopViewWidget(
        message: message,
        topDialogType: topDialogType,
        onDismiss: () => entry.remove(),
      ),
    );
    overlay.insert(entry);

    Timer(duration, () {
      if (entry.mounted) {
        entry.remove();
      }
    });
  }
}

class _TopViewWidget extends StatefulWidget {
  final String message;
  final TopDialogType topDialogType;
  final VoidCallback onDismiss;
  const _TopViewWidget({
    required this.message,
    required this.topDialogType,
    required this.onDismiss,
  });

  @override
  State<_TopViewWidget> createState() => __TopViewWidgetState();
}

class __TopViewWidgetState extends State<_TopViewWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 200),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -10),
      end: Offset(0, 0),
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _controller.forward();
  }

  Color _getColor() {
    switch (widget.topDialogType) {
      case TopDialogType.success:
        return Colors.green;
      case TopDialogType.error:
        return Colors.red;
      case TopDialogType.info:
        return Colors.blue;
    }
  }

  IconData _getIcon() {
    switch (widget.topDialogType) {
      case TopDialogType.success:
        return Icons.check_circle;
      case TopDialogType.error:
        return Icons.error;
      case TopDialogType.info:
        return Icons.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 10,
      left: 20,
      right: 20,
      child: SlideTransition(
        position: _slideAnimation,
        child: Material(
          color: Colors.transparent,
          child: GestureDetector(
            onVerticalDragUpdate: (details) {
              if (details.delta.dy < 0) {
                _controller.reverse();
                // widget.onDismiss();
              }
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _getColor(),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8)],
              ),
              child: Row(
                children: [
                  Icon(_getIcon(), color: Colors.white),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.message,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
