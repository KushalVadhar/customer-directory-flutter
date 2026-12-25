import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/directory.dart';
import '../widgets/customer_tile.dart';

import '../widgets/palette.dart';
import '../providers/preferences.dart';
import '../widgets/favorite_button.dart';
import 'favorites_screen.dart';

class DirectoryScreen extends StatefulWidget {
  const DirectoryScreen({super.key});
  @override
  State<DirectoryScreen> createState() => _DirectoryScreenState();
}

class _DirectoryScreenState extends State<DirectoryScreen> {
  final search = TextEditingController();
  final scroll = ScrollController();

  @override
  void dispose() {
    search.dispose();
    scroll.dispose();
    super.dispose();
  }

  void change(String value) {
    if (scroll.hasClients) scroll.jumpTo(0);
    context.read<Directory>().search(value);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<Directory>();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final empty = state.items.isEmpty;
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 0,
        flexibleSpace: const DecoratedBox(
          decoration: BoxDecoration(gradient: tide),
        ),
        backgroundColor: ink,
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: RefreshIndicator(
              onRefresh: state.refresh,
              child: NotificationListener<ScrollUpdateNotification>(
                onNotification: (event) {
                  if (event.metrics.axis == Axis.vertical &&
                      event.metrics.extentAfter < 300) {
                    state.next();
                  }
                  return false;
                },
                child: CustomScrollView(
                  controller: scroll,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    _DirectoryHeader(state),
                    SliverPersistentHeader(
                      pinned: true,
                      delegate: _SearchHeader(
                        TextField(
                          controller: search,
                          onChanged: change,
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            hintText: 'Search by name',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: search.text.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'Clear search',
                                    onPressed: () {
                                      search.clear();
                                      change('');
                                    },
                                    icon: const Icon(Icons.close),
                                  ),
                            filled: true,
                            fillColor: theme.brightness == Brightness.dark
                                ? const Color(0xff1a393b)
                                : colors.surface,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                    ),
                    _ResultsBar(state),
                    if (state.cached ||
                        (state.error != null && !state.pageError))
                      SliverToBoxAdapter(
                        child: _Notice(
                          state.error ?? 'Offline • Showing saved customers',
                          state.retry,
                        ),
                      ),
                    if (empty && state.error == null)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: state.busy
                              ? const CircularProgressIndicator()
                              : Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.person_search_outlined,
                                      size: 48,
                                      color: colors.primary,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'No customers found',
                                      style: theme.textTheme.titleLarge,
                                    ),
                                    if (state.query.isNotEmpty)
                                      TextButton(
                                        onPressed: () {
                                          search.clear();
                                          change('');
                                        },
                                        child: const Text('Show all customers'),
                                      ),
                                  ],
                                ),
                        ),
                      ),
                    if (!empty) ...[
                      SliverLayoutBuilder(
                        builder: (context, constraints) {
                          final columns = constraints.crossAxisExtent >= 740
                              ? 2
                              : 1;
                          return SliverList.builder(
                            // Recreate failed image streams when reconnecting.
                            key: ValueKey(state.cached),
                            itemCount: (state.items.length / columns).ceil(),
                            itemBuilder: (context, index) => Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              child: Row(
                                children: [
                                  for (
                                    int i = index * columns;
                                    i < (index + 1) * columns;
                                    i++
                                  )
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 5,
                                        ),
                                        child: i < state.items.length
                                            ? CustomerTile(state.items[i])
                                            : const SizedBox.shrink(),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Center(
                            child: state.busy
                                ? const CircularProgressIndicator()
                                : state.pageError
                                ? _Notice(state.error!, state.retry)
                                : state.hasMore
                                ? TextButton(
                                    onPressed: state.next,
                                    child: const Text('Load more'),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice(this.message, this.retry);
  final String message;
  final VoidCallback retry;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
    child: Row(
      children: [
        Expanded(child: Text(message)),
        TextButton(onPressed: retry, child: const Text('Retry')),
      ],
    ),
  );
}

class _SearchHeader extends SliverPersistentHeaderDelegate {
  const _SearchHeader(this.field);
  final Widget field;
  @override
  double get minExtent => 88;
  @override
  double get maxExtent => minExtent;
  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => Container(
    decoration: const BoxDecoration(
      gradient: tide,
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Center(child: field),
    ),
  );
  @override
  bool shouldRebuild(_SearchHeader oldDelegate) => field != oldDelegate.field;
}

class _ResultsBar extends StatelessWidget {
  const _ResultsBar(this.state);
  final Directory state;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final empty = state.items.isEmpty;
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 18, 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    state.cached
                        ? 'Offline copy'
                        : state.query.isEmpty
                        ? 'All customers'
                        : 'Search results',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (!empty)
                    Text(
                      '${state.items.length} of ${state.total}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: theme.brightness == Brightness.dark
                    ? const Color(0xff42341d)
                    : const Color(0xffffedc5),
                foregroundColor: theme.brightness == Brightness.dark
                    ? gold
                    : const Color(0xff764300),
              ),
              onPressed: () {
                FocusScope.of(context).unfocus();
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const FavoritesScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.star_rounded, size: 20),
              label: const Text('Favorites'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DirectoryHeader extends StatelessWidget {
  const _DirectoryHeader(this.state);
  final Directory state;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SliverToBoxAdapter(
      child: DecoratedBox(
        decoration: const BoxDecoration(gradient: tide),
        child: ClipRect(
          child: CustomPaint(
            painter: const Waves(),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 12, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.contacts_rounded, color: mint, size: 21),
                      const SizedBox(width: 9),
                      const Expanded(
                        child: Text(
                          'DIRECTORY',
                          style: TextStyle(
                            color: mint,
                            letterSpacing: 2.4,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      PopupMenuButton<ThemeMode>(
                        tooltip: 'Appearance',
                        icon: const Icon(
                          Icons.contrast_rounded,
                          color: Colors.white,
                        ),
                        onSelected: (mode) async {
                          final ok = await context.read<Preferences>().setMode(
                            mode,
                          );
                          if (!ok && context.mounted) {
                            showStorageError(context);
                          }
                        },
                        itemBuilder: (context) => [
                          for (final mode in ThemeMode.values)
                            CheckedPopupMenuItem(
                              value: mode,
                              checked: context.read<Preferences>().mode == mode,
                              child: Text(switch (mode) {
                                ThemeMode.system => 'System',
                                ThemeMode.light => 'Light',
                                ThemeMode.dark => 'Dark',
                              }),
                            ),
                        ],
                      ),
                      IconButton(
                        tooltip: 'Refresh',
                        color: Colors.white,
                        disabledColor: Colors.white54,
                        onPressed: state.busy ? null : state.refresh,
                        icon: const Icon(Icons.refresh_rounded),
                      ),
                    ],
                  ),
                  Text(
                    'Customers',
                    style: theme.textTheme.headlineLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                    ),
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
