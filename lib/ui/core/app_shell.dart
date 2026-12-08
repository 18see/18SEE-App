import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';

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
    this.showAccount = false,
  });

  final String location;
  final List<ShellDestination> destinations;
  final VoidCallback onSignOut;
  final Widget child;
  final bool showAccount;

  int get _index {
    var best = -1;
    var length = -1;
    for (var i = 0; i < destinations.length; i++) {
      final path = destinations[i].path;
      final matches = location == path || location.startsWith('$path/');
      if (matches && path.length > length) {
        length = path.length;
        best = i;
      }
    }
    return best < 0 ? 0 : best;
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
            child: IconButton(
              tooltip: AppLocalizations.of(context).logOut,
              onPressed: onSignOut,
              icon: const Icon(Icons.logout),
            ),
          ),
        );
        // `child` is the shell Navigator, and go_router keeps one GlobalKey on
        // it for the life of the route. A keyed switcher would mount that key
        // twice while the previous location animates out.
        if (wide) {
          return Scaffold(
            body: Row(
              children: [
                rail,
                const VerticalDivider(width: 1),
                Expanded(
                  child: Column(
                    children: [
                      _Bar(showMenu: false, showAccount: showAccount),
                      Expanded(child: child),
                    ],
                  ),
                ),
              ],
            ),
          );
        }
        return Scaffold(
          appBar: _Bar(showMenu: true, showAccount: showAccount).bar(context),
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
                child: OutlinedButton(onPressed: onSignOut, child: Text(AppLocalizations.of(context).logOut)),
              ),
            ],
          ),
          body: child,
        );
      },
    );
  }
}

class _Bar extends StatelessWidget implements PreferredSizeWidget {
  const _Bar({required this.showMenu, required this.showAccount});

  final bool showMenu;
  final bool showAccount;

  AppBar bar(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final barColor = scheme.primary;
    final onBar = scheme.onPrimary;
    return AppBar(
      automaticallyImplyLeading: showMenu,
      title: Row(
        children: [
          Image.asset('assets/brand/iitr_logo.png', height: 32),
          const SizedBox(width: 12),
          const Text('18SEE'),
        ],
      ),
      actions: [
        if (showAccount)
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Material(
              color: barColor,
              shape: StadiumBorder(
                side: BorderSide(color: Colors.black.withValues(alpha: 0.35)),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: const Key('account-pill'),
                onTap: () => context.go('/account'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.qr_code_2, size: 18, color: onBar),
                      const SizedBox(width: 6),
                      Text(
                        l10n.accountPill,
                        style: TextStyle(
                          color: onBar,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => bar(context);
}
