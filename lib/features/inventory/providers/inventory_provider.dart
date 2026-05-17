import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/models.dart';
import '../../../core/services/product_service.dart';

final productsStreamProvider = StreamProvider<List<Product>>((ref) {
  return ProductService().productsStream();
});
