import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../data/conference_repository.dart';
import '../../../../domain/qr_payload.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/page_body.dart';
import '../view_models/account_view_model.dart';

class AccountView extends StatefulWidget {
  const AccountView({super.key, required this.viewModel});

  final AccountViewModel viewModel;

  @override
  State<AccountView> createState() => _AccountViewState();
}

class _AccountViewState extends State<AccountView> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.load();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final model = widget.viewModel;
        if (model.loading && model.profile == null) {
          return const Center(child: CircularProgressIndicator());
        }
        final profile = model.profile;
        if (profile == null) {
          return Center(child: Text(model.error ?? 'Your registration could not be opened.'));
        }
        final code = QrPayload(code: profile.participantCode);
        return PageBody(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              if (model.error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(model.error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                ),
              _IdentityCard(
                name: profile.badgeName.isEmpty ? profile.fullName : profile.badgeName,
                caption: 'Participant',
                photoUrl: model.photoUrl,
                qrText: code.text,
                uploading: model.uploading,
                onCamera: () => model.pickPhoto(source: ImageSource.camera),
                onLibrary: () => model.pickPhoto(source: ImageSource.gallery),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _Fact(label: 'Full name', value: profile.fullName),
                      _Fact(label: 'Name on badge', value: profile.badgeName),
                      _Fact(label: 'Designation', value: profile.designation),
                      _Fact(label: 'Institution', value: profile.affiliation),
                      _Fact(label: 'Department', value: profile.department),
                      _Fact(label: 'Country', value: profile.country),
                      _Fact(label: 'Category', value: profile.category),
                      _Fact(label: 'Email', value: profile.email),
                      _Fact(label: 'Mobile', value: profile.mobile),
                      _Fact(label: 'Food preference', value: profile.foodPreference),
                      if (profile.registeringForPaper) ...[
                        _Fact(label: 'Paper ID', value: profile.paperId),
                        _Fact(label: 'Paper title', value: profile.paperTitle),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _AccountExtras(model: model),
              const SizedBox(height: 20),
              OutlinedButton(onPressed: model.signOut, child: const Text('Log out')),
            ],
          ),
        );
      },
    );
  }
}

class _IdentityCard extends StatelessWidget {
  const _IdentityCard({
    required this.name,
    required this.caption,
    required this.photoUrl,
    required this.qrText,
    required this.uploading,
    required this.onCamera,
    required this.onLibrary,
    this.note,
  });

  final String name;
  final String caption;
  final String? photoUrl;
  final String qrText;
  final bool uploading;
  final String? note;
  final VoidCallback onCamera;
  final VoidCallback onLibrary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _Photo(url: photoUrl),
            const SizedBox(height: 12),
            Text(name, style: theme.textTheme.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(caption, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            if (note != null && note!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(note!, textAlign: TextAlign.center),
            ],
            const SizedBox(height: 12),
            QrImageView(
              data: qrText,
              size: 180,
              backgroundColor: Colors.white,
            ),
            const SizedBox(height: 4),
            SelectableText(qrText, style: theme.textTheme.labelLarge),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: uploading ? null : onCamera,
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const Text('Camera'),
                ),
                OutlinedButton.icon(
                  onPressed: uploading ? null : onLibrary,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Library'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Photo extends StatelessWidget {
  const _Photo({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 120,
        height: 120,
        child: url == null
            ? ColoredBox(
                color: scheme.surfaceContainerHighest,
                child: Icon(Icons.person, size: 56, color: scheme.onSurfaceVariant),
              )
            : Image.network(url!, fit: BoxFit.cover),
      ),
    );
  }
}

class _AccountExtras extends StatelessWidget {
  const _AccountExtras({required this.model});

  final AccountViewModel model;

  Future<void> _onDownload(BuildContext context, {required CertificateKind kind}) async {
    final l10n = AppLocalizations.of(context);
    final message = await model.downloadCertificate(kind: kind);
    if (message == null || !context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.certificateDialogTitle),
        content: Text(message),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.certificateOk),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    if (model.profile == null) {
      return const SizedBox.shrink();
    }
    final hasParticipation = model.certificateAvailability.participation;
    final hasAward = model.certificateAvailability.bestPresentation;
    final hasPresentation = model.certificateAvailability.presentation;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasParticipation || (!hasAward && !hasPresentation))
              FilledButton(
                onPressed: () => _onDownload(context, kind: CertificateKind.participation),
                child: Text(l10n.certificate),
              ),
            if (hasAward) ...[
              if (hasParticipation || hasPresentation) const SizedBox(height: 8),
              FilledButton(
                onPressed: () => _onDownload(context, kind: CertificateKind.bestPresentation),
                child: const Text('Download Best Presentation Award'),
              ),
            ],
            if (hasPresentation) ...[
              if (hasParticipation || hasAward) const SizedBox(height: 8),
              FilledButton(
                onPressed: () => _onDownload(context, kind: CertificateKind.presentation),
                child: const Text('Download Presentation Certificate'),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              model.certificateMessage ?? l10n.certificateWifiHint,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: model.certificateMessage != null
                    ? theme.colorScheme.error
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(label, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
          Expanded(child: Text(value.isEmpty ? '—' : value)),
        ],
      ),
    );
  }
}
