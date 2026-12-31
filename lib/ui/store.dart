import 'package:material_ui/material_ui.dart';

import '../app.dart';
import 'theme.dart';
import 'widgets.dart';

/// A long list that loads its next page when the end comes into view, and loads again when an admin
/// changes something in the store.
class PagedList<T> extends StatefulWidget {
  const PagedList({
    super.key,
    this.query,
    required this.load,
    required this.empty,
    required this.builder,
  });

  /// What the list is about, such as a search. A new one starts from the first page.
  final Object? query;

  /// Loads one page, counted from one, and says whether there are more.
  final Future<(List<T>, bool)> Function(int page) load;
  final Widget empty;
  final Widget Function(BuildContext context, T item) builder;

  @override
  State<PagedList<T>> createState() => _PagedListState<T>();
}

class _PagedListState<T> extends State<PagedList<T>> {
  final _scroll = ScrollController();
  late final _changes = context.api.storeChanges;

  List<T>? _items;
  Object? _error;
  int _pages = 0;
  bool _hasMore = true;
  bool _isLoading = false;

  /// Goes up with each new list, so that a late answer to an earlier one is dropped.
  int _list = 0;

  @override
  void initState() {
    super.initState();
    _changes.addListener(_onChange);
    _load();
  }

  @override
  void didUpdateWidget(PagedList<T> old) {
    super.didUpdateWidget(old);
    if (old.query != widget.query) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) _scroll.jumpTo(0);
      });
      _restart();
    }
  }

  @override
  void dispose() {
    _changes.removeListener(_onChange);
    _scroll.dispose();
    super.dispose();
  }

  /// Keeps as many pages as there were, so that the list does not jump.
  void _onChange() => _restart(pages: _pages);

  /// Loads from the start while the old list stays on the screen.
  Future<void> _restart({int pages = 1}) {
    _list++;
    _isLoading = false;
    return _load(from: 1, to: pages < 1 ? 1 : pages);
  }

  Future<void> _load({int? from, int? to}) async {
    if (_isLoading) return;
    _isLoading = true;
    final list = _list;
    final first = from ?? _pages + 1;
    try {
      final loaded = <T>[];
      var page = first;
      var hasMore = true;
      for (; hasMore && page <= (to ?? first); page++) {
        final (items, more) = await widget.load(page);
        if (!mounted || list != _list) return;
        loaded.addAll(items);
        hasMore = more;
      }
      setState(() {
        _items = first == 1 ? loaded : [..._items!, ...loaded];
        _pages = page - 1;
        _hasMore = hasMore;
        _error = null;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted || list != _list) return;
      setState(() {
        if (first == 1) {
          _items = null;
          _pages = 0;
          _hasMore = true;
        }
        _error = error;
        _isLoading = false;
      });
    }
  }

  void _retry() {
    setState(() => _error = null);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    if (items == null) {
      return _error == null ? const Loading() : LoadFailed(_error!, onRetry: _retry);
    }
    if (items.isEmpty) return widget.empty;
    return RefreshIndicator(
      onRefresh: _restart,
      color: ink,
      backgroundColor: lime,
      child: ListView.separated(
        controller: _scroll,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        itemCount: items.length + (_hasMore ? 1 : 0),
        separatorBuilder: (_, _) => const Divider(),
        itemBuilder: (context, index) {
          if (index < items.length) return widget.builder(context, items[index]);
          if (_error case final error?) {
            return SizedBox(height: 240, child: LoadFailed(error, onRetry: _retry));
          }
          // The end of the list is on the screen, so the next page is needed.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _load();
          });
          return const Padding(padding: EdgeInsets.all(24), child: Loading());
        },
      ),
    );
  }
}

/// Choices in one row that scrolls sideways, such as the filter above a list.
class ChoiceRow<T> extends StatelessWidget {
  const ChoiceRow({
    super.key,
    required this.value,
    required this.choices,
    required this.onChanged,
    this.padding = const EdgeInsets.symmetric(horizontal: 24),
  });

  final T value;
  final Map<T, String> choices;
  final ValueChanged<T> onChanged;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: padding,
    child: Row(
      spacing: 8,
      children: [
        for (final MapEntry(key: choice, value: label) in choices.entries)
          Semantics(
            button: true,
            selected: choice == value,
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => onChanged(choice),
              child: Container(
                constraints: const BoxConstraints(minHeight: 48),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: choice == value ? context.colors.onSurface : null,
                  border: Border.all(
                    color: choice == value ? context.colors.onSurface : context.colors.outline,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(
                    label,
                    style: context.text.bodySmall!.copyWith(
                      fontWeight: FontWeight.w600,
                      color: choice == value ? context.colors.surface : null,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// A label that can be switched on and off.
class AppSwitch extends StatelessWidget {
  const AppSwitch(this.label, {super.key, this.text, required this.isOn, required this.onChanged});

  final String label;
  final String? text;
  final bool isOn;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: InkWell(
      onTap: () => onChanged(!isOn),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: context.text.titleMedium),
                if (text != null)
                  Text(
                    text!,
                    style: context.text.bodySmall!.copyWith(color: context.colors.onSurfaceVariant),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Switch(
            value: isOn,
            onChanged: onChanged,
            thumbColor: WidgetStatePropertyAll(isOn ? ink : context.colors.outline),
            activeTrackColor: lime,
            inactiveTrackColor: context.colors.surfaceContainer,
            trackOutlineColor: WidgetStatePropertyAll(isOn ? lime : context.colors.outline),
          ),
        ],
      ),
    ),
  );
}

/// A label on the left and its value on the right, with a line below.
class DetailLine extends StatelessWidget {
  const DetailLine(this.label, this.value, {super.key, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 14),
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: context.colors.outlineVariant)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: context.colors.onSurfaceVariant)),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: context.text.titleMedium!.copyWith(color: color),
          ),
        ),
      ],
    ),
  );
}
