import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vibora/app/app.dart';
import 'package:vibora/app/theme/app_colors.dart';
import 'package:vibora/app/theme/app_typography.dart';
import 'package:vibora/core/location/location_service.dart';
import 'package:vibora/features/map/presentation/providers/nearby_discovery_provider.dart';

class _FakeLocationService extends LocationService {
  const _FakeLocationService(this.result);

  final LocationCheckResult result;

  @override
  Future<LocationCheckResult> requestAndGetPosition() async => result;
}

void main() {
  Future<void> pumpVibora(
    WidgetTester tester, {
    Size surfaceSize = const Size(1280, 900),
    LocationService? locationServiceOverride,
  }) async {
    tester.view.physicalSize = surfaceSize;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          if (locationServiceOverride != null)
            locationServiceProvider.overrideWithValue(locationServiceOverride),
        ],
        child: const ViboraApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('ViboraApp initializes Mumbai Royalty theme & magazine Home', (
    WidgetTester tester,
  ) async {
    await pumpVibora(tester);

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.title, equals('VIBORA'));
    expect(
      materialApp.theme?.scaffoldBackgroundColor,
      equals(const Color(0xFFEDE3D3)),
    );
    expect(
      materialApp.theme?.colorScheme.primary,
      equals(AppColors.royalBurgundy),
    );
    expect(
      materialApp.theme?.colorScheme.secondary,
      equals(AppColors.deepForestGreen),
    );
    expect(
      materialApp.theme?.colorScheme.onSurface,
      equals(const Color(0xFF211713)),
    );
    expect(
      materialApp.theme?.textTheme.displayLarge?.fontFamily,
      equals(AppTypography.displayFontFamily),
    );
    expect(
      materialApp.theme?.textTheme.bodyLarge?.fontFamily,
      equals(AppTypography.bodyFontFamily),
    );

    expect(find.text('MUMBAI, SERVED DIFFERENTLY.'), findsOneWidget);
    expect(find.text('Find your corner. Sip your story.'), findsOneWidget);
    expect(find.text('Hidden Gems'), findsWidgets);
    expect(find.text('Explore by Station'), findsOneWidget);
  });

  testWidgets(
    'Adaptive navigation renders bottom bar on mobile and rail on tablet',
    (WidgetTester tester) async {
      await pumpVibora(tester, surfaceSize: const Size(390, 844));
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);

      await pumpVibora(tester, surfaceSize: const Size(820, 1024));
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    },
  );

  testWidgets(
    'Station directory opens unique neighbourhood dossier & cafe detail',
    (WidgetTester tester) async {
      await pumpVibora(tester, surfaceSize: const Size(1280, 900));

      // Open Station Directory from sidebar
      await tester.tap(find.text('Stations').first);
      await tester.pumpAndSettle();

      expect(find.text('Mumbai Station Directory'), findsOneWidget);
      expect(find.text('CSMT'), findsOneWidget);
      expect(find.text('Thane'), findsOneWidget);

      // Filter and open Bandra Neighbourhood Editorial Dossier
      await tester.enterText(find.byType(TextField), 'Bandra');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bandra').last);
      await tester.pumpAndSettle();

      expect(find.text('BANDRA'), findsOneWidget);
      expect(find.text('Queen of the Suburbs'), findsOneWidget);
      expect(find.text('Heritage, Streets & Character'), findsOneWidget);
      expect(
        find.text('Verified Historical & Civic Highlights'),
        findsOneWidget,
      );

      // Open Cafe Details directly from Bandra dossier
      final cafeCard = find.text('Linen & Roast Study');
      await tester.ensureVisible(cafeCard);
      await tester.pumpAndSettle();
      await tester.tap(cafeCard);
      await tester.pumpAndSettle();

      expect(find.text('Verified Venue Information'), findsOneWidget);
      expect(find.text('SAMPLE MENU PREVIEW'), findsOneWidget);

      // Back returns to Bandra dossier
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.text('Queen of the Suburbs'), findsOneWidget);
    },
  );

  testWidgets('Collections, natural-language Search, and Saved removal work', (
    WidgetTester tester,
  ) async {
    await pumpVibora(tester, surfaceSize: const Size(1280, 900));

    // Open Collections & Moods directory
    await tester.tap(find.text('Moods & Collections'));
    await tester.pumpAndSettle();

    expect(find.text('Curated Collections & Moods'), findsOneWidget);
    expect(find.text('Matcha Moments'), findsOneWidget);

    await tester.tap(find.text('Matcha Moments'));
    await tester.pumpAndSettle();

    expect(find.text('Explore Mumbai'), findsOneWidget);
    expect(find.textContaining('in Matcha Moments'), findsOneWidget);

    // Search with natural-language query
    await tester.tap(find.text('Search').first);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField),
      'Find me a cute cafe near Bandra under ₹500 for a first date',
    );
    await tester.pumpAndSettle();

    expect(
      find.text('DETECTED QUERY FILTERS (RULE-BASED MATCHING)'),
      findsOneWidget,
    );
    expect(find.text('Station: Bandra'), findsOneWidget);
    expect(find.text('Budget: Under ₹500'), findsOneWidget);

    // Saved removal & empty state
    await tester.tap(find.text('Saved').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.close_rounded).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.close_rounded).first);
    await tester.pumpAndSettle();

    expect(find.text('No saved cafes yet'), findsOneWidget);
  });

  testWidgets(
    'Nearby discovery handles permission-denied with manual fallback',
    (WidgetTester tester) async {
      await pumpVibora(
        tester,
        locationServiceOverride: const _FakeLocationService(
          LocationCheckResult(access: DeviceLocationAccess.denied),
        ),
      );

      await tester.tap(find.text('Nearby').first);
      await tester.pumpAndSettle();

      expect(find.text('Enable Nearby Discovery'), findsOneWidget);
      await tester.tap(find.text('Enable Nearby Discovery'));
      await tester.pumpAndSettle();

      expect(find.text('MANUAL FALLBACK ACTIVE'), findsOneWidget);
      expect(find.text('Location Permission Not Granted'), findsOneWidget);
    },
  );

  testWidgets('Nearby discovery handles permission-granted state honestly', (
    WidgetTester tester,
  ) async {
    await pumpVibora(
      tester,
      locationServiceOverride: const _FakeLocationService(
        LocationCheckResult(
          access: DeviceLocationAccess.granted,
          latitude: 19.0544,
          longitude: 72.8402,
        ),
      ),
    );

    await tester.tap(find.text('Nearby').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enable Nearby Discovery'));
    await tester.pumpAndSettle();

    expect(
      find.text('Verified Nearby Provider Not Connected Yet'),
      findsOneWidget,
    );
  });
}
