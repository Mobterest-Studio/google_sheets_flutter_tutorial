class Product {
  final String id;
  final String name;
  final double price;
  final String category;
  final String description;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    required this.description,
  });

  factory Product.fromSheetRow(List<dynamic> row) {
    return Product(
      id: row[0].toString(),
      name: row[1].toString(),
      price: double.tryParse(row[2].toString()) ?? 0.0,
      category: row[3].toString(),
      description: row[4].toString(),
    );
  }

  List<dynamic> toSheetRow() {
    return [id, name, price.toString(), category, description];
  }

  @override
  String toString() => 'Product(id: $id, name: $name, price: $price)';
}
