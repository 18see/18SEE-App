import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../core/page_body.dart';
import '../../../core/post_reader.dart';
import '../view_models/announcements_view_model.dart';

class AnnouncementsView extends StatefulWidget {
  const AnnouncementsView({super.key, required this.viewModel});

  final AnnouncementsViewModel viewModel;

  @override
  State<AnnouncementsView> createState() => _AnnouncementsViewState();
}

class _AnnouncementsViewState extends State<AnnouncementsView> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.listen();
    widget.viewModel.load();
  }

  @override
  Widget build(BuildContext context) {
    final format = DateFormat('d MMM, h:mm a');
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final model = widget.viewModel;
        if (model.loading) return const Center(child: CircularProgressIndicator());
        if (model.error != null) {
          return Center(child: Text(model.error!));
        }
        if (model.items.isEmpty) {
          return const Center(child: Text('No announcements yet.'));
        }
        return RefreshIndicator(
          onRefresh: model.load,
          child: PageBody(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              itemCount: model.items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = model.items[index];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: PostReader(
                      title: item.title,
                      meta: format.format(item.createdAt),
                      body: item.body,
                      imageUrls: [
                        for (final path in item.imagePaths)
                          if (model.photoUrls[path] != null) model.photoUrls[path]!,
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
