import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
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
        ],
      ),
    );
  }
}
