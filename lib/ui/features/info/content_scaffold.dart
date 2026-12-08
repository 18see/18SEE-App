import 'package:material_ui/material_ui.dart';

import '../../core/page_body.dart';
import '../../../l10n/app_localizations.dart';

class ContentViewModel<T> extends ChangeNotifier {
  ContentViewModel(this.loadItems, {this.readCache, this.writeCache});

  final Future<List<T>> Function() loadItems;

  /// Last successful read, shown immediately. [load] still asks the database
  /// and replaces this when the rows have changed.
  final Future<List<T>> Function()? readCache;
  final Future<void> Function(List<T> items)? writeCache;
  List<T> items = [];
  bool loading = true;
  String? error;

  Future<void> load() async {
    if (items.isEmpty && readCache != null) {
      final cached = await readCache!();
      if (cached.isNotEmpty) {
        items = cached;
        notifyListeners();
      }
    }
    loading = items.isEmpty;
    error = null;
    notifyListeners();
    try {
      final fresh = await loadItems();
      items = fresh;
      error = null;
      await writeCache?.call(fresh);
    } catch (_) {
      if (items.isEmpty) error = 'load_failed';
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}

class RefreshBody extends StatelessWidget {
  const RefreshBody({
    super.key,
    required this.loading,
    required this.error,
    required this.empty,
    required this.emptyText,
    required this.onRefresh,
    required this.child,
  });

  final bool loading;
  final String? error;
  final bool empty;
  final String emptyText;
  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (loading) return const Center(child: CircularProgressIndicator());
    if (error != null) return Center(child: Text(l10n.couldNotLoad));
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: PageBody(
        child: empty
            ? ListView(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(emptyText, textAlign: TextAlign.center),
                  ),
                ],
              )
            : child,
      ),
    );
  }
}
