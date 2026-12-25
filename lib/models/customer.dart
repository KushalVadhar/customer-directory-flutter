typedef Json = Map<String, dynamic>;

class Customer {
  const Customer(
    this.id,
    this.name,
    this.email,
    this.photo,
    this.phone,
    this.address,
    this.company,
    this.title,
  );
  final int id;
  final String name, email, photo, phone, address, company, title;

  Json snapshot() => {
    'id': id,
    'name': name,
    'email': email,
    'photo': photo,
    'phone': phone,
    'address': address,
    'company': company,
    'title': title,
  };
  factory Customer.fromSnapshot(Json data) => Customer(
    data['id'],
    data['name'],
    data['email'],
    data['photo'],
    data['phone'],
    data['address'],
    data['company'],
    data['title'],
  );

  factory Customer.fromJson(Json data) {
    final company = data['company'] as Json? ?? {};
    final address = data['address'] as Json? ?? {};
    String join(List<dynamic> parts, String separator) => parts
        .whereType<String>()
        .where((s) => s.trim().isNotEmpty)
        .join(separator);
    final name = join([data['firstName'], data['lastName']], ' ');
    return Customer(
      data['id'] as int,
      name.isEmpty ? 'Unnamed customer' : name,
      data['email'] ?? '',
      data['image'] ?? '',
      data['phone'] ?? '',
      join([
        address['address'],
        address['city'],
        join([address['state'], address['postalCode']], ' '),
        address['country'],
      ], ', '),
      company['name'] ?? '',
      company['title'] ?? '',
    );
  }
}

class CustomerPage {
  const CustomerPage(this.items, this.total, {this.cached = false});
  final List<Customer> items;
  final int total;
  final bool cached;
}
