class Hamper {
  final int? id;
  final String name;
  final String? description;
  final double price;
  final int stock;
  final String? imageUrl;
  final String category;
  final bool isFeatured;

  Hamper({
    this.id,
    required this.name,
    this.description,
    required this.price,
    required this.stock,
    this.imageUrl,
    required this.category,
    this.isFeatured = false,
  });

  factory Hamper.fromJson(Map<String, dynamic> json) {
    return Hamper(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      price: (json['price'] as num).toDouble(),
      stock: json['stock'] ?? 0,
      imageUrl: json['image_url'],
      category: json['category'] ?? 'Umum',
      isFeatured: json['is_featured'] == 1 || json['is_featured'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'stock': stock,
      'image_url': imageUrl,
      'category': category,
      'is_featured': isFeatured,
    };
  }
}
