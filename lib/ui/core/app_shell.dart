import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class ShellDestination {
  const ShellDestination({required this.path, required this.label, required this.icon});

  final String path;
  final String label;
  final IconData icon;
}

class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.location,
    required this.destinations,
    required this.onSignOut,
    required this.child,
  });

  final String location;
  final List<ShellDestination> destinations;
  final VoidCallback onSignOut;
  final Widget child;

  int get _index {
    final index = destinations.indexWhere((item) => location.startsWith(item.path));
    return index < 0 ? 0 : index;
  }

  void _go(BuildContext context, int index) {
    context.go(destinations[index].path);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 840;
        final rail = NavigationRail(
          extended: constraints.maxWidth >= 1100,
          selectedIndex: _index,
          onDestinationSelected: (index) => _go(context, index),
          labelType: constraints.maxWidth >= 1100 ? NavigationRailLabelType.none : NavigationRailLabelType.all,
          destinations: [
            for (final item in destinations)
              NavigationRailDestination(icon: Icon(item.icon), label: Text(item.label)),
          ],
          trailing: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: IconButton(tooltip: 'Log out', onPressed: onSignOut, icon: const Icon(Icons.logout)),
          ),
        );
        final page = AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: KeyedSubtree(key: ValueKey(location), child: child),
        );
        if (wide) {
          return Scaffold(
            body: Row(
              children: [
                rail,
                const VerticalDivider(width: 1),
                Expanded(
                  child: Column(
                    children: [
                      _Bar(showMenu: false),
                      Expanded(child: page),
                    ],
                  ),
                ),
              ],
            ),
          );
        }
        return Scaffold(
          appBar: _Bar(showMenu: true).bar(context),
          drawer: NavigationDrawer(
            selectedIndex: _index,
            onDestinationSelected: (index) {
              Navigator.pop(context);
              _go(context, index);
            },
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(28, 24, 16, 8),
                child: Text('18SEE', style: theme.textTheme.titleLarge),
              ),
              for (final item in destinations)
                NavigationDrawerDestination(icon: Icon(item.icon), label: Text(item.label)),
              Padding(
                padding: const EdgeInsets.all(16),
                child: OutlinedButton(onPressed: onSignOut, child: const Text('Log out')),
              ),
            ],
          ),
          body: page,
        );
      },
    );
  }
}

class _Bar extends StatelessWidget implements PreferredSizeWidget {
  const _Bar({required this.showMenu});

  final bool showMenu;

  AppBar bar(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: showMenu,
      title: Row(
        children: [
          Image.asset('assets/brand/iitr_logo.png', height: 32),
          const SizedBox(width: 12),
          const Text('18SEE'),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => bar(context);
}
