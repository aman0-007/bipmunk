import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../data/api.dart';
import '../data/bag.dart';
import '../format.dart';
import 'theme.dart';

enum Look {
  /// One per screen: the thing most people came to do.
  main,
  dark,
  quiet,
}

class AppButton extends StatelessWidget {
  const AppButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.look = Look.main,
    this.trailing,
    this.isBusy = false,
  });

  final String label;

  /// Null turns the button off.
  final VoidCallback? onPressed;
  final Look look;

  /// Something at the end of the button, such as an amount.
  final String? trailing;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (background, foreground) = switch (look) {
      Look.main => (lime, ink),
      Look.dark => (colors.onSurface, colors.surface),
      Look.quiet => (Colors.transparent, colors.onSurface),
    };
    final style = context.text.labelLarge!.copyWith(color: foreground);
    return Opacity(
      opacity: onPressed == null || isBusy ? 0.5 : 1,
      child: TextButton(
        onPressed: isBusy ? null : onPressed,
        style: TextButton.styleFrom(
          backgroundColor: background,
          disabledBackgroundColor: background,
          foregroundColor: foreground,
          minimumSize: const Size(double.infinity, 56),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        child: Row(
          mainAxisAlignment: trailing == null
              ? MainAxisAlignment.center
              : MainAxisAlignment.spaceBetween,
          children: [
            if (isBusy) ...[
              SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: foreground),
              ),
              const SizedBox(width: 10),
            ],
            Flexible(
              child: Text(label, style: style, textAlign: TextAlign.center),
            ),
            if (trailing != null) Text(trailing!, style: style),
          ],
        ),
      ),
    );
  }
}

class AppIconButton extends StatelessWidget {
  const AppIconButton(this.icon, {super.key, required this.label, this.onPressed, this.color});

  final IconData icon;

  /// Read out by screen readers and shown on a long press.
  final String label;
  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) => IconButton(
    icon: Icon(icon),
    tooltip: label,
    onPressed: onPressed,
    color: color ?? context.colors.onSurface,
    constraints: const BoxConstraints.tightFor(width: 48, height: 48),
  );
}

/// How many of one product, with a button on each side.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.name,
    required this.quantity,
    this.isAtLimit = false,
    required this.onChanged,
  });

  final String name;
  final int quantity;

  /// Whether there are no more to add.
  final bool isAtLimit;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Transform.translate(
    // Lines the plus sign up with the edge of the page.
    offset: const Offset(14, 0),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppIconButton(
          LucideIcons.minus,
          label: 'One less $name',
          onPressed: () => onChanged(quantity - 1),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 24),
          child: Text('$quantity', style: context.text.titleMedium, textAlign: TextAlign.center),
        ),
        AppIconButton(
          LucideIcons.plus,
          label: 'One more $name',
          onPressed: isAtLimit ? null : () => onChanged(quantity + 1),
        ),
      ],
    ),
  );
}

/// A product with its price and quantity.
class BagRow extends StatelessWidget {
  const BagRow(this.item, {super.key, required this.onChanged});

  final BagItem item;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.product.name, style: context.text.titleMedium),
            Text(
              money(item.product.cents),
              style: TextStyle(color: context.colors.onSurfaceVariant),
            ),
            if (item.isAtLimit)
              Semantics(
                liveRegion: true,
                child: Text(
                  item.product.stock == 0 ? 'Out of stock' : 'Only ${item.product.stock} left',
                  style: TextStyle(color: context.colors.error),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(width: 16),
      QuantityStepper(
        name: item.product.name,
        quantity: item.quantity,
        isAtLimit: item.isAtLimit,
        onChanged: onChanged,
      ),
    ],
  );
}

/// One line of a sum: a label and an amount.
class SumLine extends StatelessWidget {
  const SumLine(this.label, this.value, {super.key, this.style});

  final String label;
  final String value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: Text(label, style: style)),
      const SizedBox(width: 16),
      Text(value, style: style),
    ],
  );
}

class AppField extends StatelessWidget {
  const AppField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.validator,
    this.keyboardType,
    this.autofillHints,
    this.isHidden = false,
    this.autofocus = false,
    this.end,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final bool isHidden;
  final bool autofocus;
  final Widget? end;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ExcludeSemantics(
        child: Text(label, style: context.text.bodySmall!.copyWith(fontWeight: FontWeight.w600)),
      ),
      const SizedBox(height: 6),
      Semantics(
        label: label,
        child: TextFormField(
          controller: controller,
          validator: validator ?? (value) => value!.trim().isEmpty ? 'Fill this in.' : null,
          keyboardType: keyboardType,
          autofillHints: autofillHints,
          obscureText: isHidden,
          autofocus: autofocus,
          autocorrect: false,
          enableSuggestions: false,
          textInputAction: onSubmitted == null ? TextInputAction.next : TextInputAction.done,
          onFieldSubmitted: (_) => onSubmitted?.call(),
          decoration: InputDecoration(helperText: hint, suffixIcon: end),
        ),
      ),
    ],
  );
}

class EmailField extends StatelessWidget {
  const EmailField({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) => AppField(
    label: 'Email',
    controller: controller,
    keyboardType: TextInputType.emailAddress,
    autofillHints: const [AutofillHints.username, AutofillHints.email],
    validator: (value) =>
        RegExp(r'^\S+@\S+$').hasMatch(value!.trim()) ? null : 'Enter your email address.',
  );
}

class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    this.label = 'Password',
    this.isNew = false,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final bool isNew;
  final VoidCallback? onSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _isHidden = true;

  @override
  Widget build(BuildContext context) => AppField(
    label: widget.label,
    controller: widget.controller,
    hint: widget.isNew ? 'At least 8 characters.' : null,
    isHidden: _isHidden,
    autofillHints: [widget.isNew ? AutofillHints.newPassword : AutofillHints.password],
    onSubmitted: widget.onSubmitted,
    validator: (value) => switch (value!.length) {
      0 => 'Enter your password.',
      < 8 when widget.isNew => 'Use at least 8 characters.',
      > 72 => 'Use at most 72 characters.',
      _ => null,
    },
    end: AppIconButton(
      _isHidden ? LucideIcons.eye : LucideIcons.eyeOff,
      label: _isHidden ? 'Show password' : 'Hide password',
      onPressed: () => setState(() => _isHidden = !_isHidden),
    ),
  );
}

/// Why something did not work, next to the button that was pressed.
class ErrorNote extends StatelessWidget {
  const ErrorNote(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Text(message, style: context.text.titleMedium!.copyWith(color: context.colors.error)),
  );
}

class Loading extends StatelessWidget {
  const Loading({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator(semanticsLabel: 'Loading'));
}

/// What a page shows in place of its content: nothing here, or something went wrong.
class Message extends StatelessWidget {
  const Message({super.key, this.picture, required this.title, this.text, this.action});

  final Widget? picture;
  final String title;
  final String? text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          if (picture != null) ...[picture!, const SizedBox(height: 24)],
          Text(title, style: context.text.titleLarge, textAlign: TextAlign.center),
          if (text != null) ...[
            const SizedBox(height: 4),
            Text(
              text!,
              style: TextStyle(color: context.colors.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    ),
  );
}

class LoadFailed extends StatelessWidget {
  const LoadFailed(this.error, {super.key, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Message(
    title: 'That did not load',
    text: errorText(error),
    action: AppButton('Try again', look: Look.quiet, onPressed: onRetry),
  );
}

/// Loads something, and shows it, a spinner or the reason it failed.
class Loader<T> extends StatefulWidget {
  const Loader({super.key, required this.load, this.changes, required this.builder});

  final Future<T> Function() load;

  /// Loads again each time this says that something changed.
  final Listenable? changes;

  /// [reload] loads again while the old data stays on the screen.
  final Widget Function(BuildContext context, T data, Future<void> Function() reload) builder;

  @override
  State<Loader<T>> createState() => _LoaderState<T>();
}

class _LoaderState<T> extends State<Loader<T>> {
  T? _data;
  Object? _error;

  @override
  void initState() {
    super.initState();
    widget.changes?.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    widget.changes?.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final data = await widget.load();
      if (mounted) {
        setState(() {
          _data = data;
          _error = null;
        });
      }
    } catch (error) {
      if (mounted) setState(() => _error = error);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error case final error?) {
      return LoadFailed(
        error,
        onRetry: () {
          setState(() {
            _error = null;
            _data = null;
          });
          _load();
        },
      );
    }
    if (_data case final data?) return widget.builder(context, data, _load);
    return const Loading();
  }
}

/// The shape of most pages: a heading, content, and a button that stays at the bottom.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    this.title,
    this.onBack,
    this.end,
    this.footer,
    this.background,
    required this.child,
  });

  final String? title;
  final VoidCallback? onBack;

  /// An icon button at the top right.
  final Widget? end;
  final Widget? footer;
  final Color? background;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: background,
    body: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (onBack != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: AppIconButton(LucideIcons.chevronLeft, label: 'Back', onPressed: onBack),
              ),
            ),
          if (title != null || end != null)
            Padding(
              padding: EdgeInsets.fromLTRB(24, onBack == null ? 16 : 4, 12, 8),
              child: Row(
                children: [
                  Expanded(
                    child: title == null
                        ? const SizedBox(height: 48)
                        : Padding(
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            child: Semantics(
                              header: true,
                              child: Text(title!, style: context.text.headlineLarge),
                            ),
                          ),
                  ),
                  ?end,
                ],
              ),
            ),
          Expanded(child: child),
          if (footer != null)
            Padding(padding: const EdgeInsets.fromLTRB(24, 12, 24, 20), child: footer),
        ],
      ),
    ),
  );
}

/// A panel that comes up from the bottom.
Future<T?> showAppSheet<T>(BuildContext context, {required String title, required Widget child}) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(24, 12, 24, 24 + MediaQuery.viewInsetsOf(context).bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(title, style: context.text.titleLarge),
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(12, 0),
                    child: AppIconButton(
                      LucideIcons.x,
                      label: 'Close',
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              child,
            ],
          ),
        ),
      ),
    );

/// Runs one action at a time and shows why it failed. Used by forms and confirmations.
class ActionForm extends StatefulWidget {
  const ActionForm({
    super.key,
    required this.label,
    required this.onSubmit,
    this.look = Look.main,
    this.after,
    required this.children,
  });

  final String label;
  final Future<void> Function() onSubmit;
  final Look look;
  final Widget? after;

  /// Built with a function that submits the form, for the last field's keyboard button.
  final List<Widget> Function(VoidCallback submit) children;

  @override
  State<ActionForm> createState() => _ActionFormState();
}

class _ActionFormState extends State<ActionForm> {
  final _form = GlobalKey<FormState>();
  bool _isBusy = false;
  String? _error;

  Future<void> _submit() async {
    if (_isBusy || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _isBusy = true;
      _error = null;
    });
    try {
      await widget.onSubmit();
    } catch (error) {
      if (mounted) setState(() => _error = errorText(error));
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: AutofillGroup(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final child in widget.children(_submit)) ...[child, const SizedBox(height: 20)],
          if (_error case final error?) ...[ErrorNote(error), const SizedBox(height: 20)],
          AppButton(widget.label, look: widget.look, isBusy: _isBusy, onPressed: _submit),
          ?widget.after,
        ],
      ),
    ),
  );
}

void showNote(BuildContext context, String message) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(message)));

/// Asks once more before something that cannot be undone or reaches other people.
Future<void> showConfirm(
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

/// One line in a list of things to do.
class LinkRow extends StatelessWidget {
  const LinkRow(
    this.label, {
    super.key,
    this.icon,
    required this.onTap,
    this.leadsOn = false,
    this.color,
  });

  final String label;
  final IconData? icon;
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
          if (icon != null) ...[Icon(icon, size: 22, color: color), const SizedBox(width: 14)],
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
