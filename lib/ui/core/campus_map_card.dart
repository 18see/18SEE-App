import 'package:material_ui/material_ui.dart';

class CampusMapCard extends StatelessWidget {
  const CampusMapCard({super.key, this.pinnedLabel = false});

  static const assetPath = 'assets/maps/iitr_campus_map.jpg';

  final bool pinnedLabel;

  void _openViewer(BuildContext context) {
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => const _CampusMapViewer(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      key: const Key('campus-map-card'),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openViewer(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 150,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    assetPath,
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                    errorBuilder: (_, _, _) => Container(
                      color: scheme.surfaceContainerHighest,
                      alignment: Alignment.center,
                      child: Icon(Icons.map_outlined, size: 40, color: scheme.onSurfaceVariant),
                    ),
                  ),
                  if (pinnedLabel)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: scheme.primary,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.push_pin, size: 13, color: scheme.onPrimary),
                            const SizedBox(width: 4),
                            Text(
                              'Pinned',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.onPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  Positioned(
                    right: 10,
                    bottom: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.zoom_in, size: 15, color: Colors.white),
                          SizedBox(width: 4),
                          Text(
                            'Tap to zoom',
                            style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('IIT Roorkee Campus Map', style: theme.textTheme.titleMedium),
                        const SizedBox(height: 2),
                        Text(
                          'Symposium venues, hostels, walking times & key places',
                          style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.open_in_full, size: 18, color: scheme.primary),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CampusMapViewer extends StatefulWidget {
  const _CampusMapViewer();

  @override
  State<_CampusMapViewer> createState() => _CampusMapViewerState();
}

class _CampusMapViewerState extends State<_CampusMapViewer> {
  final TransformationController _controller = TransformationController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _resetZoom() {
    _controller.value = Matrix4.identity();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('IIT Roorkee Campus Map'),
        actions: [
          IconButton(
            tooltip: 'Reset zoom',
            onPressed: _resetZoom,
            icon: const Icon(Icons.fit_screen),
          ),
        ],
      ),
      body: SafeArea(
        child: InteractiveViewer(
          key: const Key('campus-map-viewer'),
          transformationController: _controller,
          minScale: 1.0,
          maxScale: 5.0,
          boundaryMargin: const EdgeInsets.all(48),
          child: Center(
            child: Image.asset(
              CampusMapCard.assetPath,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}
