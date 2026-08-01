import 'package:flutter/material.dart';
import 'package:green_warrior_app/app/theme/app_spacing.dart';

class AppContentFrame extends StatelessWidget {
  const AppContentFrame({
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.maxWidth = 720,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
