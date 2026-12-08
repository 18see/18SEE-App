import 'package:material_ui/material_ui.dart';

import '../../../../domain/records.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/page_body.dart';
import '../view_models/find_view_model.dart';

class FindView extends StatefulWidget {
  const FindView({super.key, required this.viewModel});

  final FindViewModel viewModel;

  @override
  State<FindView> createState() => _FindViewState();
}

class _FindViewState extends State<FindView> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final model = widget.viewModel;
        return PageBody(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              Text(l10n.findTitle, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                l10n.findHelp,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              TextField(
                key: const Key('find-query'),
                controller: _query,
                textInputAction: TextInputAction.search,
                onSubmitted: model.searching ? null : model.search,
                decoration: InputDecoration(
                  labelText: l10n.findQueryLabel,
                  hintText: l10n.findQueryHint,
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('find-action'),
                onPressed: model.searching ? null : () => model.search(_query.text),
                child: Text(model.searching ? l10n.findSearching : l10n.findAction),
              ),
              if (model.error != null) ...[
                const SizedBox(height: 12),
                Text(model.error!, style: TextStyle(color: theme.colorScheme.error)),
              ],
              if (model.searched && model.error == null && model.results.isEmpty) ...[
                const SizedBox(height: 24),
                Text(l10n.findEmpty, style: theme.textTheme.bodyMedium),
              ],
              for (final person in model.results) ...[
                const SizedBox(height: 12),
                _ResultCard(
                  person: person,
                  expanded: model.expandedId == person.id,
                  onToggle: () => model.toggleExpanded(person.id),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.person,
    required this.expanded,
    required this.onToggle,
  });

  final RegistrationProfile person;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final subtitle = [
      if (person.displayName.isNotEmpty) person.displayName,
      if (person.mobile.isNotEmpty) person.mobile,
      if (person.email.isNotEmpty) person.email,
    ].join(' · ');

    return Card(
      child: InkWell(
        onTap: onToggle,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                person.participantCode,
                key: Key('find-code-${person.participantCode}'),
                style: theme.textTheme.titleLarge,
              ),
              if (subtitle.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
              if (person.affiliation.isNotEmpty || person.category.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  [
                    if (person.affiliation.isNotEmpty) person.affiliation,
                    if (person.category.isNotEmpty) person.category,
                  ].join(' · '),
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
              if (expanded) ...[
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 12),
                _Detail(label: l10n.findFieldCode, value: person.participantCode),
                _Detail(label: l10n.findFieldName, value: person.fullName),
                if (person.badgeName.isNotEmpty) _Detail(label: l10n.findFieldBadge, value: person.badgeName),
                if (person.mobile.isNotEmpty) _Detail(label: l10n.findFieldMobile, value: person.mobile),
                if (person.email.isNotEmpty) _Detail(label: l10n.findFieldEmail, value: person.email),
                if (person.affiliation.isNotEmpty) _Detail(label: l10n.findFieldAffiliation, value: person.affiliation),
                if (person.category.isNotEmpty) _Detail(label: l10n.findFieldCategory, value: person.category),
                if (!person.detailsVerified)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      l10n.findNotVerified,
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          Expanded(
            child: SelectableText(value, style: theme.textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}
