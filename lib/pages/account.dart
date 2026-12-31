import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../config.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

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
          const SizedBox(height: 24),
          Text('Theme', style: context.text.titleMedium),
          const SizedBox(height: 10),
          const _ThemeChoice(),
          const SizedBox(height: 16),
          LinkRow('Change password', leadsOn: true, onTap: () => context.push('/account/password')),
          LinkRow(
            'Sign out on every device',
            onTap: () => showConfirm(
              context,
              title: 'Sign out on every device?',
              text: 'You will need to sign in again on this one too.',
              action: 'Sign out everywhere',
              done: 'Signed out on every device.',
              onConfirm: api.logoutEverywhere,
            ),
          ),
          if (!user.isStaff)
            LinkRow(
              'Delete account',
              color: context.colors.error,
              onTap: () => showConfirm(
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
          const SizedBox(height: 24),
          Text(
            appVersion.isEmpty ? 'Development version' : 'Version $appVersion',
            style: context.text.bodySmall!.copyWith(color: context.colors.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Light, dark, or the same as the phone.
class _ThemeChoice extends StatelessWidget {
  const _ThemeChoice();

  @override
  Widget build(BuildContext context) {
    final settings = context.settings;
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListenableBuilder(
        listenable: settings,
        builder: (context, _) => Row(
          children: [
            for (final (mode, icon, label) in const [
              (ThemeMode.system, LucideIcons.smartphone, 'System'),
              (ThemeMode.light, LucideIcons.sun, 'Light'),
              (ThemeMode.dark, LucideIcons.moon, 'Dark'),
            ])
              Expanded(
                child: _choice(context, icon, label, settings.theme == mode, () {
                  settings.theme = mode;
                }),
              ),
          ],
        ),
      ),
    );
  }

  Widget _choice(
    BuildContext context,
    IconData icon,
    String label,
    bool isChosen,
    VoidCallback onTap,
  ) {
    final color = isChosen ? context.colors.surface : context.colors.onSurface;
    return Semantics(
      button: true,
      selected: isChosen,
      inMutuallyExclusiveGroup: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: BoxDecoration(
            color: isChosen ? context.colors.onSurface : null,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  style: context.text.bodySmall!.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
