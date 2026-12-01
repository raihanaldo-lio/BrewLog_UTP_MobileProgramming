import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants.dart';
import '../../core/theme/brew_colors.dart';
import '../../core/theme/input_styles.dart';
import '../../core/utils/snackbar.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/common/coffee_cup_art.dart';
import '../../widgets/common/confirm_dialog.dart';
import '../../widgets/common/reveal.dart';
import '../../widgets/common/section_header.dart';

/// Local sign in / account creation.
///
/// One account per browser: with no account yet this screen creates one, with
/// an existing account it logs in. "Continue as guest" skips both. Everything
/// is stored on this device only.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  bool _obscure = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit(bool registering) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final auth = context.read<AuthProvider>();
    final theme = context.read<ThemeProvider>();
    final name = _name.text.trim();

    setState(() {
      _busy = true;
      _error = null;
    });

    final String? error;
    if (registering) {
      error = await auth.register(
        name: name,
        email: _email.text,
        password: _password.text,
      );
      if (error == null) await theme.setProfileName(name);
    } else {
      error = await auth.login(email: _email.text, password: _password.text);
    }

    if (!mounted) return; // success: the router already moved us away
    setState(() {
      _busy = false;
      _error = error;
    });
    if (error == null) {
      showBrewSnack(
        registering ? 'Welcome to BREWLOG, $name!' : 'Welcome back!',
      );
    }
  }

  Future<void> _guest() async {
    await context.read<AuthProvider>().continueAsGuest();
  }

  Future<void> _forgotPassword() async {
    final auth = context.read<AuthProvider>();
    final ok = await confirmDestructive(
      context,
      title: 'Remove the account from this device?',
      message:
          'Passwords cannot be recovered because they are stored only on this device. '
          'This removes the account from this browser so you can create a new one. '
          'Your journal and favorites are kept.',
      confirmLabel: 'Remove account',
    );
    if (!ok || !mounted) return;
    await auth.deleteAccount();
    if (!mounted) return;
    _password.clear();
    _confirm.clear();
    setState(() => _error = null);
  }

  @override
  Widget build(BuildContext context) {
    final registering = !context.watch<AuthProvider>().hasAccount;
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final form = _buildForm(context, registering, wide);

    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            const Expanded(flex: 5, child: _BrandPanel()),
            Expanded(
              flex: 4,
              child: SafeArea(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(48),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: form,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 40),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _Wordmark(),
                  const SizedBox(height: 12),
                  Center(child: CoffeeCupArt(size: registering ? 130 : 150)),
                  const SizedBox(height: 20),
                  form,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context, bool registering, bool wide) {
    final c = context.brew;
    final tt = context.tt;

    return Reveal(
      offset: 0.02,
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Eyebrow(registering ? 'Create your account' : 'Welcome back'),
              const SizedBox(height: 8),
              Text(
                registering ? 'Join BREWLOG.' : 'Log in.',
                style: tt.displayMedium,
              ),
              const SizedBox(height: 8),
              Text(
                registering
                    ? 'Keep your coffee journal and favorites in one place.'
                    : 'Pick up where your last cup left off.',
                style: tt.bodyMedium?.copyWith(color: c.textMuted),
              ),
              const SizedBox(height: 28),
              if (registering) ...[
                TextFormField(
                  controller: _name,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  autofillHints: const [AutofillHints.name],
                  maxLength: 30,
                  style: tt.bodyLarge,
                  decoration: brewInput(
                    context,
                    label: 'Your name',
                    counterText: '',
                    prefixIcon: const Icon(Icons.person_outline),
                  ),
                  validator: (value) => (value ?? '').trim().length < 2
                      ? 'Please enter your name'
                      : null,
                ),
                const SizedBox(height: 16),
              ],
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                style: tt.bodyLarge,
                decoration: brewInput(
                  context,
                  label: 'Email',
                  prefixIcon: const Icon(Icons.mail_outline),
                ),
                validator: (value) => AuthProvider.isValidEmail(value ?? '')
                    ? null
                    : 'Enter a valid email address',
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _password,
                obscureText: _obscure,
                textInputAction: registering
                    ? TextInputAction.next
                    : TextInputAction.done,
                autofillHints: [
                  registering
                      ? AutofillHints.newPassword
                      : AutofillHints.password,
                ],
                onFieldSubmitted: registering ? null : (_) => _submit(false),
                style: tt.bodyLarge,
                decoration: brewInput(
                  context,
                  label: 'Password',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    tooltip: _obscure ? 'Show password' : 'Hide password',
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                validator: (value) {
                  final text = value ?? '';
                  if (text.isEmpty) return 'Enter your password';
                  if (registering && text.length < 8) {
                    return 'Use at least 8 characters';
                  }
                  return null;
                },
              ),
              if (registering) ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _confirm,
                  obscureText: _obscure,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.newPassword],
                  onFieldSubmitted: (_) => _submit(true),
                  style: tt.bodyLarge,
                  decoration: brewInput(
                    context,
                    label: 'Confirm password',
                    prefixIcon: const Icon(Icons.lock_outline),
                  ),
                  validator: (value) =>
                      value == _password.text ? null : 'Passwords do not match',
                ),
              ],
              if (!registering)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _busy ? null : _forgotPassword,
                    child: const Text('Forgot password?'),
                  ),
                ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: tint(c.danger, 0.10),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, size: 18, color: c.danger),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _error!,
                          style: tt.bodySmall?.copyWith(color: c.danger),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              SizedBox(height: registering ? 24 : 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _busy ? null : () => _submit(registering),
                  child: _busy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(registering ? 'Create account' : 'Log in'),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(child: Divider(color: c.border)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text('OR', style: tt.labelSmall),
                  ),
                  Expanded(child: Divider(color: c.border)),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  onPressed: _busy ? null : _guest,
                  child: const Text('Continue as guest'),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, size: 16, color: c.textMuted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Your account is stored only in this browser. '
                      'It is not a cloud account and does not sync between devices.',
                      style: tt.bodySmall,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark();

  @override
  Widget build(BuildContext context) {
    final c = context.brew;
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          margin: const EdgeInsets.only(right: 10),
          decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
        ),
        Text(
          AppInfo.name,
          style: context.tt.titleLarge?.copyWith(letterSpacing: 4),
        ),
      ],
    );
  }
}

/// Left half of the desktop layout.
class _BrandPanel extends StatelessWidget {
  const _BrandPanel();

  @override
  Widget build(BuildContext context) {
    final c = context.brew;
    final tt = context.tt;

    Widget point(IconData icon, String title, String text) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 22, color: c.accentStrong),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: tt.titleMedium),
                  Text(text, style: tt.bodySmall),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return ColoredBox(
      color: c.surfaceAlt,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(64),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _Wordmark(),
                  const SizedBox(height: 40),
                  const Center(child: CoffeeCupArt(size: 280)),
                  const SizedBox(height: 40),
                  Text('Every cup has a story.', style: tt.displayMedium),
                  const SizedBox(height: 24),
                  point(
                    Icons.explore_outlined,
                    'Discover',
                    'Browse classic coffee drinks with ingredients and flavor notes.',
                  ),
                  point(
                    Icons.menu_book_outlined,
                    'Journal',
                    'Log each cup with a photo, rating and tasting notes.',
                  ),
                  point(
                    Icons.favorite_border,
                    'Favorites',
                    'Keep the drinks you love one tap away.',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
