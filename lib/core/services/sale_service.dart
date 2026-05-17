import '../models/models.dart';
import '../supabase/supabase_config.dart';

class SaleService {
  final _client = SupabaseConfig.client;

  Future<List<Sale>> getSales() async {
    final user = _client.auth.currentUser;
    if (user == null) return [];

    final response = await _client
        .from('sales')
        .select('*, products(name)')
        .eq('user_id', user.id)
        .order('created_at', ascending: false);
    
    return (response as List).map((s) => Sale.fromMap(s)).toList();
  }

  Future<void> recordSale(Sale sale) async {
    await recordMultipleSales([sale]);
  }

  Future<void> recordMultipleSales(List<Sale> sales) async {
    if (sales.isEmpty) return;

    try {
      // 1. Insert Sales
      await _client.from('sales').insert(sales.map((s) => s.toMap()).toList());
    } catch (e) {
      throw Exception('Sales Insert Error: $e');
    }
    
    // 2. Update Stock
    // To be efficient, we fetch all current stocks first
    final productIds = sales.map((s) => s.productId).toSet().toList();
    final productsData = await _client
        .from('products')
        .select('id, stock_quantity')
        .inFilter('id', productIds);
    
    final Map<String, int> stockMap = {
      for (var p in productsData as List) p['id'] as String: p['stock_quantity'] as int
    };

    // Calculate new stocks
    for (final sale in sales) {
      if (stockMap.containsKey(sale.productId)) {
        stockMap[sale.productId] = stockMap[sale.productId]! - sale.quantity;
      }
    }

    // Update each product
    for (final entry in stockMap.entries) {
      await _client
          .from('products')
          .update({'stock_quantity': entry.value})
          .eq('id', entry.key);
    }
  }

  Stream<List<Sale>> salesStream() {
    final user = _client.auth.currentUser;
    if (user == null) return Stream.value([]);

    return _client
        .from('sales')
        .stream(primaryKey: ['id'])
        .eq('user_id', user.id)
        .order('created_at', ascending: false)
        .map((data) => data.map((s) => Sale.fromMap(s)).toList());
  }

  Future<void> updateSale(String id, Map<String, dynamic> updates) async {
    await _client.from('sales').update(updates).eq('id', id);
  }

  Future<void> deleteSale(String id) async {
    try {
      // 1. Fetch the sale to know which product and quantity to revert
      final saleData = await _client.from('sales').select().eq('id', id).single();
      final sale = Sale.fromMap(saleData);

      // 2. Delete the sale
      await _client.from('sales').delete().eq('id', id);

      // 3. Revert Stock
      final productData = await _client
          .from('products')
          .select('stock_quantity')
          .eq('id', sale.productId)
          .single();
      
      final currentStock = productData['stock_quantity'] as int;
      await _client
          .from('products')
          .update({'stock_quantity': currentStock + sale.quantity})
          .eq('id', sale.productId);
    } catch (e) {
      throw Exception('Delete Sale Error: $e');
    }
  }
}
