import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../data/notification_center.dart';
import '../../l10n/app_localizations.dart';

class ShellDestination {
  const ShellDestination({required this.path, required this.label, required this.icon});

  final String path;
  final String label;
  final IconData icon;
}

class AppShell extends StatefulWidget {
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

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  NotificationCenter? _notifications;
  String? _lastBannerId;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = Provider.of<NotificationCenter?>(context, listen: false);
    if (next != _notifications) {
      _notifications?.removeListener(_onNotificationUpdate);
      _notifications = next;
      _notifications?.addListener(_onNotificationUpdate);
    }
  }

  void _onNotificationUpdate() {
    final banner = _notifications?.latestBanner;
    if (banner == null || banner.id == _lastBannerId || !mounted) return;
    _lastBannerId = banner.id;
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('${banner.title} — ${banner.body}', maxLines: 2, overflow: TextOverflow.ellipsis),
        duration: const Duration(seconds: 6),
        action: SnackBarAction(
          label: 'View',
          onPressed: () {
            _notifications?.markRead(banner.id);
            _notifications?.clearBanner();
            if (mounted) context.go(banner.route);
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _notifications?.removeListener(_onNotificationUpdate);
    super.dispose();
  }

  int get _index {
    var best = -1;
    var length = -1;
    for (var i = 0; i < widget.destinations.length; i++) {
      final path = widget.destinations[i].path;
      final matches = widget.location == path || widget.location.startsWith('$path/');
      if (matches && path.length > length) {
        length = path.length;
        best = i;
      }
    }
    return best < 0 ? 0 : best;
  }

  void _go(BuildContext context, int index) {
    context.go(widget.destinations[index].path);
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
            for (final item in widget.destinations)
              NavigationRailDestination(icon: Icon(item.icon), label: Text(item.label)),
          ],
          trailing: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: IconButton(
              tooltip: AppLocalizations.of(context).logOut,
              onPressed: widget.onSignOut,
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
                      _Bar(showMenu: false, showAccount: widget.showAccount),
                      Expanded(child: widget.child),
                    ],
                  ),
                ),
              ],
            ),
          );
        }
        return Scaffold(
          appBar: _Bar(showMenu: true, showAccount: widget.showAccount).bar(context),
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
              for (final item in widget.destinations)
                NavigationDrawerDestination(icon: Icon(item.icon), label: Text(item.label)),
              Padding(
                padding: const EdgeInsets.all(16),
                child: OutlinedButton(onPressed: widget.onSignOut, child: Text(AppLocalizations.of(context).logOut)),
              ),
            ],
          ),
          body: widget.child,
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
    final notifications = Provider.of<NotificationCenter?>(context, listen: false);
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
        if (notifications != null) _NotificationBell(center: notifications),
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

class _NotificationBell extends StatelessWidget {
  const _NotificationBell({required this.center});

  final NotificationCenter center;

  void _openSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => _NotificationsSheet(
        center: center,
        onNavigate: (route) {
          Navigator.of(context).pop();
          context.go(route);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: center,
      builder: (context, _) {
        final unread = center.unreadCount;
        return IconButton(
          key: const Key('notifications-bell'),
          tooltip: 'Notifications',
          onPressed: () => _openSheet(context),
          icon: Badge(
            isLabelVisible: unread > 0,
            label: Text('$unread'),
            child: const Icon(Icons.notifications_outlined),
          ),
        );
      },
    );
  }
}

class _NotificationsSheet extends StatelessWidget {
  const _NotificationsSheet({required this.center, required this.onNavigate});

  final NotificationCenter center;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final format = DateFormat('h:mm a');

    return ListenableBuilder(
      listenable: center,
      builder: (context, _) {
        final alerts = center.alerts;
        return ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.7),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: Text('Notifications', style: theme.textTheme.titleLarge)),
                    if (center.unreadCount > 0)
                      TextButton(
                        onPressed: center.markAllRead,
                        child: const Text('Mark all read'),
                      ),
                  ],
                ),
                if (center.canRequestWebPermission) ...[
                  const SizedBox(height: 8),
                  Card(
                    color: scheme.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Icon(Icons.notifications_active_outlined, color: scheme.onPrimaryContainer),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Get alerts for new announcements and upcoming starred talks.',
                              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onPrimaryContainer),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            onPressed: center.requestBrowserPermission,
                            child: const Text('Enable'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                if (alerts.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    child: Text(
                      'No alerts yet. Star sessions in Programme to get 15-minute reminders, and new announcements will appear here.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: alerts.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final alert = alerts[index];
                        final icon = alert.kind == AppAlertKind.announcement
                            ? Icons.campaign_outlined
                            : Icons.star_outline;
                        return Card(
                          color: alert.read ? null : scheme.secondaryContainer.withValues(alpha: 0.45),
                          child: ListTile(
                            leading: Icon(icon, color: scheme.primary),
                            title: Text(alert.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                            subtitle: Text('${alert.body} · ${format.format(alert.createdAt)}'),
                            onTap: () {
                              center.markRead(alert.id);
                              onNavigate(alert.route);
                            },
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
