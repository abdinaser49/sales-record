import '../models/models.dart';
import '../supabase/supabase_config.dart';

class ExpenseService {
  final _client = SupabaseConfig.client;

  Future<List<Expense>> getExpenses() async {
    final user = _client.auth.currentUser;
    if (user == null) return [];

    final response = await _client
        .from('expenses')
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false);
    
    return (response as List).map((e) => Expense.fromMap(e)).toList();
  }

  Future<void> addExpense(Expense expense) async {
    await _client.from('expenses').insert(expense.toMap());
  }

  Stream<List<Expense>> expensesStream() {
    final user = _client.auth.currentUser;
    if (user == null) return Stream.value([]);

    return _client
        .from('expenses')
        .stream(primaryKey: ['id'])
        .eq('user_id', user.id)
        .order('created_at', ascending: false)
        .map((data) => data.map((e) => Expense.fromMap(e)).toList());
  }
}
