import 'package:material_ui/material_ui.dart';

import '../../../../domain/content.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/campus_map_card.dart';
import '../content_scaffold.dart';

class CampusView extends StatelessWidget {
  const CampusView({super.key, required this.model, required this.onOpen});

  final ContentViewModel<CampusPlace> model;
  final Future<void> Function(String url) onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: model,
      builder: (context, _) {
        final places = [for (final place in model.items) if (place.category != 'medical') place];
        return RefreshBody(
          loading: model.loading,
          error: model.error,
          empty: places.isEmpty,
          emptyText: l10n.noPlaces,
          onRefresh: model.load,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              Text(l10n.campusTitle, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 12),
              const CampusMapCard(),
              const SizedBox(height: 12),
              for (final place in places)
                Card(
                  child: ListTile(
                    key: Key('place-${place.id}'),
                    title: Text(place.name),
                    subtitle: Text(place.description),
                    trailing: const Icon(Icons.map_outlined),
                    onTap: place.mapsUrl.isEmpty ? null : () => onOpen(place.mapsUrl),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
