import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../data/api.dart';
import '../ui/brand.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) => AppPage(
    footer: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppButton('Create an account', onPressed: () => context.push('/register')),
        const SizedBox(height: 6),
        AppButton('Sign in', look: Look.quiet, onPressed: () => context.push('/login')),
      ],
    ),
    child: Align(
      alignment: Alignment.centerLeft,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppIcon(size: 84),
            const SizedBox(height: 22),
            Semantics(
              header: true,
              child: Text('Scan, pay,\nwalk out.', style: context.text.displayMedium),
            ),
            const SizedBox(height: 22),
            Text(
              'Scan as you shop and skip the till.',
              style: TextStyle(color: context.colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    ),
  );
}

void _back(BuildContext context) => context.canPop() ? context.pop() : context.go('/');

/// The shared shape of the sign-in and password pages.
class _AuthPage extends StatelessWidget {
  const _AuthPage({
    required this.title,
    this.intro,
    required this.action,
    required this.onSubmit,
    this.after,
    this.hasBip = false,
    required this.fields,
  });

  final String title;
  final String? intro;
  final String action;
  final Future<void> Function() onSubmit;
  final Widget? after;
  final bool hasBip;
  final List<Widget> Function(VoidCallback submit) fields;

  @override
  Widget build(BuildContext context) => AppPage(
    title: title,
    onBack: () => _back(context),
    end: hasBip ? const _DiscreetBip() : null,
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      child: ActionForm(
        label: action,
        onSubmit: onSubmit,
        after: after,
        children: (submit) => [
          if (intro != null) Text(intro!, style: TextStyle(color: context.colors.onSurfaceVariant)),
          ...fields(submit),
        ],
      ),
    ),
  );
}

/// Bip closes his eyes while a password is typed.
class _DiscreetBip extends StatelessWidget {
  const _DiscreetBip();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 12),
    child: ExcludeSemantics(
      child: ListenableBuilder(
        listenable: FocusManager.instance,
        builder: (_, _) {
          final field = FocusManager.instance.primaryFocus?.context
              ?.findAncestorStateOfType<EditableTextState>();
          return Bip(
            size: 64,
            mood: field?.widget.obscureText ?? false ? BipMood.happy : BipMood.listening,
          );
        },
      ),
    ),
  );
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.email});

  final String? email;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late final _email = TextEditingController(text: widget.email);
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _AuthPage(
    title: 'Sign in',
    action: 'Sign in',
    hasBip: true,
    // The router opens the right first page as soon as there is a session.
    onSubmit: () => context.api.login(_email.text, _password.text),
    fields: (submit) => [
      EmailField(controller: _email),
      PasswordField(controller: _password, onSubmitted: submit),
    ],
    after: Column(
      children: [
        const SizedBox(height: 12),
        AppButton(
          'Forgot your password?',
          look: Look.quiet,
          onPressed: () => context.push('/forgot-password'),
        ),
        AppButton(
          'Create an account',
          look: Look.quiet,
          // In place of this page, so that going back and forth does not pile up pages.
          onPressed: () => context.pushReplacement('/register', extra: _email.text),
        ),
      ],
    ),
  );
}

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key, this.email});

  final String? email;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  late final _email = TextEditingController(text: widget.email);
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final api = context.api;
    await api.register(_email.text, _password.text);
    try {
      await api.login(_email.text, _password.text);
    } on ApiException catch (error) {
      // The API does not say when an email is taken, but then this password does not open it.
      if (error.status != 401) rethrow;
      throw const ApiException(
        'You may already have an account with this email. Try signing in.',
        401,
      );
    }
  }

  @override
  Widget build(BuildContext context) => _AuthPage(
    title: 'Create an account',
    action: 'Create account',
    hasBip: true,
    onSubmit: _submit,
    fields: (submit) => [
      EmailField(controller: _email),
      PasswordField(controller: _password, isNew: true, onSubmitted: submit),
    ],
    after: Padding(
      padding: const EdgeInsets.only(top: 12),
      child: AppButton(
        'I already have an account',
        look: Look.quiet,
        onPressed: () => context.pushReplacement('/login', extra: _email.text),
      ),
    ),
  );
}

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _email = TextEditingController();
  bool _isSent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isSent) {
      return AppPage(
        onBack: () => _back(context),
        child: Message(
          picture: const Icon(LucideIcons.mailCheck, size: 48),
          title: 'Check your email',
          text: 'If ${_email.text.trim()} has an account, a reset code is on its way.',
          action: AppButton('I have my code', onPressed: () => context.push('/reset-password')),
        ),
      );
    }
    return _AuthPage(
      title: 'Forgot your password?',
      intro: 'Enter your email and we will send you a reset code.',
      action: 'Send code',
      onSubmit: () async {
        await context.api.forgotPassword(_email.text);
        if (mounted) setState(() => _isSent = true);
      },
      fields: (_) => [EmailField(controller: _email)],
    );
  }
}

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key, this.token});

  /// Comes with the link in the email, so it does not need to be typed.
  final String? token;

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  late final _token = TextEditingController(text: widget.token);
  final _password = TextEditingController();

  @override
  void dispose() {
    _token.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _AuthPage(
    title: 'Choose a new password',
    action: 'Save password',
    onSubmit: () async {
      final api = context.api;
      await api.resetPassword(_token.text, _password.text);
      // The API ended every session of this account, perhaps also the one on this phone.
      await api.session.clear();
      if (!context.mounted) return;
      showNote(context, 'Password saved. Sign in with it now.');
      context.go('/login');
    },
    fields: (submit) => [
      if (widget.token == null)
        AppField(label: 'Reset code', hint: 'Copy it from the email.', controller: _token),
      PasswordField(label: 'New password', controller: _password, isNew: true, onSubmitted: submit),
    ],
  );
}

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _current = TextEditingController();
  final _next = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _AuthPage(
    title: 'Change password',
    intro: 'You will be signed out on every device and sign in again with the new one.',
    action: 'Save password',
    onSubmit: () async {
      final messenger = ScaffoldMessenger.of(context);
      await context.api.changePassword(_current.text, _next.text);
      messenger.showSnackBar(const SnackBar(content: Text('Password saved. Sign in with it now.')));
    },
    fields: (submit) => [
      PasswordField(label: 'Current password', controller: _current),
      PasswordField(label: 'New password', controller: _next, isNew: true, onSubmitted: submit),
    ],
  );
}
