import 'package:flutter/material.dart';

class DarkScaffold extends StatelessWidget {
  const DarkScaffold({
    required this.title,
    required this.child,
    this.actions,
    this.leading,
    super.key,
  });

  final String title;
  final Widget child;
  final List<Widget>? actions;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: leading,
        actions: actions,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    );
  }
}
