import 'package:material_ui/material_ui.dart';

import '../view_models/login_view_model.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key, required this.viewModel});

  final LoginViewModel viewModel;

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _code = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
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
        final participant = model.door == LoginDoor.participant;
        return Scaffold(
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Image.asset('assets/brand/iitr_logo.png', height: 72),
                      const SizedBox(height: 20),
                      Text('18SEE', style: theme.textTheme.headlineMedium),
                      const SizedBox(height: 4),
                      Text(
                        '18th Symposium on Earthquake Engineering',
                        style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '10–12 December 2026 · IIT Roorkee',
                        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                      const SizedBox(height: 24),
                      SegmentedButton<LoginDoor>(
                        segments: const [
                          ButtonSegment(value: LoginDoor.participant, label: Text('Participant')),
                          ButtonSegment(value: LoginDoor.organiser, label: Text('Organiser')),
                        ],
                        selected: {model.door},
                        onSelectionChanged: model.submitting ? null : (value) => model.choose(value.first),
                      ),
                      const SizedBox(height: 24),
                      if (participant) ...[
                        Text(
                          'Enter the registration number from your confirmation, for example 18SEE-4821.',
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          key: const Key('participant-code'),
                          controller: _code,
                          textCapitalization: TextCapitalization.characters,
                          autocorrect: false,
                          decoration: const InputDecoration(
                            labelText: 'Registration number',
                            hintText: '18SEE-4821',
                          ),
                          onSubmitted: model.submitting ? null : (_) => model.signInParticipant(_code.text),
                        ),
                      ] else ...[
                        TextField(
                          key: const Key('organiser-email'),
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          autocorrect: false,
                          decoration: const InputDecoration(labelText: 'Email'),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          key: const Key('organiser-password'),
                          controller: _password,
                          obscureText: true,
                          decoration: const InputDecoration(labelText: 'Password'),
                          onSubmitted: model.submitting
                              ? null
                              : (_) => model.signInOrganiser(email: _email.text, password: _password.text),
                        ),
                      ],
                      if (model.error != null) ...[
                        const SizedBox(height: 12),
                        Text(model.error!, style: TextStyle(color: theme.colorScheme.error)),
                      ],
                      const SizedBox(height: 20),
                      FilledButton(
                        key: const Key('sign-in'),
                        onPressed: model.submitting
                            ? null
                            : () {
                                if (participant) {
                                  model.signInParticipant(_code.text);
                                } else {
                                  model.signInOrganiser(email: _email.text, password: _password.text);
                                }
                              },
                        child: Text(model.submitting ? 'Checking…' : 'Continue'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
