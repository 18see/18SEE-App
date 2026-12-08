import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/page_body.dart';

class InfoHubView extends StatelessWidget {
  const InfoHubView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return PageBody(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Text(l10n.shellInfo, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 12),
          _Tile(title: l10n.infoFaq, icon: Icons.quiz_outlined, onTap: () => context.go('/info/faq')),
          _Tile(title: l10n.infoCampus, icon: Icons.map_outlined, onTap: () => context.go('/info/campus')),
          _Tile(title: l10n.infoMedical, icon: Icons.medical_services_outlined, onTap: () => context.go('/info/medical')),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.title, required this.icon, required this.onTap});

  final String title;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
