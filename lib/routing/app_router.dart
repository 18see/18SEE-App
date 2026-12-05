import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/auth_repository.dart';
import '../data/conference_repository.dart';
import '../ui/core/app_shell.dart';
import '../ui/core/owned_notifier.dart';
import '../ui/core/session_controller.dart';
import '../ui/features/account/view_models/account_view_model.dart';
import '../ui/features/account/views/account_view.dart';
import '../ui/features/admin_announcements/view_models/admin_announcements_view_model.dart';
import '../ui/features/admin_announcements/views/admin_announcements_view.dart';
import '../ui/features/announcements/view_models/announcements_view_model.dart';
import '../ui/features/announcements/views/announcements_view.dart';
import '../ui/features/auth/view_models/login_view_model.dart';
import '../ui/features/auth/views/login_view.dart';
import '../ui/features/contact/view_models/contact_view_model.dart';
import '../ui/features/contact/views/contact_view.dart';
import '../ui/features/inbox/view_models/inbox_view_model.dart';
import '../ui/features/inbox/views/inbox_view.dart';
import '../ui/features/organisers/view_models/organisers_view_model.dart';
import '../ui/features/organisers/views/organisers_view.dart';
import '../ui/features/scan/view_models/scan_view_model.dart';
import '../ui/features/scan/views/scan_view.dart';

class AppDependencies {
  AppDependencies({required this.auth, required this.conference});

  final AuthRepository auth;
  final ConferenceRepository conference;
}

GoRouter buildRouter(SessionController session) {
  return GoRouter(
    initialLocation: '/login',
    refreshListenable: session,
    redirect: (context, state) {
      final location = state.uri.path;
      final signedIn = session.isSignedIn;
      if (!signedIn) return location == '/login' ? null : '/login';
      if (location == '/login') return session.isAdmin ? '/admin/scan' : '/announcements';
      if (session.isAdmin && !location.startsWith('/admin')) return '/admin/scan';
      if (!session.isAdmin && location.startsWith('/admin')) return '/announcements';
      if (location == '/admin/organisers' && !session.canManageAdmins) return '/admin/scan';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => OwnedNotifier(
          create: () {
            final auth = context.read<AppDependencies>().auth;
            return LoginViewModel(
              signInWithCode: auth.signInWithParticipantCode,
              signInOrganiser: auth.signInOrganiser,
            );
          },
          builder: (context, model) => LoginView(viewModel: model),
        ),
      ),
      ShellRoute(
        builder: (context, state, child) {
          final admin = session.isAdmin;
          final destinations = admin
              ? [
                  const ShellDestination(path: '/admin/scan', label: 'Scan', icon: Icons.qr_code_scanner),
                  const ShellDestination(path: '/admin/announcements', label: 'Announcements', icon: Icons.campaign_outlined),
                  const ShellDestination(path: '/admin/messages', label: 'Messages', icon: Icons.mail_outline),
                  if (session.canManageAdmins)
                    const ShellDestination(path: '/admin/organisers', label: 'Organisers', icon: Icons.group_outlined),
                ]
              : const [
                  ShellDestination(path: '/announcements', label: 'Announcements', icon: Icons.campaign_outlined),
                  ShellDestination(path: '/contact', label: 'Contact', icon: Icons.forum_outlined),
                  ShellDestination(path: '/account', label: 'My account', icon: Icons.badge_outlined),
                ];
          return AppShell(
            location: state.uri.path,
            destinations: destinations,
            onSignOut: () => context.read<AppDependencies>().auth.signOut(),
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: '/announcements',
            builder: (context, state) => OwnedNotifier(
              create: () => AnnouncementsViewModel(
                context.read<AppDependencies>().conference,
                includeUnpublished: false,
              ),
              builder: (context, model) => AnnouncementsView(viewModel: model),
            ),
          ),
          GoRoute(
            path: '/contact',
            builder: (context, state) => OwnedNotifier(
              create: () => ContactViewModel(
                context.read<AppDependencies>().conference,
                registrationId: session.registrationId,
              ),
              builder: (context, model) => ContactView(viewModel: model),
            ),
          ),
          GoRoute(
            path: '/account',
            builder: (context, state) => OwnedNotifier(
              create: () => AccountViewModel(
                repository: context.read<AppDependencies>().conference,
                auth: context.read<AppDependencies>().auth,
                registrationId: session.registrationId,
              ),
              builder: (context, model) => AccountView(viewModel: model),
            ),
          ),
          GoRoute(
            path: '/admin/scan',
            builder: (context, state) => OwnedNotifier(
              create: () => ScanViewModel(
                repository: context.read<AppDependencies>().conference,
                organiserId: session.userId,
              ),
              builder: (context, model) => ScanView(viewModel: model, canPreview: session.canManageAdmins),
            ),
          ),
          GoRoute(
            path: '/admin/announcements',
            builder: (context, state) => OwnedNotifier(
              create: () => AdminAnnouncementsViewModel(
                context.read<AppDependencies>().conference,
                authorId: session.userId,
              ),
              builder: (context, model) => AdminAnnouncementsView(viewModel: model),
            ),
          ),
          GoRoute(
            path: '/admin/messages',
            builder: (context, state) => OwnedNotifier(
              create: () => InboxViewModel(
                context.read<AppDependencies>().conference,
                organiserId: session.userId,
              ),
              builder: (context, model) => InboxView(viewModel: model),
            ),
          ),
          GoRoute(
            path: '/admin/organisers',
            builder: (context, state) => OwnedNotifier(
              create: () => OrganisersViewModel(context.read<AppDependencies>().conference),
              builder: (context, model) => OrganisersView(viewModel: model),
            ),
          ),
        ],
      ),
    ],
  );
}
