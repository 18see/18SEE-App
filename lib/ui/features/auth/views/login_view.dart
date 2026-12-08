import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../view_models/login_view_model.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key, required this.viewModel});

  final LoginViewModel viewModel;

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _code = TextEditingController();
  final _otp = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    _otp.dispose();
    super.dispose();
  }

  String _errorText(AppLocalizations l10n, String code) {
    return switch (code) {
      LoginViewModel.invalidCode => l10n.invalidCode,
      LoginViewModel.signInFailed => l10n.signInFailed,
      _ => code,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final model = widget.viewModel;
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
                      Center(child: Image.asset('assets/brand/iitr_logo.png', height: 128)),
                      const SizedBox(height: 24),
                      Text(
                        l10n.appTitle,
                        style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w700),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.symposiumLine,
                        style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l10n.datesLine,
                        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),
                      if (model.awaitingOtp) ...[
                        Text(l10n.otpHelp(model.emailHint ?? '')),
                        const SizedBox(height: 12),
                        TextField(
                          key: const Key('otp-code'),
                          controller: _otp,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(labelText: l10n.otpLabel),
                          onSubmitted: model.submitting ? null : (_) => model.submitOtp(_otp.text),
                        ),
                      ] else ...[
                        TextField(
                          key: const Key('participant-code'),
                          controller: _code,
                          textCapitalization: TextCapitalization.characters,
                          autocorrect: false,
                          decoration: InputDecoration(labelText: l10n.registrationNumber),
                          onSubmitted: model.submitting ? null : (_) => model.signInParticipant(_code.text),
                        ),
                      ],
                      if (model.error != null) ...[
                        const SizedBox(height: 12),
                        Text(_errorText(l10n, model.error!), style: TextStyle(color: theme.colorScheme.error)),
                      ],
                      const SizedBox(height: 20),
                      FilledButton(
                        key: const Key('sign-in'),
                        onPressed: model.submitting
                            ? null
                            : () {
                                if (model.awaitingOtp) {
                                  model.submitOtp(_otp.text);
                                } else {
                                  model.signInParticipant(_code.text);
                                }
                              },
                        child: Text(
                          model.submitting
                              ? l10n.checking
                              : model.awaitingOtp
                                  ? l10n.verify
                                  : l10n.continueLabel,
                        ),
                      ),
                      if (model.awaitingOtp)
                        TextButton(onPressed: model.submitting ? null : model.clearOtp, child: Text(l10n.back)),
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
