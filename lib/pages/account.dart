import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  /// Asks once more before something that cannot be undone or reaches other devices.
  Future<void> _confirm(
    BuildContext context, {
    required String title,
    required String text,
    required String action,
    required String done,
    required Future<void> Function() onConfirm,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    return showAppSheet<void>(
      context,
      title: title,
      child: Builder(
        builder: (sheet) => ActionForm(
          label: action,
          look: Look.dark,
          onSubmit: () async {
            await onConfirm();
            if (sheet.mounted) Navigator.pop(sheet);
            messenger.showSnackBar(SnackBar(content: Text(done)));
          },
          after: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: AppButton('Cancel', look: Look.quiet, onPressed: () => Navigator.pop(sheet)),
          ),
          children: (_) => [Text(text, style: TextStyle(color: context.colors.onSurfaceVariant))],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final api = context.api;
    final user = api.session.user;
    if (user == null) return const Scaffold(); // Signing out; the router is about to leave.

    return AppPage(
      title: 'Account',
      onBack: () => context.canPop() ? context.pop() : context.go(homeOf(user)),
      footer: AppButton('Sign out', look: Look.dark, onPressed: api.logout),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        children: [
          Text(
            user.isStaff ? '${user.email}, ${user.role.name}' : user.email,
            style: TextStyle(color: context.colors.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          if (user.isStaff) ...[
            _Row('Check exit passes', leadsOn: true, onTap: () => context.go('/door')),
            _Row('Shop', leadsOn: true, onTap: () => context.go('/scan')),
          ],
          _Row('Change password', leadsOn: true, onTap: () => context.push('/account/password')),
          _Row(
            'Sign out on every device',
            onTap: () => _confirm(
              context,
              title: 'Sign out on every device?',
              text: 'You will need to sign in again on this one too.',
              action: 'Sign out everywhere',
              done: 'Signed out on every device.',
              onConfirm: api.logoutEverywhere,
            ),
          ),
          if (!user.isStaff)
            _Row(
              'Delete account',
              color: context.colors.error,
              onTap: () => _confirm(
                context,
                title: 'Delete your account?',
                text:
                    'You lose your receipts and any exit pass you have not used. '
                    'This cannot be undone.',
                action: 'Delete account',
                done: 'Your account is deleted.',
                onConfirm: api.deleteAccount,
              ),
            ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, {required this.onTap, this.leadsOn = false, this.color});

  final String label;
  final VoidCallback onTap;

  /// Shows an arrow, because it opens another page.
  final bool leadsOn;
  final Color? color;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.colors.outlineVariant)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: TextStyle(color: color)),
          ),
          if (leadsOn)
            Icon(LucideIcons.chevronRight, size: 20, color: context.colors.onSurfaceVariant),
        ],
      ),
    ),
  );
}
