import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vibora/app/theme/app_theme.dart';
import 'package:vibora/core/errors/app_exception.dart';
import 'package:vibora/core/widgets/error_state_view.dart';

void main() {
  testWidgets('ErrorStateView displays exception copy and fires onRetry', (
    tester,
  ) async {
    var retried = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: ErrorStateView.fromException(
            error: const NetworkException(
              'Unable to connect to VIBORA right now.',
              code: 'network_unreachable',
            ),
            onRetry: () => retried = true,
          ),
        ),
      ),
    );

    expect(find.text('Connection interrupted'), findsOneWidget);
    expect(find.text('Unable to connect to VIBORA right now.'), findsOneWidget);
    expect(find.text('Try Again'), findsOneWidget);

    await tester.tap(find.text('Try Again'));
    await tester.pump();

    expect(retried, isTrue);
  });
}
