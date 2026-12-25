import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/customer.dart';

abstract interface class CustomerSource {
  Future<CustomerPage> fetch(String query, int offset);
}

class CustomerService implements CustomerSource {
  CustomerService(this.client, this.storage);
  final http.Client client;
  final SharedPreferencesAsync storage;
  static const _key = 'directory.first.v1';

  CustomerPage _parse(String body, {bool cached = false}) {
    final data = jsonDecode(body) as Json;
    final rows = (data['users'] as List).cast<Json>();
    return CustomerPage(
      rows.map(Customer.fromJson).toList(),
      data['total'] as int,
      cached: cached,
    );
  }

  @override
  Future<CustomerPage> fetch(String query, int offset) async {
    final canCache = query.isEmpty && offset == 0;
    final url =
        Uri.https('dummyjson.com', query.isEmpty ? '/users' : '/users/search', {
          if (query.isNotEmpty) 'q': query,
          'limit': '20',
          'skip': '$offset',
          'select': 'id,firstName,lastName,email,image,phone,address,company',
        });
    try {
      final response = await client
          .get(url)
          .timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) {
        throw http.ClientException('HTTP ${response.statusCode}');
      }
      final body = utf8.decode(response.bodyBytes);
      final page = _parse(body);
      if (canCache) {
        try {
          await storage.setString(_key, body);
        } on Exception {
          /* Storage is best effort. */
        }
      }
      return page;
    } on Exception {
      if (canCache) {
        final saved = await storage.getString(_key);
        if (saved != null) return _parse(saved, cached: true);
      }
      rethrow;
    }
  }
}
