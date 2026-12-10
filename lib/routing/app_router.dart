import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../data/auth_repository.dart';
import '../data/conference_repository.dart';
import '../data/notification_center.dart';
import '../data/place_cache.dart';
import '../data/reminder_scheduler.dart';
import '../data/star_prefs.dart';
import '../l10n/app_localizations.dart';
import '../ui/core/app_shell.dart';
import '../ui/core/external_link.dart';
import '../ui/core/locale_controller.dart';
import '../ui/core/owned_notifier.dart';
import '../ui/core/session_controller.dart';
import '../ui/features/info/content_scaffold.dart';
import '../ui/features/info/views/campus_view.dart';
import '../ui/features/info/views/capacity_view.dart';
import '../ui/features/info/views/faq_view.dart';
import '../ui/features/info/views/info_hub_view.dart';
import '../ui/features/info/views/medical_view.dart';
import '../ui/features/programme/view_models/programme_view_model.dart';
import '../ui/features/programme/views/programme_view.dart';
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
import '../ui/features/extra_badges/view_models/extra_badges_view_model.dart';
import '../ui/features/extra_badges/views/extra_badges_view.dart';
import '../ui/features/find/view_models/find_view_model.dart';
import '../ui/features/find/views/find_view.dart';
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
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => OwnedNotifier(
          create: () {
            final auth = context.read<AppDependencies>().auth;
            return LoginViewModel(
              signInWithCode: auth.startAttendeeLogin,
              verifyOtp: auth.verifyAttendeeOtp,
            );
          },
          builder: (context, model) => LoginView(viewModel: model),
        ),
      ),
      ShellRoute(
        builder: (context, state, child) {
          final admin = session.isAdmin;
          final l10n = AppLocalizations.of(context);
          final destinations = admin
              ? [
                  ShellDestination(path: '/admin/scan', label: l10n.shellScan, icon: Icons.qr_code_scanner),
                  ShellDestination(path: '/admin/find', label: l10n.shellFind, icon: Icons.person_search_outlined),
                  ShellDestination(
                    path: '/admin/extra-badges',
                    label: l10n.shellExtraBadges,
                    icon: Icons.assignment_ind_outlined,
                  ),
                  ShellDestination(path: '/admin/programme', label: l10n.shellProgramme, icon: Icons.event_note_outlined),
                  ShellDestination(path: '/admin/announcements', label: l10n.shellAnnouncements, icon: Icons.campaign_outlined),
                  ShellDestination(path: '/admin/post', label: l10n.shellPost, icon: Icons.edit_note_outlined),
                  ShellDestination(path: '/admin/messages', label: l10n.shellMessages, icon: Icons.mail_outline),
                  ShellDestination(path: '/admin/capacity', label: l10n.infoCapacity, icon: Icons.event_seat_outlined),
                  ShellDestination(path: '/admin/organisers', label: l10n.shellOrganisers, icon: Icons.group_outlined),
                ]
              : [
                  ShellDestination(path: '/programme', label: l10n.shellProgramme, icon: Icons.event_note_outlined),
                  ShellDestination(path: '/announcements', label: l10n.shellAnnouncements, icon: Icons.campaign_outlined),
                  ShellDestination(path: '/info', label: l10n.shellInfo, icon: Icons.info_outline),
                  ShellDestination(path: '/info/medical', label: l10n.shellMedical, icon: Icons.medical_services_outlined),
                  ShellDestination(path: '/contact', label: l10n.shellContact, icon: Icons.forum_outlined),
                  ShellDestination(path: '/account', label: l10n.shellAccount, icon: Icons.badge_outlined),
                ];
          return AppShell(
            location: state.uri.path,
            destinations: destinations,
            showAccount: !admin,
            onSignOut: () => context.read<AppDependencies>().auth.signOut(),
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: '/programme',
            builder: (context, state) => _programme(context, session, canStar: true),
          ),
          GoRoute(
            path: '/info',
            builder: (context, state) => const InfoHubView(),
            routes: [
              GoRoute(
                path: 'faq',
                builder: (context, state) => OwnedNotifier(
                  create: () => ContentViewModel(context.read<AppDependencies>().conference.faqs)..load(),
                  builder: (context, model) => FaqView(model: model),
                ),
              ),
              GoRoute(
                path: 'campus',
                builder: (context, state) => OwnedNotifier(
                  create: () => ContentViewModel(
                    () => context.read<AppDependencies>().conference.campusPlaces(),
                  )..load(),
                  builder: (context, model) => CampusView(model: model, onOpen: openExternal),
                ),
              ),
              GoRoute(
                path: 'medical',
                builder: (context, state) {
                  final conference = context.read<AppDependencies>().conference;
                  final cache = PlaceCache(
                    context.read<LocaleController>().preferences,
                    category: 'medical',
                  );
                  return OwnedNotifier(
                    create: () => ContentViewModel(
                      () => conference.campusPlaces(category: 'medical'),
                      readCache: cache.read,
                      writeCache: cache.write,
                    )..load(),
                    builder: (context, model) => MedicalView(model: model, onOpen: openExternal),
                  );
                },
              ),
            ],
          ),
          GoRoute(
            path: '/announcements',
            builder: (context, state) => OwnedNotifier(
              create: () => AnnouncementsViewModel(
                context.read<AppDependencies>().conference,
                includeUnpublished: false,
              ),
              builder: (context, model) => AnnouncementsView(
                viewModel: model,
                repository: context.read<AppDependencies>().conference,
                isAdmin: false,
              ),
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
            path: '/admin/find',
            builder: (context, state) => OwnedNotifier(
              create: () => FindViewModel(context.read<AppDependencies>().conference),
              builder: (context, model) => FindView(viewModel: model),
            ),
          ),
          GoRoute(
            path: '/admin/extra-badges',
            builder: (context, state) => OwnedNotifier(
              create: () => ExtraBadgesViewModel(context.read<AppDependencies>().conference),
              builder: (context, model) => ExtraBadgesView(viewModel: model),
            ),
          ),
          GoRoute(
            path: '/admin/programme',
            builder: (context, state) => _programme(context, session, canStar: true),
          ),
          GoRoute(
            path: '/admin/announcements',
            builder: (context, state) => OwnedNotifier(
              create: () => AnnouncementsViewModel(
                context.read<AppDependencies>().conference,
                includeUnpublished: false,
              ),
              builder: (context, model) => AnnouncementsView(
                viewModel: model,
                repository: context.read<AppDependencies>().conference,
                isAdmin: true,
              ),
            ),
          ),
          GoRoute(
            path: '/admin/post',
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
            path: '/admin/capacity',
            builder: (context, state) => OwnedNotifier(
              create: () => ContentViewModel(context.read<AppDependencies>().conference.capacityBoard)..load(),
              builder: (context, model) => CapacityView(model: model),
            ),
          ),
          GoRoute(
            path: '/admin/organisers',
            builder: (context, state) => OwnedNotifier(
              create: () => OrganisersViewModel(context.read<AppDependencies>().conference),
              builder: (context, model) => OrganisersView(
                viewModel: model,
                canManageAllowlist: session.canManageAdmins,
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

Widget _programme(BuildContext context, SessionController session, {required bool canStar}) {
  final repository = context.read<AppDependencies>().conference;
  final notifications = Provider.of<NotificationCenter?>(context, listen: false);
  final registrationId = session.registrationId ?? '';
  final userId = session.userId ?? '';
  final starOwner = registrationId.isNotEmpty ? registrationId : (userId.isNotEmpty ? userId : 'local');
  final stars = StarPrefs(context.read<LocaleController>().preferences, registrationId: starOwner);
  return OwnedNotifier(
    create: () => ProgrammeViewModel(
      loadSessions: repository.publishedSessions,
      loadStarred: () async {
        final local = await stars.load();
        if (!canStar || registrationId.isEmpty) {
          notifications?.updateStarred(local);
          return local;
        }
        try {
          final remote = await repository.starredSessionIds(registrationId);
          await stars.replace(remote);
          notifications?.updateStarred(remote);
          return remote;
        } catch (_) {
          notifications?.updateStarred(local);
          return local;
        }
      },
      setStarred: (id, starred) async {
        await stars.setStarred(id, starred);
        final updated = await stars.load();
        notifications?.updateStarred(updated);
        if (registrationId.isEmpty) return;
        try {
          await repository.setSessionStar(registrationId: registrationId, sessionId: id, starred: starred);
        } catch (_) {
          // Keep the local bookmark on PWA/offline even if remote sync fails.
        }
      },
      onLoaded: (sessions) async {
        final currentStars = await stars.load();
        ReminderScheduler.instance.reschedule(sessions, starredIds: currentStars);
      },
    ),
    builder: (context, model) => ProgrammeView(viewModel: model, canStar: canStar),
  );
}
