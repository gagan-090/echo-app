import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static const String supabaseUrl = 'https://lvrzcrvjqrlzdlspuqvn.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imx2cnpjcnZqcXJsemRsc3B1cXZuIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzk1NDk3OTEsImV4cCI6MjA5NTEyNTc5MX0.IS_nNLtSevOLIJMQpAW03tDAOI3UgknoO5csvp7KNFY';

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
  }
}
