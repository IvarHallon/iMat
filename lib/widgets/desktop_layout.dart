import 'package:flutter/material.dart';

class DesktopLayout extends StatelessWidget {
  final Widget child;

  const DesktopLayout({
    super.key,
    required this.child,
  });

  static const double contentWidth = 1280;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: contentWidth,
        child: child,
      ),
    );
  }
}