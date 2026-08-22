import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../app_colors.dart';
import '../../controllers/theme_controller.dart';

class AnimatedPopupFromCorner {
  final BuildContext context;
  final Widget title;
  final Widget body;
  final Widget action;

  AnimatedPopupFromCorner({
    required this.context,
    required this.title,
    required this.body,
    required this.action,
  });

  void show() {
    final overlay = Overlay.of(context);

    late OverlayEntry overlayEntry;

    overlayEntry = OverlayEntry(
      builder:
          (context) => _PopupOverlay(
            title: title,
            body: body,
            action: action,
            onDismiss: () => overlayEntry.remove(),
          ),
    );

    overlay.insert(overlayEntry);
  }
}

class _PopupOverlay extends StatefulWidget {
  final Widget title;
  final Widget body;
  final Widget action;
  final VoidCallback onDismiss;

  const _PopupOverlay({
    required this.title,
    required this.body,
    required this.action,
    required this.onDismiss,
  });

  @override
  State<_PopupOverlay> createState() => _PopupOverlayState();
}

class _PopupOverlayState extends State<_PopupOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _positionAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    final curve = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );

    _positionAnimation = Tween<Offset>(
      begin: const Offset(1.0, 1.0), // Bottom-right corner
      end: Offset.zero, // Center
    ).animate(curve);

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(curve);

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(curve);

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isDark = ThemeController.to.isDarkMode;

      return FadeTransition(
        opacity: _opacityAnimation,
        child: Material(
          color: Colors.black45,
          child: Center(
            child: SlideTransition(
              position: _positionAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Container(
                  width: 320,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.getCardColor(isDark),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.getShadow(isDark),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      widget.title,
                      const SizedBox(height: 16),
                      widget.body,
                      const SizedBox(height: 24),
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: widget.onDismiss,
                          child: widget.action,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}

Future<void> showAnimatedPopupFromCorner({
  required BuildContext context,
  required Widget title,
  required Widget body,
  required Widget action,
  bool barrierDismissible = true,
}) {
  return showDialog(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierColor: Colors.black45,
    builder: (_) => _PopupDialogOverlay(
      title: title,
      body: body,
      action: action,
    ),
  );
}

class _PopupDialogOverlay extends StatefulWidget {
  final Widget title;
  final Widget body;
  final Widget action;

  const _PopupDialogOverlay({
    required this.title,
    required this.body,
    required this.action,
  });

  @override
  State<_PopupDialogOverlay> createState() => _PopupDialogOverlayState();
}

class _PopupDialogOverlayState extends State<_PopupDialogOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _positionAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    final curve = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );

    _positionAnimation = Tween<Offset>(
      begin: const Offset(1.0, 1.0), // From bottom-right
      end: Offset.zero,             // To center
    ).animate(curve);

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(curve);
    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(curve);

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeController.to.isDarkMode;

    return FadeTransition(
      opacity: _opacityAnimation,
      child: Center(
        child: SlideTransition(
          position: _positionAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Material(
              color: Colors.transparent,
              child: Container(
                width: 320,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.getCardColor(isDark),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.getShadow(isDark),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    widget.title,
                    const SizedBox(height: 16),
                    widget.body,
                    const SizedBox(height: 24),
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: () => Navigator.of(context).pop(),
                        child: widget.action,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
