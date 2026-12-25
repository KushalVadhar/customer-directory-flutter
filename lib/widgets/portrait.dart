import 'package:flutter/material.dart';
import '../models/customer.dart';

class Portrait extends StatelessWidget {
  const Portrait(this.customer, {this.size = 52, super.key});
  final Customer customer;
  final double size;
  @override
  Widget build(BuildContext context) {
    final initials = Text(
      customer.name
          .split(' ')
          .where((s) => s.isNotEmpty)
          .take(2)
          .map((s) => s.characters.first)
          .join(),
      style: TextStyle(fontSize: size * .32, fontWeight: FontWeight.bold),
    );
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: size / 2,
        child: ClipOval(
          child: customer.photo.isEmpty
              ? initials
              : Image.network(
                  customer.photo,
                  width: size,
                  height: size,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => initials,
                ),
        ),
      ),
    );
  }
}
