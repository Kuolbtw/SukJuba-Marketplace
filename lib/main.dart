import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/suk_juba_app.dart';
import 'services/supabase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (SupabaseService.isConfigured) {
    await Supabase.initialize(
      url: SupabaseService.url,
      anonKey: SupabaseService.anonKey,
    );
  }

  runApp(const SukJubaApp());
}
