import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static const String url = 'https://ufezzajcfxkctxltgely.supabase.co';
  static const String anonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVmZXp6YWpjZnhrY3R4bHRnZWx5Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzgzMjA0MDYsImV4cCI6MjA5Mzg5NjQwNn0.afafYfpKd6yqhFn-9pBUmseXA_Mge9Q4K_DjYHHSUmY';

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: url,
      anonKey: anonKey,
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
}
