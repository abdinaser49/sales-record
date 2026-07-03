import 'dart:typed_data';
import '../models/models.dart';
import '../supabase/supabase_config.dart';

class ProductService {
  final _client = SupabaseConfig.client;

  Future<List<Product>> getProducts() async {
    final user = _client.auth.currentUser;
    if (user == null) return [];

    final response = await _client
        .from('products')
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false);
    
    return (response as List).map((p) => Product.fromMap(p)).toList();
  }

  Future<void> addProduct(Product product) async {
    try {
      await _client.from('products').insert(product.toMap());
    } catch (e) {
      throw Exception('Database Error: $e');
    }
  }

  Future<void> updateProduct(String id, Map<String, dynamic> updates) async {
    try {
      await _client.from('products').update(updates).eq('id', id);
    } catch (e) {
      throw Exception('Update Error: $e');
    }
  }

  Future<void> deleteProduct(String id) async {
    try {
      await _client.from('products').delete().eq('id', id);
    } catch (e) {
      throw Exception('Delete Error: $e');
    }
  }

  Future<String?> uploadProductImage(Uint8List bytes, String fileName) async {
    try {
      // Create a unique filename to prevent overwriting and sanitize it
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final sanitizedFileName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9.]'), '_');
      final path = 'products/${timestamp}_$sanitizedFileName';
      
      await _client.storage.from('product-images').uploadBinary(
        path, 
        bytes,
      );
      
      final imageUrl = _client.storage.from('product-images').getPublicUrl(path);
      return imageUrl;
    } catch (e) {
      throw Exception('Upload Error: $e');
    }
  }

  Stream<List<Product>> productsStream() {
    final user = _client.auth.currentUser;
    if (user == null) return Stream.value([]);

    return _client
        .from('products')
        .stream(primaryKey: ['id'])
        .eq('user_id', user.id)
        .order('created_at', ascending: false)
        .map((data) => data.map((p) => Product.fromMap(p)).toList());
  }
}
