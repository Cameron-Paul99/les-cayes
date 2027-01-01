import 'package:material_ui/material_ui.dart';

import 'package:les_cayes/auth/account_draft.dart';
import 'package:les_cayes/auth/auth_identity.dart';
import 'package:les_cayes/auth/auth_session.dart';

/// Collects a username and birth date after Google or Apple sign-in.
class CompleteSocialProfilePage extends StatefulWidget {
  const CompleteSocialProfilePage({
    super.key,
    required this.session,
    required this.identity,
  });

  final AuthSession session;
  final AuthIdentity identity;

  @override
  State<CompleteSocialProfilePage> createState() =>
      _CompleteSocialProfilePageState();
}

class _CompleteSocialProfilePageState extends State<CompleteSocialProfilePage> {
  late final TextEditingController _usernameController;
  final _emailController = TextEditingController();
  final _birthDateController = TextEditingController();
  DateTime? _birthDate;
  AccountDraftErrors _errors = const AccountDraftErrors();
  var _submitted = false;
  String? _formError;

  bool get _needsEmail {
    final email = widget.identity.email?.trim();
    return email == null || email.isEmpty;
  }

  String get _accountEmail {
    final identityEmail = widget.identity.email?.trim();
    if (identityEmail != null && identityEmail.isNotEmpty) {
      return identityEmail;
    }
    return _emailController.text;
  }

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController(
      text: AccountValidator.suggestUsername(
        name: widget.identity.name,
        email: widget.identity.email,
      ),
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _birthDateController.dispose();
    super.dispose();
  }

  DateTime? get _parsedBirthDate =>
      _birthDate ?? AccountValidator.parseBirthDate(_birthDateController.text);

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 18, now.month, now.day),
      firstDate: DateTime(now.year - 120),
      lastDate: now,
      helpText: 'Birth date',
    );
    if (selected == null || !mounted) {
      return;
    }
    setState(() {
      _birthDate = selected;
      _birthDateController.text = AccountValidator.formatBirthDate(selected);
      if (_submitted) {
        _errors = _currentErrors();
      }
    });
  }

  AccountDraftErrors _currentErrors() {
    final birthDate = _parsedBirthDate;
    var errors = AccountValidator.validateSocial(
      email: _accountEmail,
      username: _usernameController.text,
      birthDate: birthDate,
    );
    if (birthDate == null && _birthDateController.text.trim().isNotEmpty) {
      errors = AccountDraftErrors(
        email: errors.email,
        username: errors.username,
        birthDate: 'Use YYYY-MM-DD',
      );
    }
    return errors;
  }

  void _onFieldChanged([String? _]) {
    if (_formError != null) {
      setState(() => _formError = null);
    }
    if (!_submitted) {
      return;
    }
    setState(() => _errors = _currentErrors());
  }

  void _submit() {
    final draft = AccountValidator.parseSocial(
      email: _accountEmail,
      username: _usernameController.text,
      birthDate: _parsedBirthDate,
    );
    if (draft == null) {
      setState(() {
        _submitted = true;
        _errors = _currentErrors();
      });
      return;
    }
    final error = widget.session.completeAccount(draft);
    if (error != null) {
      setState(() => _formError = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final identity = widget.identity;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Finish account'),
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back),
          onPressed: widget.session.cancelProfile,
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Choose a username and birth date',
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Your ${identity.provider} account is connected. Finish creating your Les Cayes profile.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _IdentityBanner(identity: identity),
                    const SizedBox(height: 24),
                    if (_needsEmail) ...[
                      TextField(
                        key: const Key('socialEmailField'),
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        onChanged: _onFieldChanged,
                        decoration: InputDecoration(
                          labelText: 'Email',
                          errorText: _errors.email,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    TextField(
                      key: const Key('usernameField'),
                      controller: _usernameController,
                      autofillHints: const [AutofillHints.username],
                      onChanged: _onFieldChanged,
                      decoration: InputDecoration(
                        labelText: 'Username',
                        errorText: _errors.username,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      key: const Key('birthDateField'),
                      controller: _birthDateController,
                      keyboardType: TextInputType.datetime,
                      decoration: InputDecoration(
                        labelText: 'Birth date',
                        hintText: 'YYYY-MM-DD',
                        errorText: _errors.birthDate,
                        suffixIcon: IconButton(
                          tooltip: 'Pick birth date',
                          onPressed: _pickBirthDate,
                          icon: const Icon(Icons.calendar_today_outlined),
                        ),
                      ),
                      onChanged: (value) {
                        setState(() {
                          _birthDate = AccountValidator.parseBirthDate(value);
                          if (_submitted) {
                            _errors = _currentErrors();
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 24),
                    if (_formError != null) ...[
                      Text(
                        _formError!,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.error,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    FilledButton(
                      key: const Key('finishAccountButton'),
                      onPressed: _submit,
                      child: const Text('Continue'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _IdentityBanner extends StatelessWidget {
  const _IdentityBanner({required this.identity});

  final AuthIdentity identity;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final details = <String>[
      if (identity.name != null && identity.name!.trim().isNotEmpty)
        identity.name!.trim(),
      if (identity.email != null && identity.email!.trim().isNotEmpty)
        identity.email!.trim(),
    ];

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Connected with ${identity.provider}',
              style: theme.textTheme.titleSmall,
            ),
            if (details.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                details.join(' · '),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
