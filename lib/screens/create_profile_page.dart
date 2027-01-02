import 'package:material_ui/material_ui.dart';

import 'package:les_cayes/auth/account_draft.dart';
import 'package:les_cayes/auth/auth_client.dart';
import 'package:les_cayes/auth/auth_exception.dart';
import 'package:les_cayes/auth/auth_session.dart';

/// Collects email, username, password, and birth date for email signup.
class CreateProfilePage extends StatefulWidget {
  const CreateProfilePage({
    super.key,
    required this.session,
    required this.api,
  });

  final AuthSession session;
  final AuthClient api;

  @override
  State<CreateProfilePage> createState() => _CreateProfilePageState();
}

class _CreateProfilePageState extends State<CreateProfilePage> {
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _birthDateController = TextEditingController();
  DateTime? _birthDate;
  AccountDraftErrors _errors = const AccountDraftErrors();
  var _obscurePassword = true;
  var _obscureConfirm = true;
  var _submitted = false;
  var _submitting = false;
  String? _formError;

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
    var errors = AccountValidator.validate(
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
    final draft = AccountValidator.parse(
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

    setState(() {
      _submitting = true;
      _formError = null;
    });
    try {
      final user = await widget.api.createUser(
        email: draft.email,
        username: draft.username,
        password: draft.password,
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
                      'Create your Les Cayes profile',
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Enter your email, username, password, and birth date.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextField(
                      key: const Key('emailField'),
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
                      onPressed: _submitting ? null : _submit,
                      child: Text(
                        _submitting ? 'Creating account…' : 'Create account',
                      ),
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
