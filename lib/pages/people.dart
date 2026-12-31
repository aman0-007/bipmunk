import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../data/models.dart';
import '../ui/store.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

/// Chooses who works at the door.
class PeoplePage extends StatefulWidget {
  const PeoplePage({super.key});

  @override
  State<PeoplePage> createState() => _PeoplePageState();
}

class _PeoplePageState extends State<PeoplePage> {
  final _email = TextEditingController();
  UserRole _role = UserRole.staff;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final email = _email.text.trim();
    await context.api.setRole(email, _role);
    if (!mounted) return;
    showNote(context, '$email is now ${_role == UserRole.staff ? 'staff' : 'a shopper'}.');
    _email.clear();
  }

  @override
  Widget build(BuildContext context) => AppPage(
    title: 'People',
    onBack: () => context.canPop() ? context.pop() : context.go('/dashboard'),
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: ActionForm(
        label: 'Save',
        onSubmit: _save,
        children: (_) => [
          Text(
            'Choose who can check exit passes at the door. They need an account first.',
            style: TextStyle(color: context.colors.onSurfaceVariant),
          ),
          EmailField(controller: _email),
          ChoiceRow(
            padding: EdgeInsets.zero,
            value: _role,
            choices: const {UserRole.staff: 'Staff', UserRole.shopper: 'Shopper'},
            onChanged: (role) => setState(() => _role = role),
          ),
          Text(
            '${_role == UserRole.staff ? 'They can check passes and look up products.' : 'They can only shop.'} '
            'The change signs them out, so they need to sign in again.',
            style: TextStyle(color: context.colors.onSurfaceVariant),
          ),
        ],
      ),
    ),
  );
}
