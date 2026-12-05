import 'package:flutter/widgets.dart';

/// Owns a [ChangeNotifier] for the lifetime of a route.
class OwnedNotifier<T extends ChangeNotifier> extends StatefulWidget {
  const OwnedNotifier({super.key, required this.create, required this.builder});

  final T Function() create;
  final Widget Function(BuildContext context, T value) builder;

  @override
  State<OwnedNotifier<T>> createState() => _OwnedNotifierState<T>();
}

class _OwnedNotifierState<T extends ChangeNotifier> extends State<OwnedNotifier<T>> {
  late final T value = widget.create();

  @override
  void dispose() {
    value.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, value);
}
