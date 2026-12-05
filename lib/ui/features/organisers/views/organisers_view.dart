import 'package:material_ui/material_ui.dart';

import '../../../../domain/records.dart';
import '../../../core/page_body.dart';
import '../view_models/organisers_view_model.dart';

class OrganisersView extends StatefulWidget {
  const OrganisersView({super.key, required this.viewModel});

  final OrganisersViewModel viewModel;

  @override
  State<OrganisersView> createState() => _OrganisersViewState();
}

class _OrganisersViewState extends State<OrganisersView> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  var _canManage = false;

  @override
  void initState() {
    super.initState();
    widget.viewModel.load();
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final model = widget.viewModel;
        return PageBody(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              Text('Organisers', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                'Add a named account. Only managing organisers can set a password.',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              TextField(controller: _name, decoration: const InputDecoration(labelText: 'Name')),
              const SizedBox(height: 12),
              TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email')),
              const SizedBox(height: 12),
              TextField(
                controller: _password,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Can manage organisers'),
                value: _canManage,
                onChanged: (value) => setState(() => _canManage = value),
              ),
              if (model.error != null)
                Text(model.error!, style: TextStyle(color: theme.colorScheme.error)),
              if (model.notice != null)
                Text(model.notice!, style: TextStyle(color: theme.colorScheme.primary)),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: model.saving
                    ? null
                    : () async {
                        final created = await model.create(
                          fullName: _name.text,
                          email: _email.text,
                          password: _password.text,
                          canManageAdmins: _canManage,
                        );
                        if (created) {
                          _name.clear();
                          _email.clear();
                          _password.clear();
                        }
                      },
                child: Text(model.saving ? 'Saving…' : 'Add organiser'),
              ),
              const SizedBox(height: 24),
              if (model.loading)
                const Center(child: CircularProgressIndicator())
              else
                for (final person in model.people) ...[
                  _OrganiserTile(person: person, onSetPassword: model.setPassword),
                  const SizedBox(height: 8),
                ],
            ],
          ),
        );
      },
    );
  }
}

class _OrganiserTile extends StatefulWidget {
  const _OrganiserTile({required this.person, required this.onSetPassword});

  final OrganiserProfile person;
  final Future<bool> Function({
    required OrganiserProfile person,
    required String password,
    required bool canManageAdmins,
  }) onSetPassword;

  @override
  State<_OrganiserTile> createState() => _OrganiserTileState();
}

class _OrganiserTileState extends State<_OrganiserTile> {
  final _password = TextEditingController();
  late bool _canManage = widget.person.canManageAdmins;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.person.fullName, style: Theme.of(context).textTheme.titleSmall),
            Text(widget.person.email),
            const SizedBox(height: 8),
            TextField(
              controller: _password,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'New password'),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Can manage organisers'),
              value: _canManage,
              onChanged: (value) => setState(() => _canManage = value),
            ),
            FilledButton.tonal(
              onPressed: () => widget.onSetPassword(
                person: widget.person,
                password: _password.text,
                canManageAdmins: _canManage,
              ),
              child: const Text('Set password'),
            ),
          ],
        ),
      ),
    );
  }
}
