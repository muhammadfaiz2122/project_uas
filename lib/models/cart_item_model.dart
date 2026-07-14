class M_CartItem {
  final int? id;
  final int productId;
  final String title;
  final double price;
  int quantity;
  final String thumbnail;
  final String createdAt;

  M_CartItem({
    this.id,
    required this.productId,
    required this.title,
    required this.price,
    required this.quantity,
    required this.thumbnail,
    required this.createdAt,
  });

  // Konversi dari Map (SQLite) ke M_CartItem
  factory M_CartItem.fromMap(Map<String, dynamic> map) {
    return M_CartItem(
      id: map['id'],
      productId: map['productId'],
      title: map['title'],
      price: map['price'].toDouble(),
      quantity: map['quantity'],
      thumbnail: map['thumbnail'],
      createdAt: map['createdAt'],
    );
  }

  // Konversi dari M_CartItem ke Map (untuk SQLite)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'productId': productId,
      'title': title,
      'price': price,
      'quantity': quantity,
      'thumbnail': thumbnail,
      'createdAt': createdAt,
    };
  }

  // Total harga item (harga x quantity)
  double get totalPrice => price * quantity;
}
