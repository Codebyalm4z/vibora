import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vibora/app/router/app_router.dart';
import 'package:vibora/app/theme/app_theme.dart';
import 'package:vibora/core/constants/app_constants.dart';

/// Root Flutter widget for VIBORA.
class ViboraApp extends ConsumerWidget {
  const ViboraApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: router,
    );
  }
}
