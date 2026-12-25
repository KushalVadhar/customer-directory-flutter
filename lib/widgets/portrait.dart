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
        backgroundColor: const [
          Color(0xffffe6bb),
          Color(0xffe2deff),
          Color(0xffc6f1eb),
          Color(0xffffdce6),
          Color(0xffd8eaff),
        ][customer.id % 5],
        foregroundColor: const Color(0xff23294a),
        radius: size / 2,
        child: ClipOval(
          child: customer.photo.isEmpty
              ? initials
              : Image.network(
                  customer.photo,
                  frameBuilder: (_, child, frame, _) =>
                      frame == null ? initials : child,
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
