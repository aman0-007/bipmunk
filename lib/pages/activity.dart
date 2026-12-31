import 'dart:convert';

import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../data/models.dart';
import '../format.dart';
import '../ui/store.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

const _actions = {
  'payment.succeeded': 'Order paid',
  'payment.failed': 'Payment failed',
  'payment.cancelled': 'Payment cancelled',
  'payment.amount_mismatch': 'Payment had the wrong amount',
  'payment.succeeded_after_cancel': 'Payment arrived after the order was cancelled',
  'order.exit_verified': 'Exit pass checked',
  'order.refunded': 'Order refunded',
  'order.cancelled_by_admin': 'Order cancelled',
  'product.created': 'Product added',
  'product.updated': 'Product changed',
  'product.stock_adjusted': 'Stock changed',
  'product.deleted': 'Product removed',
  'user.registered': 'Account created',
  'user.role_changed': 'Role changed',
  'user.anonymized': 'Account deleted',
  'auth.login_succeeded': 'Signed in',
  'auth.login_failed': 'Sign-in failed',
  'auth.login_locked': 'Account locked after failed sign-ins',
  'auth.logout_all': 'Signed out on every device',
  'auth.password_changed': 'Password changed',
  'auth.password_change_failed': 'Password change failed',
  'auth.password_reset_requested': 'Password reset asked for',
  'auth.password_reset_completed': 'Password reset',
  'auth.refresh_reuse_detected': 'Old session reused, so it was ended',
};

/// "NewStock" becomes "New stock".
String _words(String key) {
  final spaced = key
      .replaceAllMapped(RegExp('([a-z])([A-Z])'), (match) => '${match[1]} ${match[2]}')
      .toLowerCase();
  return spaced.isEmpty ? spaced : spaced[0].toUpperCase() + spaced.substring(1);
}

String _plain(Object value) => switch (value) {
  true => 'yes',
  false => 'no',
  _ => '$value'.replaceAll('_', ' '),
};

/// The details in words, without ids.
String describeDetails(String? details) {
  if (details == null) return '';
  try {
    final fields = jsonDecode(details) as Map<String, dynamic>;
    return [
      for (final MapEntry(:key, :value) in fields.entries)
        if (value != null && !RegExp(r'(id|reference)$', caseSensitive: false).hasMatch(key))
          '${_words(key)}: ${_plain(value as Object)}',
    ].join(', ');
  } catch (_) {
    return details;
  }
}

/// What happened in the store, newest first.
class ActivityPage extends StatefulWidget {
  const ActivityPage({super.key});

  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage> {
  String _action = '';

  Future<void> _choose() async {
    final action = await showAppSheet<String>(
      context,
      title: 'Show',
      child: Builder(
        builder: (sheet) => Column(
          children: [
            for (final MapEntry(key: action, value: label) in {
              '': 'Everything',
              ..._actions,
            }.entries)
              LinkRow(
                label,
                icon: action == _action ? LucideIcons.check : null,
                onTap: () => Navigator.pop(sheet, action),
              ),
          ],
        ),
      ),
    );
    if (action != null && mounted) setState(() => _action = action);
  }

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'Activity',
    onBack: () => context.canPop() ? context.pop() : context.go('/dashboard'),
    end: AppIconButton(LucideIcons.listFilter, label: 'Choose what to show', onPressed: _choose),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_actions[_action] case final label?)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 12, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Only: $label',
                    style: TextStyle(color: context.colors.onSurfaceVariant),
                  ),
                ),
                AppIconButton(
                  LucideIcons.x,
                  label: 'Show everything',
                  onPressed: () => setState(() => _action = ''),
                ),
              ],
            ),
          ),
        Expanded(
          child: PagedList(
            query: _action,
            load: (page) => context.api.getActivity(action: _action, page: page),
            empty: const Message(title: 'Nothing here yet'),
            builder: (_, activity) => _ActivityRow(activity),
          ),
        ),
      ],
    ),
  );
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow(this.activity);

  final Activity activity;

  @override
  Widget build(BuildContext context) {
    final quiet = context.text.bodySmall!.copyWith(color: context.colors.onSurfaceVariant);
    final details = describeDetails(activity.details);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(_actions[activity.action] ?? activity.action, style: context.text.titleMedium),
          if (details.isNotEmpty) Text(details, style: quiet),
          Text(dayAndTime(activity.createdAt), style: quiet),
        ],
      ),
    );
  }
}
