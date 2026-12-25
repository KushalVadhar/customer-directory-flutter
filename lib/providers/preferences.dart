import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/customer.dart';

/// Favorites are snapshots so profiles remain usable without a connection.
class Preferences extends ChangeNotifier {
  Preferences([this.storage]);
  final SharedPreferencesAsync? storage;
  static const _key = 'directory.preferences.v1';
  final _saved = <int, Customer>{};
  ThemeMode _mode = ThemeMode.system;
  ThemeMode get mode => _mode;
  bool contains(int id) => _saved.containsKey(id);
  List<Customer> matching(String query) {
    final term = query.trim().toLowerCase();
    return _saved.values
        .where(
          (c) =>
              c.name.toLowerCase().contains(term) ||
              c.company.toLowerCase().contains(term),
        )
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  Future<void> restore() async {
    try {
      final raw = await storage?.getString(_key);
      if (raw == null) return;
      final data = jsonDecode(raw) as Json;
      final records = (data['favorites'] as List).cast<Json>().map(
        Customer.fromSnapshot,
      );
      _saved.addAll({for (final c in records) c.id: c});
      _mode = ThemeMode.values.firstWhere(
        (m) => m.name == data['theme'],
        orElse: () => ThemeMode.system,
      );
    } catch (_) {
      // An unreadable local snapshot should never block startup.
    }
  }

  Future<bool> toggle(Customer c) {
    if (_saved.remove(c.id) == null) _saved[c.id] = c;
    return _save();
  }

  Future<bool> setMode(ThemeMode value) {
    _mode = value;
    return _save();
  }

  // Serialize rapid changes to keep the last selection on disk.
  Future<bool> _pending = Future.value(true);
  Future<bool> _save() {
    notifyListeners();
    return _pending = _pending.then((_) async {
      try {
        await storage?.setString(
          _key,
          jsonEncode({
            'theme': _mode.name,
            'favorites': _saved.values.map((c) => c.snapshot()).toList(),
          }),
        );
        return true;
      } catch (_) {
        return false;
      }
    });
  }
}
