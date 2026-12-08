import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../domain/records.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/page_body.dart';
import '../view_models/organisers_view_model.dart';

class OrganisersView extends StatefulWidget {
  const OrganisersView({super.key, required this.viewModel, required this.canManageAllowlist});

  final OrganisersViewModel viewModel;
  final bool canManageAllowlist;

  @override
  State<OrganisersView> createState() => _OrganisersViewState();
}

class _OrganisersViewState extends State<OrganisersView> {
  final _code = TextEditingController();
  final _email = TextEditingController();
  final _otpCode = TextEditingController();
  final _grantCode = TextEditingController();
  final _grantEmail = TextEditingController();
  final _certificateCode = TextEditingController();
  Uint8List? _certificatePdf;
  String? _certificateName;
  var _canManage = false;
  final _expiryFormat = DateFormat('h:mm a');

  @override
  void initState() {
    super.initState();
    widget.viewModel.load();
  }

  @override
  void dispose() {
    _code.dispose();
    _email.dispose();
    _otpCode.dispose();
    _grantCode.dispose();
    _grantEmail.dispose();
    _certificateCode.dispose();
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
        final latest = model.latestOtp;
        return PageBody(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              Text(l10n.otpLookupTitle, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                l10n.otpLookupHelp,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              TextField(
                key: const Key('otp-lookup-code'),
                controller: _otpCode,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(labelText: l10n.registrationNumber, hintText: l10n.hintCode),
              ),
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('otp-lookup-action'),
                onPressed: model.lookingUpOtp ? null : () => model.lookupOtp(_otpCode.text),
                child: Text(model.lookingUpOtp ? l10n.otpLookupLooking : l10n.otpLookupAction),
              ),
              if (latest != null) ...[
                const SizedBox(height: 16),
                SelectableText(
                  latest.otp,
                  key: const Key('otp-lookup-digits'),
                  style: theme.textTheme.displaySmall,
                  textAlign: TextAlign.center,
                ),
                if (latest.emailHint.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    l10n.otpLookupSentTo(latest.emailHint),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
                if (latest.expiresAt != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    l10n.otpLookupExpires(_expiryFormat.format(latest.expiresAt!)),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ],
              if (model.error != null) ...[
                const SizedBox(height: 12),
                Text(model.error!, style: TextStyle(color: theme.colorScheme.error)),
              ],
              if (model.notice != null) ...[
                const SizedBox(height: 12),
                Text(model.notice!, style: TextStyle(color: theme.colorScheme.primary)),
              ],
              const SizedBox(height: 32),
              Text('Add sign-in email', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                'Save an email on a registration that has none. That person can then receive a sign-in code.',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              TextField(
                key: const Key('signin-code'),
                controller: _code,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(labelText: 'Registration number', hintText: '18SEE-4821'),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('signin-email'),
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('save-signin-email'),
                onPressed: model.saving
                    ? null
                    : () async {
                        final saved = await model.saveSignInEmail(code: _code.text, email: _email.text);
                        if (saved) {
                          _code.clear();
                          _email.clear();
                        }
                      },
                child: Text(model.saving ? 'Saving…' : 'Save email'),
              ),
              if (model.error != null) ...[
                const SizedBox(height: 12),
                Text(
                  model.error!,
                  key: const Key('signin-email-error'),
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ],
              if (model.notice != null) ...[
                const SizedBox(height: 12),
                Text(
                  model.notice!,
                  key: const Key('signin-email-notice'),
                  style: TextStyle(color: theme.colorScheme.primary),
                ),
              ],
              const SizedBox(height: 32),
              Text('Author certificate', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                'Attach the PDF for a presenting author. They download it from My account while on IIT Roorkee Wi-Fi.',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              TextField(
                key: const Key('certificate-code'),
                controller: _certificateCode,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(labelText: 'Registration number', hintText: '18SEE-4821'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: model.saving
                    ? null
                    : () async {
                        final file = await FilePicker.pickFile(
                          type: FileType.custom,
                          allowedExtensions: const ['pdf'],
                        );
                        if (file == null) return;
                        final bytes = await file.readAsBytes();
                        setState(() {
                          _certificatePdf = bytes;
                          _certificateName = file.name;
                        });
                      },
                child: Text(_certificateName ?? 'Choose PDF'),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: model.saving || _certificatePdf == null
                    ? null
                    : () async {
                        final saved = await model.attachCertificate(
                          code: _certificateCode.text,
                          bytes: _certificatePdf!,
                        );
                        if (saved) {
                          _certificateCode.clear();
                          setState(() {
                            _certificatePdf = null;
                            _certificateName = null;
                          });
                        }
                      },
                child: const Text('Save certificate'),
              ),
              if (widget.canManageAllowlist) ...[
                const SizedBox(height: 32),
                Text('Organiser access', style: theme.textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(
                  'A registration number on this list signs in as an organiser when the email matches.',
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 16),
                TextField(
                  key: const Key('grant-code'),
                  controller: _grantCode,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(labelText: 'Registration number', hintText: '18SEE-4821'),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('grant-email'),
                  controller: _grantEmail,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Can manage organisers'),
                  value: _canManage,
                  onChanged: (value) => setState(() => _canManage = value),
                ),
                FilledButton(
                  key: const Key('grant-organiser-action'),
                  onPressed: model.saving
                      ? null
                      : () async {
                          final saved = await model.grant(
                            code: _grantCode.text,
                            email: _grantEmail.text,
                            canManageAdmins: _canManage,
                          );
                          if (saved) {
                            _grantCode.clear();
                            _grantEmail.clear();
                            setState(() => _canManage = false);
                          }
                        },
                  child: const Text('Save organiser'),
                ),
                if (model.error != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    model.error!,
                    key: const Key('grant-organiser-error'),
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ],
                if (model.notice != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    model.notice!,
                    key: const Key('grant-organiser-notice'),
                    style: TextStyle(color: theme.colorScheme.primary),
                  ),
                ],
                const SizedBox(height: 24),
                if (model.loading)
                  const Center(child: CircularProgressIndicator())
                else
                  for (final person in model.people) ...[
                    _AllowlistTile(person: person, onRemove: model.revoke),
                    const SizedBox(height: 8),
                  ],
              ],
            ],
          ),
        );
      },
    );
  }
}

class _AllowlistTile extends StatelessWidget {
  const _AllowlistTile({required this.person, required this.onRemove});

  final AppOrganiser person;
  final Future<bool> Function(String participantCode) onRemove;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(person.participantCode),
        subtitle: Text(
          person.canManageAdmins ? '${person.email} · can manage organisers' : person.email,
        ),
        trailing: IconButton(
          tooltip: 'Remove',
          onPressed: () => onRemove(person.participantCode),
          icon: const Icon(Icons.person_remove_outlined),
        ),
      ),
    );
  }
}
