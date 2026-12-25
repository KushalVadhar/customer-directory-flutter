import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/directory.dart';
import '../widgets/customer_tile.dart';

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
      body: SafeArea(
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
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 26, 20, 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Customers',
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -1,
                                ),
                              ),
                            ),
                            IconButton.filledTonal(
                              tooltip: 'Refresh',
                              onPressed: state.busy ? null : state.refresh,
                              icon: const Icon(Icons.refresh),
                            ),
                          ],
                        ),
                      ),
                    ),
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
                            fillColor: colors.surface,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (state.cached || (empty && state.error != null))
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
                                : state.error != null && !state.cached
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
    padding: const EdgeInsets.symmetric(horizontal: 20),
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
  double get minExtent => 80;
  @override
  double get maxExtent => minExtent;
  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => ColoredBox(
    color: Theme.of(context).scaffoldBackgroundColor,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Center(child: field),
    ),
  );
  @override
  bool shouldRebuild(_SearchHeader oldDelegate) => field != oldDelegate.field;
}
