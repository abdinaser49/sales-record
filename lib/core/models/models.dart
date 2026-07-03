class Product {
  final String id;
  final String name;
  final String category;
  final double purchasePrice;
  final double sellingPrice;
  final int stockQuantity;
  final String userId;
  final DateTime createdAt;
  final String? imageUrl;

  final String? barcode;

  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.purchasePrice,
    required this.sellingPrice,
    required this.stockQuantity,
    required this.userId,
    required this.createdAt,
    this.imageUrl,
    this.barcode,
  });

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      name: map['name'],
      category: map['category'],
      purchasePrice: (map['purchase_price'] as num).toDouble(),
      sellingPrice: (map['selling_price'] as num).toDouble(),
      stockQuantity: map['stock_quantity'],
      userId: map['user_id'],
      createdAt: DateTime.parse(map['created_at']).toLocal(),
      imageUrl: map['image_url'],
      barcode: map['barcode'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'purchase_price': purchasePrice,
      'selling_price': sellingPrice,
      'stock_quantity': stockQuantity,
      'user_id': userId,
      if (imageUrl != null) 'image_url': imageUrl,
      if (barcode != null) 'barcode': barcode,
    };
  }
}

class Sale {
  final String id;
  final String productId;
  final String? productName; // Joined from products table
  final int quantity;
  final double totalPrice;
  final double profit;
  final double paidAmount; // How much was paid
  final String userId;
  final String? customerName;
  final String? customerPhone;
  final String? paymentMethod; // EVC Plus, eDahab, etc.
  final String? paymentStatus; // Paid, Debt, Partial
  final DateTime createdAt;

  Sale({
    required this.id,
    required this.productId,
    this.productName,
    required this.quantity,
    required this.totalPrice,
    required this.profit,
    required this.paidAmount,
    required this.userId,
    this.customerName,
    this.customerPhone,
    this.paymentMethod,
    this.paymentStatus,
    required this.createdAt,
  });

  factory Sale.fromMap(Map<String, dynamic> map) {
    return Sale(
      id: map['id'],
      productId: map['product_id'],
      productName: map['product_name'] ?? map['products']?['name'],
      quantity: map['quantity'],
      totalPrice: (map['total_price'] as num).toDouble(),
      profit: (map['profit'] as num).toDouble(),
      paidAmount: (map['paid_amount'] as num? ?? 0).toDouble(),
      userId: map['user_id'],
      customerName: map['customer_name'],
      customerPhone: map['customer_phone'],
      paymentMethod: map['payment_method'],
      paymentStatus: map['payment_status'],
      createdAt: DateTime.parse(map['created_at']).toLocal(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'product_id': productId,
      'product_name': productName,
      'quantity': quantity,
      'total_price': totalPrice,
      'profit': profit,
      'paid_amount': paidAmount,
      'user_id': userId,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'payment_method': paymentMethod,
      'payment_status': paymentStatus,
    };
  }
}

class Expense {
  final String id;
  final String title;
  final double amount;
  final String userId;
  final DateTime createdAt;

  Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.userId,
    required this.createdAt,
  });

  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'],
      title: map['title'],
      amount: (map['amount'] as num).toDouble(),
      userId: map['user_id'],
      createdAt: DateTime.parse(map['created_at']).toLocal(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'amount': amount,
      'user_id': userId,
    };
  }
}
