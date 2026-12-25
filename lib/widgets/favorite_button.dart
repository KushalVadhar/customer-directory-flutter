import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/customer.dart';
import '../providers/preferences.dart';
import 'palette.dart';

class FavoriteButton extends StatelessWidget {
  const FavoriteButton(this.customer, {this.onHeader = false, super.key});
  final Customer customer;
  final bool onHeader;
  @override
  Widget build(BuildContext context) {
    final saved = context.select<Preferences, bool>(
      (p) => p.contains(customer.id),
    );
    final colors = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: saved ? 'Remove from favorites' : 'Add to favorites',
      onPressed: () async {
        final ok = await context.read<Preferences>().toggle(customer);
        if (!ok && context.mounted) showStorageError(context);
      },
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: Icon(
          saved ? Icons.star_rounded : Icons.star_outline_rounded,
          key: ValueKey(saved),
          size: 28,
          color: saved
              ? (onHeader || colors.brightness == Brightness.dark
                    ? gold
                    : const Color(0xffbf7300))
              : onHeader
              ? Colors.white
              : colors.outline,
        ),
      ),
    );
  }
}

void showStorageError(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Could not save changes to this device.')),
  );
}
