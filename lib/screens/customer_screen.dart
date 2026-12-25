import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/customer.dart';
import '../widgets/portrait.dart';
import '../widgets/palette.dart';
import '../widgets/favorite_button.dart';
import 'package:url_launcher/url_launcher.dart';

class CustomerScreen extends StatelessWidget {
  const CustomerScreen(this.customer, {super.key});
  final Customer customer;

  @override
  Widget build(BuildContext context) {
    final c = customer;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: ink,
        foregroundColor: Colors.white,
        centerTitle: true,
        actions: [FavoriteButton(c, onHeader: true)],
        title: const Text(
          'Customer details',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: SelectionArea(
          child: ListView(
            children: [
              Container(
                decoration: const BoxDecoration(
                  gradient: ocean,
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(30),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 18),
                child: Column(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: mint, width: 2),
                      ),
                      padding: const EdgeInsets.all(5),
                      child: Hero(tag: c.id, child: Portrait(c, size: 76)),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      c.name,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (c.title.isNotEmpty)
                      Text(
                        c.title,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(color: mint),
                      ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        if (c.phone.isNotEmpty)
                          _Action(
                            'Call',
                            Icons.phone_outlined,
                            Uri(
                              scheme: 'tel',
                              path: c.phone.replaceAll(RegExp(r'[^0-9+]'), ''),
                            ),
                          ),
                        if (c.email.isNotEmpty)
                          _Action(
                            'Email',
                            Icons.mail_outline,
                            Uri(scheme: 'mailto', path: c.email),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              _ProfileFields(c),
            ],
          ),
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action(this.label, this.icon, this.uri);
  final String label;
  final IconData icon;
  final Uri uri;
  @override
  Widget build(BuildContext context) => FilledButton.icon(
    style: FilledButton.styleFrom(backgroundColor: mint, foregroundColor: ink),
    icon: Icon(icon, size: 18),
    label: Text(label),
    onPressed: () async {
      bool opened = false;
      try {
        opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {
        opened = false;
      }
      if (!opened && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No compatible app found. Copy the details below.'),
          ),
        );
      }
    },
  );
}

class _ProfileFields extends StatelessWidget {
  const _ProfileFields(this.c);
  final Customer c;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (heading, fields) in [
                (
                  'Contact information',
                  [
                    (Icons.mail_outline_rounded, 'Email', c.email),
                    (Icons.phone_outlined, 'Phone', c.phone),
                    (Icons.location_on_outlined, 'Address', c.address),
                  ],
                ),
                (
                  'Employment',
                  [
                    (Icons.business_rounded, 'Company', c.company),
                    (Icons.badge_outlined, 'Job title', c.title),
                  ],
                ),
              ]) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 22, 0, 10),
                  child: Text(
                    heading,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Material(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(22),
                  child: Column(
                    children: [
                      for (final (i, (icon, label, value))
                          in fields.indexed) ...[
                        if (i > 0)
                          Divider(
                            indent: 68,
                            endIndent: 18,
                            height: 1,
                            color: theme.colorScheme.outlineVariant.withValues(
                              alpha: .5,
                            ),
                          ),
                        ListTile(
                          contentPadding: const EdgeInsets.fromLTRB(
                            16,
                            5,
                            6,
                            5,
                          ),
                          leading: CircleAvatar(
                            radius: 18,
                            backgroundColor: theme.colorScheme.primary
                                .withValues(alpha: .1),
                            child: Icon(
                              icon,
                              size: 20,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          title: Text(
                            label,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          subtitle: Text(
                            value.isEmpty ? 'Unavailable' : value,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          trailing: value.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: 'Copy $label',
                                  icon: const Icon(
                                    Icons.copy_rounded,
                                    size: 18,
                                  ),
                                  onPressed: () async {
                                    await Clipboard.setData(
                                      ClipboardData(text: value),
                                    );
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                        ..hideCurrentSnackBar()
                                        ..showSnackBar(
                                          SnackBar(
                                            content: Text('$label copied'),
                                            duration: const Duration(
                                              seconds: 1,
                                            ),
                                          ),
                                        );
                                    }
                                  },
                                ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
