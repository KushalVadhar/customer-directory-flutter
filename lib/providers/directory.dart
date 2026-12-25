import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/customer.dart';
import '../services/customer_service.dart';

class Directory extends ChangeNotifier {
  Directory(this._source);
  final CustomerSource _source;
  Timer? _timer;
  int _generation = 0;
  int _offset = 0;
  String _query = '';
  String get query => _query;
  List<Customer> _items = const [];
  List<Customer> get items => _items;
  bool _busy = false, _more = false, _cached = false;
  bool get busy => _busy;
  bool get hasMore => _more;
  bool get cached => _cached;
  String? _error;
  String? get error => _error;
  int total = 0;
  bool get pageError => _error != null && _retryPage;
  bool _retryPage = false;

  void search(String input) {
    final value = input.trim();
    if (value == _query) return;
    _timer?.cancel();
    _generation++;
    _query = value;
    _items = const [];
    total = 0;
    _cached = _more = false;
    _busy = true;
    _error = null;
    notifyListeners();
    _timer = Timer(const Duration(milliseconds: 350), refresh);
  }

  Future<void> refresh() {
    _timer?.cancel();
    return _load(false);
  }

  Future<void> next() async {
    if (!_busy && _more && _error == null) await _load(true);
  }

  Future<void> retry() => _load(_retryPage);

  Future<void> _load(bool append) async {
    // Older requests can finish after a new search or pull-to-refresh.
    final generation = ++_generation;
    final start = append ? _offset : 0;
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      final page = await _source.fetch(_query, start);
      if (generation != _generation) return;
      if (page.cached && _items.isNotEmpty && !_cached) {
        _error = 'Refresh failed. Showing previous results.';
        _retryPage = false;
        return;
      }
      final byId = {
        if (append)
          for (final c in _items) c.id: c,
        for (final c in page.items) c.id: c,
      };
      _items = List.unmodifiable(byId.values);
      total = page.cached ? _items.length : page.total;
      _retryPage = false;
      _offset = start + page.items.length;
      _cached = page.cached;
      _more = !_cached && page.items.isNotEmpty && _offset < page.total;
    } catch (_) {
      if (generation != _generation) return;
      _retryPage = append;
      _error = append
          ? 'Couldn’t load more customers.'
          : 'Couldn’t update customers. Check your connection.';
    } finally {
      if (generation == _generation) {
        _busy = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _generation++;
    super.dispose();
  }
}
