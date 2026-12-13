import 'package:flutter/material.dart';

/// Common page chrome for tool screens (keeps back button + title consistent).
class ToolScaffold extends StatelessWidget {
  const ToolScaffold({super.key, required this.title, required this.body, this.actions});

  final String title;
  final Widget body;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title), actions: actions),
        body: SafeArea(child: body),
      );
}
