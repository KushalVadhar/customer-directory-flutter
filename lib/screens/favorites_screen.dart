import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/preferences.dart';
import '../widgets/customer_tile.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});
  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final matches = context.watch<Preferences>().matching(query);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 660),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
                  child: TextField(
                    onChanged: (value) => setState(() => query = value),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: colors.surface,
                      prefixIcon: const Icon(Icons.search),
                      hintText: 'Search by name or company',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Row(
                    children: [
                      Icon(
                        Icons.offline_pin_outlined,
                        color: colors.primary,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      const Expanded(child: Text('Available offline')),
                    ],
                  ),
                ),
                Expanded(
                  child: matches.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              query.trim().isEmpty
                                  ? 'Tap the star on a customer to save their profile here.'
                                  : 'No matching favorites',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          itemCount: matches.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (_, i) => CustomerTile(
                            matches[i],
                            key: ValueKey(matches[i].id),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
