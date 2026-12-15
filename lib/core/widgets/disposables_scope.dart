import 'package:flutter/material.dart';

/// Disposes transient [ChangeNotifier] instances (such as [TextEditingController]s
/// created for a modal bottom sheet or dialog) only when the route's widget
/// tree is permanently unmounted after exit animations complete.
class DisposablesScope extends StatefulWidget {
  const DisposablesScope({
    required this.disposables,
    required this.child,
    super.key,
  });

  final List<ChangeNotifier> disposables;
  final Widget child;

  @override
  State<DisposablesScope> createState() => _DisposablesScopeState();
}

class _DisposablesScopeState extends State<DisposablesScope> {
  @override
  void dispose() {
    for (final ChangeNotifier disposable in widget.disposables) {
      disposable.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
