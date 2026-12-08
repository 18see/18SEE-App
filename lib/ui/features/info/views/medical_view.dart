import 'package:material_ui/material_ui.dart';

import '../../../../domain/content.dart';
import '../../../../l10n/app_localizations.dart';
import '../content_scaffold.dart';

class MedicalView extends StatelessWidget {
  const MedicalView({super.key, required this.model, required this.onOpen});

  final ContentViewModel<CampusPlace> model;
  final Future<void> Function(String url) onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: model,
      builder: (context, _) {
        return RefreshBody(
          loading: model.loading,
          error: model.error,
          empty: model.items.isEmpty,
          emptyText: l10n.noMedical,
          onRefresh: model.load,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              Text(l10n.medicalTitle, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 12),
              for (final place in model.items)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(place.name, style: Theme.of(context).textTheme.titleMedium),
                        if (place.description.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(place.description),
                        ],
                        if (place.phone != null) ...[
                          const SizedBox(height: 8),
                          TextButton.icon(
                            key: Key('call-${place.phone}'),
                            onPressed: () => onOpen('tel:${place.phone}'),
                            icon: const Icon(Icons.call),
                            label: Text('${l10n.call} ${place.phone}'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
