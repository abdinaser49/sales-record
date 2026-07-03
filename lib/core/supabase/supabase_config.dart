import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static const String url = 'https://vvcuqqwbikmbjvxbidfn.supabase.co';
  static const String anonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InZ2Y3VxcXdiaWttYmp2eGJpZGZuIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzY1NTk0NTksImV4cCI6MjA5MjEzNTQ1OX0.T6Iv9ovjb_Tsc__uUKkXwrkcnv_jO6fClPpnhyFCfH0';

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: url,
      anonKey: anonKey,
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
}
