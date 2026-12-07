import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vibora/app/app.dart';
import 'package:vibora/app/theme/app_colors.dart';
import 'package:vibora/app/theme/app_typography.dart';

void main() {
  testWidgets('ViboraApp initializes with VIBORA theme tokens', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: ViboraApp()));
    await tester.pumpAndSettle();

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.title, equals('VIBORA'));
    expect(
      materialApp.theme?.scaffoldBackgroundColor,
      equals(AppColors.warmIvory),
    );
    expect(
      materialApp.theme?.textTheme.displayLarge?.fontFamily,
      equals(AppTypography.displayFontFamily),
    );
    expect(
      materialApp.theme?.textTheme.bodyLarge?.fontFamily,
      equals(AppTypography.bodyFontFamily),
    );
  });
}
