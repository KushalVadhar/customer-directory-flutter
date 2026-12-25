import 'package:flutter/material.dart';
import '../models/customer.dart';
import '../widgets/portrait.dart';

class CustomerScreen extends StatelessWidget {
  const CustomerScreen(this.customer, {super.key});
  final Customer customer;
  @override
  Widget build(BuildContext context) {
    final c = customer;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Customer details')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: SelectionArea(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Center(child: Portrait(c, size: 96)),
                  const SizedBox(height: 16),
                  Text(
                    c.name,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  for (final group in [
                    [
                      (Icons.mail_outline, 'Email', c.email),
                      (Icons.phone_outlined, 'Phone', c.phone),
                      (Icons.location_on_outlined, 'Address', c.address),
                    ],
                    [
                      (Icons.business, 'Company', c.company),
                      (Icons.badge_outlined, 'Job title', c.title),
                    ],
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Material(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(22),
                        child: Column(
                          children: [
                            for (final (icon, label, value) in group)
                              ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 5,
                                ),
                                leading: Icon(
                                  icon,
                                  color: theme.colorScheme.primary,
                                ),
                                title: Text(
                                  label,
                                  style: theme.textTheme.labelMedium,
                                ),
                                subtitle: Text(
                                  value.isEmpty ? 'Unavailable' : value,
                                  style: theme.textTheme.bodyLarge,
                                ),
                              ),
                          ],
                        ),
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
