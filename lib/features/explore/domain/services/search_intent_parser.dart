import 'package:vibora/features/cafes/domain/entities/cafe_preview.dart';
import 'package:vibora/features/explore/domain/entities/station.dart';

/// Structured filter tokens extracted deterministically from a user's search
/// string (without claiming live AI recommendations).
class ParsedSearchIntent {
  const ParsedSearchIntent({
    required this.rawQuery,
    this.station,
    this.budgetBracket,
    this.collectionSlugs = const <String>[],
    this.foodCategories = const <FoodDrinkCategory>[],
    this.facilities = const <CafeFacility>[],
  });

  final String rawQuery;
  final Station? station;
  final BudgetBracket? budgetBracket;
  final List<String> collectionSlugs;
  final List<FoodDrinkCategory> foodCategories;
  final List<CafeFacility> facilities;

  bool get hasDetectedFilters =>
      station != null ||
      budgetBracket != null ||
      collectionSlugs.isNotEmpty ||
      foodCategories.isNotEmpty ||
      facilities.isNotEmpty;
}

/// Deterministic keyword & phrase parser supporting queries like:
/// "Find me a cute cafe near Bandra under ₹500 for a first date".
abstract final class SearchIntentParser {
  static ParsedSearchIntent parse(
    String rawQuery, {
    required List<Station> stations,
  }) {
    final normalized = rawQuery.trim().toLowerCase();
    if (normalized.isEmpty) {
      return ParsedSearchIntent(rawQuery: rawQuery);
    }

    Station? matchedStation;
    for (final station in stations) {
      if (normalized.contains(station.name.toLowerCase())) {
        matchedStation = station;
        break;
      }
    }

    BudgetBracket? budget;
    final collectionSlugs = <String>[];
    final foodCategories = <FoodDrinkCategory>[];
    final facilities = <CafeFacility>[];

    if (normalized.contains('under 300') ||
        normalized.contains('under ₹300') ||
        normalized.contains('cheap') ||
        normalized.contains('budget')) {
      budget = BudgetBracket.under300;
      collectionSlugs.add('under-300');
    } else if (normalized.contains('under 500') ||
        normalized.contains('under ₹500') ||
        normalized.contains('affordable')) {
      budget = BudgetBracket.under500;
      collectionSlugs.add('under-500');
    } else if (normalized.contains('premium') ||
        normalized.contains('luxury')) {
      budget = BudgetBracket.premium;
      collectionSlugs.add('premium-experiences');
    }

    if (normalized.contains('date') || normalized.contains('romantic')) {
      collectionSlugs.add('date-night-worthy');
    }
    if (normalized.contains('cute') ||
        normalized.contains('aesthetic') ||
        normalized.contains('pretty')) {
      collectionSlugs.add('pretty-little-cafes');
    }
    if (normalized.contains('hidden')) {
      collectionSlugs.add('hidden-gems');
    }
    if (normalized.contains('work') ||
        normalized.contains('laptop') ||
        normalized.contains('wifi') ||
        normalized.contains('wi-fi')) {
      collectionSlugs.add('work-from-cafe');
      facilities.add(CafeFacility.wifi);
    }
    if (normalized.contains('matcha')) {
      collectionSlugs.add('matcha-moments');
      foodCategories.add(FoodDrinkCategory.matcha);
    }
    if (normalized.contains('cold brew')) {
      foodCategories.add(FoodDrinkCategory.coldBrew);
    }
    if (normalized.contains('coffee') || normalized.contains('espresso')) {
      foodCategories.add(FoodDrinkCategory.coffee);
    }
    if (normalized.contains('dessert') ||
        normalized.contains('cake') ||
        normalized.contains('pastry') ||
        normalized.contains('sweet')) {
      collectionSlugs.add('sweet-tooth-heaven');
      foodCategories.add(FoodDrinkCategory.desserts);
    }
    if (normalized.contains('brunch')) {
      foodCategories.add(FoodDrinkCategory.brunch);
    }
    if (normalized.contains('breakfast') || normalized.contains('morning')) {
      collectionSlugs.add('slow-morning-energy');
      foodCategories.add(FoodDrinkCategory.breakfast);
    }
    if (normalized.contains('pet') || normalized.contains('dog')) {
      collectionSlugs.add('pet-friendly');
      facilities.add(CafeFacility.petFriendly);
    }
    if (normalized.contains('outdoor') || normalized.contains('terrace')) {
      collectionSlugs.add('outdoor-seating');
      facilities.add(CafeFacility.outdoorTables);
    }
    if (normalized.contains('solo') || normalized.contains('quiet')) {
      collectionSlugs.add('solo-cafe-dates');
      facilities.add(CafeFacility.quietSeating);
    }
    if (normalized.contains('sunset')) {
      collectionSlugs.add('sunset-cafes');
    }
    if (normalized.contains('friend') || normalized.contains('catch up')) {
      collectionSlugs.add('friends-good-times');
    }

    return ParsedSearchIntent(
      rawQuery: rawQuery,
      station: matchedStation,
      budgetBracket: budget,
      collectionSlugs: collectionSlugs.toSet().toList(growable: false),
      foodCategories: foodCategories.toSet().toList(growable: false),
      facilities: facilities.toSet().toList(growable: false),
    );
  }
}
