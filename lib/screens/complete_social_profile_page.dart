import 'package:material_ui/material_ui.dart';

import 'package:les_cayes/auth/account_draft.dart';
import 'package:les_cayes/auth/auth_client.dart';
import 'package:les_cayes/auth/auth_exception.dart';
import 'package:les_cayes/auth/auth_session.dart';
import 'package:les_cayes/auth/user_account.dart';

/// Collects a username and birth date after Google or Apple sign-in.
class CompleteSocialProfilePage extends StatefulWidget {
  const CompleteSocialProfilePage({
    super.key,
    required this.session,
    required this.api,
    required this.user,
  });

  final AuthSession session;
  final AuthClient api;
  final UserAccount user;

  @override
  State<CompleteSocialProfilePage> createState() =>
      _CompleteSocialProfilePageState();
}

class _CompleteSocialProfilePageState extends State<CompleteSocialProfilePage> {
  late final TextEditingController _usernameController;
  late final TextEditingController _birthDateController;
  DateTime? _birthDate;
  AccountDraftErrors _errors = const AccountDraftErrors();
  var _submitted = false;
  var _submitting = false;
  String? _formError;

  @override
  void initState() {
    super.initState();
    final existingUsername = widget.user.username.trim();
    _usernameController = TextEditingController(
      text: existingUsername.isNotEmpty
          ? existingUsername
          : AccountValidator.suggestUsername(
              name: widget.user.displayName,
              email: widget.user.email,
            ),
    );
    _birthDate = widget.user.birthDate;
    _birthDateController = TextEditingController(
      text: _birthDate == null
          ? ''
          : AccountValidator.formatBirthDate(_birthDate!),
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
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
      username: _usernameController.text,
      birthDate: birthDate,
    );
    if (birthDate == null && _birthDateController.text.trim().isNotEmpty) {
      errors = AccountDraftErrors(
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

  Future<void> _submit() async {
    if (_submitting) {
      return;
    }
    final draft = AccountValidator.parseSocial(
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

    setState(() {
      _submitting = true;
      _formError = null;
    });
    try {
      final user = await widget.api.updateProfile(
        id: widget.user.id,
        username: draft.username,
        birthDate: AccountValidator.formatBirthDate(draft.birthDate),
      );
      if (!mounted) {
        return;
      }
      widget.session.signIn(user);
    } on AuthException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() => _formError = error.message);
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = widget.user;
    final provider = user.provider?.trim();
    final connectedWith = provider == null || provider.isEmpty
        ? 'account'
        : '$provider account';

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
                      'Your $connectedWith is connected. Finish creating your Les Cayes profile.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _IdentityBanner(user: user),
                    const SizedBox(height: 24),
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
                      onPressed: _submitting ? null : _submit,
                      child: Text(_submitting ? 'Saving…' : 'Continue'),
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
  const _IdentityBanner({required this.user});

  final UserAccount user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = user.provider?.trim();
    final details = <String>[
      if (user.displayName != null && user.displayName!.trim().isNotEmpty)
        user.displayName!.trim(),
      if (user.email.trim().isNotEmpty) user.email.trim(),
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
              provider == null || provider.isEmpty
                  ? 'Connected account'
                  : 'Connected with $provider',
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
