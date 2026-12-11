import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/models.dart';
import '../state/session.dart';
import '../theme.dart';
import 'ui.dart';

typedef PageLoader<T> = Future<PageOf<T>> Function(int page);

/// Loads a paged API list and keeps loading as the person scrolls. It reloads
/// on its own when the query changes or something is saved.
class PagedController<T> extends ChangeNotifier {
  PagedController(this._loader);
  PageLoader<T> _loader;

  final List<T> items = [];
  int total = 0;
  bool loading = false;
  bool _more = true;
  Object? error;
  int _generation = 0;

  bool get initialLoading => loading && items.isEmpty;

  void replaceLoader(PageLoader<T> loader) {
    _loader = loader;
    refresh();
  }

  Future<void> refresh() async {
    _generation++;
    items.clear();
    _more = true;
    error = null;
    total = 0;
    notifyListeners();
    await loadMore();
  }

  int _page = 0;

  Future<void> loadMore() async {
    if (loading && items.isNotEmpty) return;
    if (!_more) return;
    final generation = _generation;
    if (items.isEmpty) _page = 0;
    loading = true;
    notifyListeners();
    try {
      final page = await _loader(_page + 1);
      if (generation != _generation) return;
      _page = page.currentPage;
      items.addAll(page.items);
      total = page.total;
      _more = page.hasMore;
      error = null;
    } catch (e) {
      if (generation != _generation) return;
      error = e;
    } finally {
      if (generation == _generation) {
        loading = false;
        notifyListeners();
      }
    }
  }
}

/// The list part of a screen: skeleton, error, empty message or rows.
class PagedSliver<T> extends StatelessWidget {
  const PagedSliver({super.key, required this.controller, required this.itemBuilder, required this.empty});
  final PagedController<T> controller;
  final Widget Function(BuildContext, T) itemBuilder;
  final Message empty;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (controller.initialLoading) return const SliverToBoxAdapter(child: ListSkeleton());
        if (controller.error != null && controller.items.isEmpty) {
          return SliverToBoxAdapter(child: Message.error(controller.error!, controller.refresh));
        }
        if (controller.items.isEmpty) return SliverToBoxAdapter(child: empty);
        return SliverList.builder(
          itemCount: controller.items.length + 1,
          itemBuilder: (context, index) {
            if (index == controller.items.length) {
              if (controller.loading) {
                return const Padding(padding: EdgeInsets.all(24), child: Center(child: CupertinoActivityIndicator()));
              }
              return const SizedBox(height: 8);
            }
            if (index >= controller.items.length - 5) {
              scheduleMicrotask(controller.loadMore);
            }
            return itemBuilder(context, controller.items[index]);
          },
        );
      },
    );
  }
}

/// A search box value that settles 300 ms after the last keystroke.
class Debouncer {
  Timer? _timer;
  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 300), action);
  }

  void dispose() => _timer?.cancel();
}

/// Reloads a screen when the session's revision moves (a save, a project switch).
mixin ReloadOnChange<W extends StatefulWidget> on State<W> {
  int _seen = -1;

  void reload();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final revision = context.watch<Session>().revision;
    if (_seen != -1 && revision != _seen) reload();
    _seen = revision;
  }
}

/// A divider between list rows that lines up with the text, not the artwork.
class RowDivider extends StatelessWidget {
  const RowDivider({super.key, this.indent = 86});
  final double indent;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: EdgeInsets.only(left: indent), child: Divider(height: 0.5, thickness: 0.5, color: context.palette.separator));
}

/// Shows "42 cases" under the filters.
class CountLine extends StatelessWidget {
  const CountLine({super.key, required this.controller, required this.noun});
  final PagedController controller;
  final String noun;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: controller,
        builder: (context, _) => Padding(
          padding: const EdgeInsets.fromLTRB(gutter, 14, gutter, 6),
          child: T(controller.initialLoading ? ' ' : '${controller.total} $noun${controller.total == 1 ? '' : 's'}',
              style: Font.footnote, color: context.palette.secondary),
        ),
      );
}
