import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/models.dart';
import '../../../core/services/sale_service.dart';

final salesStreamProvider = StreamProvider<List<Sale>>((ref) {
  return SaleService().salesStream();
});

final salesListProvider = FutureProvider<List<Sale>>((ref) {
  return SaleService().getSales();
});
