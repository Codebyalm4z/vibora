import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vibora/app/app.dart';
import 'package:vibora/app/config/app_env.dart';
import 'package:vibora/core/network/supabase_bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final env = AppEnv.fromEnvironment();
  await SupabaseBootstrap.initializeIfConfigured(env);

  runApp(const ProviderScope(child: ViboraApp()));
}
