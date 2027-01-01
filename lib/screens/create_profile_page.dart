import 'package:material_ui/material_ui.dart';

import 'package:les_cayes/auth/account_draft.dart';
import 'package:les_cayes/auth/auth_identity.dart';
import 'package:les_cayes/auth/auth_session.dart';

/// Collects account details after email signup, or username and birth date after Google or Apple.
class CreateProfilePage extends StatefulWidget {
  const CreateProfilePage({super.key, required this.session, this.identity});

  final AuthSession session;
  final AuthIdentity? identity;

  @override
  State<CreateProfilePage> createState() => _CreateProfilePageState();
}

class _CreateProfilePageState extends State<CreateProfilePage> {
  late final TextEditingController _emailController;
  late final TextEditingController _usernameController;
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _birthDateController = TextEditingController();
  DateTime? _birthDate;
  AccountDraftErrors _errors = const AccountDraftErrors();
  var _obscurePassword = true;
  var _obscureConfirm = true;
  var _submitted = false;
  String? _formError;

  AuthIdentity? get _identity =>
      widget.identity ?? widget.session.pendingIdentity;

  bool get _isSocialSignup => _identity != null;

  bool get _needsSocialEmail {
    final email = _identity?.email?.trim();
    return _isSocialSignup && (email == null || email.isEmpty);
  }

  bool get _emailLocked {
    final email = _identity?.email?.trim();
    return email != null &&
        email.isNotEmpty &&
        (_identity?.emailVerified ?? false);
  }

  String get _accountEmail {
    final identityEmail = _identity?.email?.trim();
    if (identityEmail != null && identityEmail.isNotEmpty) {
      return identityEmail;
    }
    return _emailController.text;
  }

  @override
  void initState() {
    super.initState();
    final identity = _identity;
    _emailController = TextEditingController(text: identity?.email ?? '');
    _usernameController = TextEditingController(
      text: AccountValidator.suggestUsername(
        name: identity?.name,
        email: identity?.email,
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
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
    var errors = _isSocialSignup
        ? AccountValidator.validateSocial(
            email: _accountEmail,
            username: _usernameController.text,
            birthDate: birthDate,
          )
        : AccountValidator.validate(
            email: _emailController.text,
            username: _usernameController.text,
            password: _passwordController.text,
            confirmPassword: _confirmPasswordController.text,
            birthDate: birthDate,
          );
    if (birthDate == null && _birthDateController.text.trim().isNotEmpty) {
      errors = AccountDraftErrors(
        email: errors.email,
        username: errors.username,
        password: errors.password,
        confirmPassword: errors.confirmPassword,
        birthDate: 'Use YYYY-MM-DD',
      );
    }
    return errors;
  }

  void _onFieldChanged([String? _]) {
    if (!_submitted) {
      return;
    }
    setState(() => _errors = _currentErrors());
  }

  void _submit() {
    final draft = _isSocialSignup
        ? AccountValidator.parseSocial(
            email: _accountEmail,
            username: _usernameController.text,
            birthDate: _parsedBirthDate,
          )
        : AccountValidator.parse(
            email: _emailController.text,
            username: _usernameController.text,
            password: _passwordController.text,
            confirmPassword: _confirmPasswordController.text,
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
    final identity = _identity;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create account'),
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
                      identity == null
                          ? 'Create your Les Cayes profile'
                          : 'Finish creating your account',
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      identity == null
                          ? 'Enter your email, username, password, and birth date.'
                          : 'Your ${identity.provider} sign-in is connected. Choose a username and enter your birth date.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (identity != null) ...[
                      const SizedBox(height: 16),
                      _IdentityBanner(identity: identity),
                    ],
                    const SizedBox(height: 24),
                    if (!_isSocialSignup || _needsSocialEmail) ...[
                      TextField(
                        key: const Key('emailField'),
                        controller: _emailController,
                        enabled: !_emailLocked,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        onChanged: (value) {
                          if (_formError != null) {
                            setState(() => _formError = null);
                          }
                          _onFieldChanged(value);
                        },
                        decoration: InputDecoration(
                          labelText: 'Email',
                          errorText: _errors.email,
                          helperText: _emailLocked
                              ? 'Filled from your ${identity?.provider} account'
                              : null,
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
                    if (!_isSocialSignup) ...[
                      const SizedBox(height: 16),
                      TextField(
                        key: const Key('passwordField'),
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        autofillHints: const [AutofillHints.newPassword],
                        onChanged: _onFieldChanged,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          errorText: _errors.password,
                          suffixIcon: IconButton(
                            tooltip: _obscurePassword
                                ? 'Show password'
                                : 'Hide password',
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        key: const Key('confirmPasswordField'),
                        controller: _confirmPasswordController,
                        obscureText: _obscureConfirm,
                        autofillHints: const [AutofillHints.newPassword],
                        onChanged: _onFieldChanged,
                        decoration: InputDecoration(
                          labelText: 'Confirm password',
                          errorText: _errors.confirmPassword,
                          suffixIcon: IconButton(
                            tooltip: _obscureConfirm
                                ? 'Show confirm password'
                                : 'Hide confirm password',
                            onPressed: () => setState(
                              () => _obscureConfirm = !_obscureConfirm,
                            ),
                            icon: Icon(
                              _obscureConfirm
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                      ),
                    ],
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
                      key: const Key('createAccountButton'),
                      onPressed: _submit,
                      child: const Text('Create account'),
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
