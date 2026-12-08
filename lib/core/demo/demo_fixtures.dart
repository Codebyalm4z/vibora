import 'package:vibora/core/data/mumbai_stations_data.dart';
import 'package:vibora/features/cafes/domain/entities/cafe_preview.dart';
import 'package:vibora/features/explore/domain/entities/discovery_collection.dart';
import 'package:vibora/features/explore/domain/entities/station.dart';
import 'package:vibora/features/moods/domain/entities/mood.dart';

/// Isolated Milestone 2 discovery fixtures for VIBORA (Mumbai).
///
/// IMPORTANT:
/// - [stations] delegates to [MumbaiStationsData.stations] covering Western,
///   Central, Harbour, and Trans-Harbour suburban stations.
/// - [collections] defines the 20 prioritized VIBORA discovery collections.
/// - [demoCafes] contains ONLY clearly labelled DEMO PREVIEWS (`isDemoPreview:
///   true`). Verified addresses, ratings, opening hours, and celebrity claims
///   remain `null` / omitted until real verified APIs connect.
abstract final class DemoFixtures {
  static List<Station> get stations => MumbaiStationsData.stations;

  static List<String> get featuredStationSlugs =>
      MumbaiStationsData.featuredStationSlugs;

  /// All 20 prioritized cafe discovery collections with distinct visual tones.
  static const List<DiscoveryCollection> collections = <DiscoveryCollection>[
    DiscoveryCollection(
      id: 'col-hidden-gems',
      name: 'Hidden Gems',
      slug: 'hidden-gems',
      eyebrow: 'CURATOR’S PICK · 01',
      tagline: 'Tucked lanes, quiet character',
      editorialNote:
          'Understated neighbourhood rooms found off the main thoroughfare.',
      surfaceHex: 0xFFD4DEC4,
      accentHex: 0xFF344C3B,
      treatment: CollectionTreatment.editorialHero,
      priorityOrder: 1,
    ),
    DiscoveryCollection(
      id: 'col-date-night',
      name: 'Date Night Worthy',
      slug: 'date-night-worthy',
      eyebrow: 'EVENING AMBIENCE · 02',
      tagline: 'Candlelit corners & unhurried tables',
      editorialNote:
          'Warm acoustics and low-lit stone counters suited to lingering.',
      surfaceHex: 0xFFE5CDD1,
      accentHex: 0xFF702638,
      treatment: CollectionTreatment.moodTint,
      priorityOrder: 2,
    ),
    DiscoveryCollection(
      id: 'col-coffee-conversations',
      name: 'Coffee & Conversations',
      slug: 'coffee-conversations',
      eyebrow: 'DIALOGUE · 03',
      tagline: 'Pour-over bars built for real talk',
      editorialNote:
          'Craft-led espresso bars where catching up never feels rushed.',
      surfaceHex: 0xFFE2CDBB,
      accentHex: 0xFFA64F35,
      treatment: CollectionTreatment.craftSpotlight,
      priorityOrder: 3,
    ),
    DiscoveryCollection(
      id: 'col-viral-this-week',
      name: 'Viral This Week',
      slug: 'viral-this-week',
      eyebrow: 'SOCIAL RADAR · 04',
      tagline: 'Slots ready for verified weekly trends',
      editorialNote: 'Live trend rankings connect once verified social/check-in feeds go live.',
      surfaceHex: 0xFFE9CCD0,
      accentHex: 0xFFA52D45,
      treatment: CollectionTreatment.editorialHero,
      priorityOrder: 4,
    ),
    DiscoveryCollection(
      id: 'col-most-loved',
      name: 'Most Loved',
      slug: 'most-loved',
      eyebrow: 'COMMUNITY FAVOURITES · 05',
      tagline: 'High-trust neighbourhood staples',
      editorialNote:
          'Populated by verified community saves and ratings as users join.',
      surfaceHex: 0xFFE3D3B8,
      accentHex: 0xFF89632F,
      treatment: CollectionTreatment.moodTint,
      priorityOrder: 5,
    ),
    DiscoveryCollection(
      id: 'col-work-from-cafe',
      name: 'Work From Cafe',
      slug: 'work-from-cafe',
      eyebrow: 'THIRD PLACE · 06',
      tagline: 'Steady Wi-Fi, outlets & supportive seating',
      editorialNote:
          'Tables designed for laptops, bright daylight, and deep focus.',
      surfaceHex: 0xFFD8DFCE,
      accentHex: 0xFF344C3B,
      treatment: CollectionTreatment.craftSpotlight,
      priorityOrder: 6,
    ),
    DiscoveryCollection(
      id: 'col-matcha-moments',
      name: 'Matcha Moments',
      slug: 'matcha-moments',
      eyebrow: 'BOTANICAL POUR · 07',
      tagline: 'Ceremonial whisks, iced oat & hojicha',
      editorialNote:
          'Earthy green tea craftsmanship in calm, sunlit interiors.',
      surfaceHex: 0xFFC8D5B4,
      accentHex: 0xFF344C3B,
      treatment: CollectionTreatment.craftSpotlight,
      priorityOrder: 7,
    ),
    DiscoveryCollection(
      id: 'col-sweet-tooth',
      name: 'Sweet Tooth Heaven',
      slug: 'sweet-tooth-heaven',
      eyebrow: 'PATISSERIE · 08',
      tagline: 'Laminated pastry, tarts & viennoiserie',
      editorialNote: 'Morning bakes and late-afternoon dessert plates worth crossing town for.',
      surfaceHex: 0xFFE7CED3,
      accentHex: 0xFFA52D45,
      treatment: CollectionTreatment.moodTint,
      priorityOrder: 8,
    ),
    DiscoveryCollection(
      id: 'col-pretty-little-cafes',
      name: 'Pretty Little Cafes',
      slug: 'pretty-little-cafes',
      eyebrow: 'VISUAL AESTHETICS · 09',
      tagline: 'Tactile stone, linen & sunlit corners',
      editorialNote:
          'Art-directed spaces shaped by material restraint and natural light.',
      surfaceHex: 0xFFE5D2C9,
      accentHex: 0xFF571D2A,
      treatment: CollectionTreatment.editorialHero,
      priorityOrder: 9,
    ),
    DiscoveryCollection(
      id: 'col-slow-morning',
      name: 'Slow Morning Energy',
      slug: 'slow-morning-energy',
      eyebrow: 'EARLY LIGHT · 10',
      tagline: 'First pour before the city hurries',
      editorialNote: 'Peaceful 8 AM doors for solo reading, journaling, and warm croissants.',
      surfaceHex: 0xFFE8D8BF,
      accentHex: 0xFF89632F,
      treatment: CollectionTreatment.moodTint,
      priorityOrder: 10,
    ),
    DiscoveryCollection(
      id: 'col-friends-good-times',
      name: 'Friends & Good Times',
      slug: 'friends-good-times',
      eyebrow: 'GROUP TABLES · 11',
      tagline: 'Shared plates & long weekend tables',
      editorialNote: 'Warm, welcoming rooms where four-tops turn into three-hour catch-ups.',
      surfaceHex: 0xFFDFCEB8,
      accentHex: 0xFFA64F35,
      treatment: CollectionTreatment.moodTint,
      priorityOrder: 11,
    ),
    DiscoveryCollection(
      id: 'col-under-300',
      name: 'Under ₹300',
      slug: 'under-300',
      eyebrow: 'EVERYDAY RITUAL · 12',
      tagline: 'Accessible daily coffee stops',
      editorialNote: 'Budget-friendly filter coffees and treats when verified pricing lands.',
      surfaceHex: 0xFFD9DFC9,
      accentHex: 0xFF596443,
      treatment: CollectionTreatment.budgetBracket,
      priorityOrder: 12,
    ),
    DiscoveryCollection(
      id: 'col-under-500',
      name: 'Under ₹500',
      slug: 'under-500',
      eyebrow: 'AFFORDABLE LUXURY · 13',
      tagline: 'Specialty pours & single-treat outings',
      editorialNote: 'Aligned with Gen-Z treat culture: quality craft without excess spend.',
      surfaceHex: 0xFFE3D3BD,
      accentHex: 0xFFA64F35,
      treatment: CollectionTreatment.budgetBracket,
      priorityOrder: 13,
    ),
    DiscoveryCollection(
      id: 'col-premium-experiences',
      name: 'Premium Experiences',
      slug: 'premium-experiences',
      eyebrow: 'RESERVE BAR · 14',
      tagline: 'Tasting flights & heritage hospitality',
      editorialNote:
          'Architectural dining rooms and curated single-estate tasting bars.',
      surfaceHex: 0xFFDECBC2,
      accentHex: 0xFF571D2A,
      treatment: CollectionTreatment.budgetBracket,
      priorityOrder: 14,
    ),
    DiscoveryCollection(
      id: 'col-pet-friendly',
      name: 'Pet Friendly',
      slug: 'pet-friendly',
      eyebrow: 'OPEN PAWS · 15',
      tagline: 'Courtyard seating & water bowls',
      editorialNote: 'Welcoming verandas verified for furry companions.',
      surfaceHex: 0xFFD2DBC2,
      accentHex: 0xFF344C3B,
      treatment: CollectionTreatment.moodTint,
      priorityOrder: 15,
    ),
    DiscoveryCollection(
      id: 'col-sunset-cafes',
      name: 'Sunset Cafes',
      slug: 'sunset-cafes',
      eyebrow: 'GOLDEN HOUR · 16',
      tagline: 'Western sea breeze & warm terrace light',
      editorialNote: 'Coastal and rooftop tables catching Mumbai’s 6 PM sky.',
      surfaceHex: 0xFFE6CEC1,
      accentHex: 0xFFA52D45,
      treatment: CollectionTreatment.editorialHero,
      priorityOrder: 16,
    ),
    DiscoveryCollection(
      id: 'col-outdoor-seating',
      name: 'Outdoor Seating',
      slug: 'outdoor-seating',
      eyebrow: 'OPEN AIR · 17',
      tagline: 'Shaded verandas & garden tables',
      editorialNote:
          'Breezy patios framed by palms, cane chairs, and soft daylight.',
      surfaceHex: 0xFFCFDBC5,
      accentHex: 0xFF596443,
      treatment: CollectionTreatment.moodTint,
      priorityOrder: 17,
    ),
    DiscoveryCollection(
      id: 'col-solo-cafe-dates',
      name: 'Solo Cafe Dates',
      slug: 'solo-cafe-dates',
      eyebrow: 'TABLE FOR ONE · 18',
      tagline: 'Window counters & unhurried pages',
      editorialNote: 'Comfortable single seating where spending an afternoon alone feels intentional.',
      surfaceHex: 0xFFE2D2BF,
      accentHex: 0xFFA64F35,
      treatment: CollectionTreatment.moodTint,
      priorityOrder: 18,
    ),
    DiscoveryCollection(
      id: 'col-late-afternoon',
      name: 'Late Afternoon Coffee',
      slug: 'late-afternoon-coffee',
      eyebrow: '4 PM RITUAL · 19',
      tagline: 'Iced tonics & golden window light',
      editorialNote: 'Between-meetings espresso breaks and iced cold brews.',
      surfaceHex: 0xFFE5D4BC,
      accentHex: 0xFF89632F,
      treatment: CollectionTreatment.craftSpotlight,
      priorityOrder: 19,
    ),
    DiscoveryCollection(
      id: 'col-independent-homegrown',
      name: 'Independent Homegrown Cafes',
      slug: 'independent-homegrown',
      eyebrow: 'MUMBAI ORIGINALS · 20',
      tagline: 'Founder-led spaces, zero chain feel',
      editorialNote: 'Spotlight on independent Mumbai roasters, bakers, and neighbourhood founders.',
      surfaceHex: 0xFFE3CECB,
      accentHex: 0xFF702638,
      treatment: CollectionTreatment.editorialHero,
      priorityOrder: 20,
    ),
  ];

  /// Mood discovery categories kept aligned with Milestone 1 tests & flows.
  static const List<Mood> moods = <Mood>[
    Mood(
      id: 'mood-date-spot',
      name: 'Date Spot',
      slug: 'date-spot',
      tagline: 'Warm lighting, unhurried tables',
      editorialNote:
          'Intimate corners designed for lingering evening conversations.',
      accentHex: 0xFFE5CDD1,
    ),
    Mood(
      id: 'mood-quiet-corners',
      name: 'Quiet Corners',
      slug: 'quiet-corners',
      tagline: 'Calm acoustics, solo reading',
      editorialNote: 'Soft-spoken rooms where pages turn effortlessly beside a filter pour.',
      accentHex: 0xFFD2DBC4,
    ),
    Mood(
      id: 'mood-work-friendly',
      name: 'Work Friendly',
      slug: 'work-friendly',
      tagline: 'Supportive seating, steady Wi-Fi',
      editorialNote: 'Thoughtful table height, natural daylight, and reliable power access.',
      accentHex: 0xFFDCCBB5,
    ),
    Mood(
      id: 'mood-slow-mornings',
      name: 'Slow Mornings',
      slug: 'slow-mornings',
      tagline: 'Early light, crisp laminated pastry',
      editorialNote: 'Unhurried morning rituals before the city pace builds.',
      accentHex: 0xFFE8D8BF,
    ),
    Mood(
      id: 'mood-aesthetic-cafes',
      name: 'Aesthetic Cafes',
      slug: 'aesthetic-cafes',
      tagline: 'Tactile stone, linen, timber',
      editorialNote:
          'Design-forward interiors shaped by restraint and natural materials.',
      accentHex: 0xFFE5D2C9,
    ),
    Mood(
      id: 'mood-catch-up',
      name: 'Catch Up With Friends',
      slug: 'catch-up-with-friends',
      tagline: 'Shared plates, communal warmth',
      editorialNote:
          'Open tables that invite lively weekend catch-ups over cold brew.',
      accentHex: 0xFFDFCEB8,
    ),
    Mood(
      id: 'mood-coffee-conversations',
      name: 'Coffee & Conversations',
      slug: 'coffee-conversations',
      tagline: 'Pour-over bars, unhurried dialogue',
      editorialNote:
          'Craft-focused counters built around curiosity and good company.',
      accentHex: 0xFFE2CDBB,
    ),
    Mood(
      id: 'mood-hidden-gems',
      name: 'Hidden Gems',
      slug: 'hidden-gems',
      tagline: 'Tucked lanes, quiet character',
      editorialNote:
          'Understated neighbourhood rooms discovered away from main avenues.',
      accentHex: 0xFFD4DEC4,
    ),
  ];

  /// Clearly labelled illustrative cafe fixtures for layout exploration only.
  ///
  /// Never presents fabricated ratings, verified addresses, real business hours,
  /// or real celebrity visits.
  static const List<CafePreview> demoCafes = <CafePreview>[
    CafePreview(
      id: 'demo-bandra-linen-room',
      name: 'Linen & Roast Study',
      stationSlug: 'bandra',
      stationName: 'Bandra',
      editorialSummary: 'Sunlit timber bar with quiet morning filter pours.',
      description:
          'Demo editorial preview illustrating how an independent Bandra '
          'bungalow coffee room will appear once verified venue profiles, '
          'hours, and photos are connected.',
      moodSlugs: <String>['slow-mornings', 'aesthetic-cafes', 'quiet-corners'],
      collectionSlugs: <String>[
        'hidden-gems',
        'pretty-little-cafes',
        'slow-morning-energy',
        'solo-cafe-dates',
        'under-500',
        'independent-homegrown',
      ],
      cafeType: CafeType.independentRoastery,
      budgetBracket: BudgetBracket.under500,
      foodCategories: <FoodDrinkCategory>[
        FoodDrinkCategory.coffee,
        FoodDrinkCategory.coldBrew,
        FoodDrinkCategory.breakfast,
      ],
      facilities: <CafeFacility>[
        CafeFacility.wifi,
        CafeFacility.powerOutlets,
        CafeFacility.quietSeating,
        CafeFacility.specialtyBrew,
      ],
      samplePriceTier: 'Sample ₹₹',
      samplePriceNote:
          'Illustrative tier only — verified menu prices connect later',
      seatingNote:
          'Demo seating layout: window counter & two-top timber tables',
      whyPeopleLoveIt:
          'Demo editorial summary: demonstrates sunlit morning calm, tactile '
          'stoneware service, and solo-friendly window counters.',
      bestSuitedFor: <String>[
        'Solo morning reading',
        'Quiet pour-over appreciation',
        'Aesthetic weekend stop',
      ],
      whatToTry: <String>[
        'Single-Origin Pour Over (Demo Sample)',
        'Brown Butter Croissant (Demo Sample)',
      ],
      thingsToKnow: <String>[
        'This card is an isolated Demo Preview fixture.',
        'Verified street address, live hours, and third-party ratings are not yet connected.',
      ],
      isFeatured: true,
      gallery: <DemoGalleryPlate>[
        DemoGalleryPlate(
          plateTitle: 'Morning Counter · Plate 01',
          caption: 'Demo preview plate — natural daylight & oak joinery',
          toneHex: 0xFFDDCBB5,
          accentHex: 0xFF702638,
        ),
        DemoGalleryPlate(
          plateTitle: 'Pour-Over Bar · Plate 02',
          caption: 'Demo preview plate — tactile stoneware service',
          toneHex: 0xFFCBD7BC,
          accentHex: 0xFF344C3B,
        ),
        DemoGalleryPlate(
          plateTitle: 'Reading Alcove · Plate 03',
          caption: 'Demo preview plate — quiet corner seating',
          toneHex: 0xFFCDB99D,
          accentHex: 0xFF211713,
        ),
      ],
      sampleMenu: <SampleMenuItem>[
        SampleMenuItem(
          name: 'Single-Origin Pour Over (Demo)',
          category: 'Brew Bar',
          samplePriceLabel: 'Sample ₹260',
          note: 'Illustrative menu placeholder for layout preview',
        ),
        SampleMenuItem(
          name: 'Cardamom Cold Brew (Demo)',
          category: 'Cold Coffee',
          samplePriceLabel: 'Sample ₹280',
          note: 'Illustrative menu placeholder for layout preview',
        ),
        SampleMenuItem(
          name: 'Brown Butter Croissant (Demo)',
          category: 'Bakery',
          samplePriceLabel: 'Sample ₹240',
          note: 'Illustrative menu placeholder for layout preview',
        ),
      ],
    ),
    CafePreview(
      id: 'demo-churchgate-arcade-atelier',
      name: 'Arcade Espresso Atelier',
      stationSlug: 'churchgate',
      stationName: 'Churchgate',
      editorialSummary:
          'High stone arches, brass lamps, and crisp espresso tonics.',
      description:
          'Demo editorial preview tailored to heritage-quarter coffee rituals '
          'around Churchgate Station. Verified hours, addresses, and menus will '
          'replace this fixture once live data connects.',
      moodSlugs: <String>[
        'coffee-conversations',
        'date-spot',
        'aesthetic-cafes',
      ],
      collectionSlugs: <String>[
        'date-night-worthy',
        'coffee-conversations',
        'pretty-little-cafes',
        'premium-experiences',
        'late-afternoon-coffee',
      ],
      cafeType: CafeType.allDayCafe,
      budgetBracket: BudgetBracket.premium,
      foodCategories: <FoodDrinkCategory>[
        FoodDrinkCategory.coffee,
        FoodDrinkCategory.desserts,
      ],
      facilities: <CafeFacility>[
        CafeFacility.specialtyBrew,
        CafeFacility.quietSeating,
        CafeFacility.wifi,
      ],
      samplePriceTier: 'Sample ₹₹₹',
      samplePriceNote:
          'Illustrative tier only — verified menu prices connect later',
      seatingNote: 'Demo seating layout: marble two-tops & intimate lounge',
      whyPeopleLoveIt:
          'Demo editorial summary: captures Old Bombay stone architecture '
          'paired with unhurried evening espresso service.',
      bestSuitedFor: <String>[
        'First dates & evening conversations',
        'Post-museum heritage walk stop',
      ],
      whatToTry: <String>[
        'Espresso & Citrus Tonic (Demo Sample)',
        'Cortado (Demo Sample)',
      ],
      thingsToKnow: <String>[
        'This card is an isolated Demo Preview fixture.',
        'Ratings, hours, and verified reviews remain empty until connected.',
      ],
      isFeatured: true,
      gallery: <DemoGalleryPlate>[
        DemoGalleryPlate(
          plateTitle: 'Heritage Archway · Plate 01',
          caption: 'Demo preview plate — warm limestone & brass accents',
          toneHex: 0xFFD9C7AA,
          accentHex: 0xFF89632F,
        ),
        DemoGalleryPlate(
          plateTitle: 'Espresso Service · Plate 02',
          caption: 'Demo preview plate — evening espresso flight',
          toneHex: 0xFFE2C9CD,
          accentHex: 0xFF571D2A,
        ),
      ],
      sampleMenu: <SampleMenuItem>[
        SampleMenuItem(
          name: 'Espresso & Citrus Tonic (Demo)',
          category: 'Signatures',
          samplePriceLabel: 'Sample ₹310',
          note: 'Illustrative menu placeholder for layout preview',
        ),
        SampleMenuItem(
          name: 'Cortado (Demo)',
          category: 'Espresso',
          samplePriceLabel: 'Sample ₹220',
          note: 'Illustrative menu placeholder for layout preview',
        ),
      ],
    ),
    CafePreview(
      id: 'demo-lower-parel-mill-studio',
      name: 'Courtyard Workhouse',
      stationSlug: 'lower-parel',
      stationName: 'Lower Parel',
      editorialSummary: 'Long oak work tables built for focused afternoons.',
      description:
          'Demo editorial preview showcasing a work-friendly mill-loft layout '
          'near Lower Parel Station with generous table spacing and calm '
          'acoustics.',
      moodSlugs: <String>[
        'work-friendly',
        'coffee-conversations',
        'catch-up-with-friends',
      ],
      collectionSlugs: <String>[
        'work-from-cafe',
        'coffee-conversations',
        'friends-good-times',
        'under-500',
        'late-afternoon-coffee',
      ],
      cafeType: CafeType.allDayCafe,
      budgetBracket: BudgetBracket.under500,
      foodCategories: <FoodDrinkCategory>[
        FoodDrinkCategory.coffee,
        FoodDrinkCategory.coldBrew,
        FoodDrinkCategory.brunch,
      ],
      facilities: <CafeFacility>[
        CafeFacility.wifi,
        CafeFacility.powerOutlets,
        CafeFacility.workTables,
        CafeFacility.specialtyBrew,
      ],
      samplePriceTier: 'Sample ₹₹',
      samplePriceNote:
          'Illustrative tier only — verified menu prices connect later',
      seatingNote: 'Demo seating layout: communal study bench & booth tables',
      whyPeopleLoveIt:
          'Demo editorial summary: built around Work-From-Cafe essentials—'
          'outlets, supportive chairs, and daylight.',
      bestSuitedFor: <String>[
        'Deep laptop work sessions',
        'Creative team catch-ups',
      ],
      whatToTry: <String>[
        'Iced Americano (Demo Sample)',
        'Sourdough Tartine (Demo Sample)',
      ],
      thingsToKnow: <String>[
        'This card is an isolated Demo Preview fixture.',
        'Wi-Fi speed and outlet counts shown are illustrative placeholders.',
      ],
      isFeatured: true,
      gallery: <DemoGalleryPlate>[
        DemoGalleryPlate(
          plateTitle: 'Daylight Loft · Plate 01',
          caption: 'Demo preview plate — spacious work tables',
          toneHex: 0xFFCFDBC5,
          accentHex: 0xFF344C3B,
        ),
        DemoGalleryPlate(
          plateTitle: 'Filter Station · Plate 02',
          caption: 'Demo preview plate — batch brew & cold drip',
          toneHex: 0xFFDFCEB8,
          accentHex: 0xFFA64F35,
        ),
      ],
      sampleMenu: <SampleMenuItem>[
        SampleMenuItem(
          name: 'Iced Americano (Demo)',
          category: 'Espresso',
          samplePriceLabel: 'Sample ₹230',
          note: 'Illustrative menu placeholder for layout preview',
        ),
        SampleMenuItem(
          name: 'Sourdough Tartine (Demo)',
          category: 'All-Day Plates',
          samplePriceLabel: 'Sample ₹390',
          note: 'Illustrative menu placeholder for layout preview',
        ),
      ],
    ),
    CafePreview(
      id: 'demo-khar-veranda-house',
      name: 'Veranda Botanical Bar',
      stationSlug: 'khar-road',
      stationName: 'Khar Road',
      editorialSummary:
          'Shaded courtyard greenery, ceremonial matcha, and slow brews.',
      description:
          'Demo editorial preview representing a leaf-shaded cafe room near '
          'Khar Road Station for unhurried mornings, matcha rituals, and '
          'pet-friendly courtyard seating.',
      moodSlugs: <String>['hidden-gems', 'slow-mornings', 'date-spot'],
      collectionSlugs: <String>[
        'hidden-gems',
        'matcha-moments',
        'pet-friendly',
        'outdoor-seating',
        'date-night-worthy',
        'independent-homegrown',
      ],
      cafeType: CafeType.bakeryPatisserie,
      budgetBracket: BudgetBracket.under500,
      foodCategories: <FoodDrinkCategory>[
        FoodDrinkCategory.matcha,
        FoodDrinkCategory.desserts,
        FoodDrinkCategory.breakfast,
      ],
      facilities: <CafeFacility>[
        CafeFacility.outdoorTables,
        CafeFacility.quietSeating,
        CafeFacility.petFriendly,
        CafeFacility.specialtyBrew,
      ],
      samplePriceTier: 'Sample ₹₹',
      samplePriceNote:
          'Illustrative tier only — verified menu prices connect later',
      seatingNote: 'Demo seating layout: shaded veranda & cane armchairs',
      whyPeopleLoveIt:
          'Demo editorial summary: blends lush courtyard calm with botanical '
          'matcha pours and outdoor tables.',
      bestSuitedFor: <String>[
        'Unhurried weekend mornings',
        'Matcha & pastry pairings',
        'Outdoor courtyard hangs',
      ],
      whatToTry: <String>[
        'Matcha Oat Latte (Demo Sample)',
        'Fig & Honey Brioche (Demo Sample)',
      ],
      thingsToKnow: <String>[
        'This card is an isolated Demo Preview fixture.',
        'Pet policies for real venues will be verified upon onboarding.',
      ],
      isFeatured: true,
      gallery: <DemoGalleryPlate>[
        DemoGalleryPlate(
          plateTitle: 'Shaded Veranda · Plate 01',
          caption: 'Demo preview plate — pistachio foliage & terracotta floor',
          toneHex: 0xFFC8D5B4,
          accentHex: 0xFF344C3B,
        ),
        DemoGalleryPlate(
          plateTitle: 'Morning Table · Plate 02',
          caption: 'Demo preview plate — linen napkins & ceramic cups',
          toneHex: 0xFFE3D3B8,
          accentHex: 0xFFA64F35,
        ),
      ],
      sampleMenu: <SampleMenuItem>[
        SampleMenuItem(
          name: 'Matcha Oat Latte (Demo)',
          category: 'Matcha & Botanicals',
          samplePriceLabel: 'Sample ₹320',
          note: 'Illustrative menu placeholder for layout preview',
        ),
        SampleMenuItem(
          name: 'Fig & Honey Brioche (Demo)',
          category: 'Bakery',
          samplePriceLabel: 'Sample ₹270',
          note: 'Illustrative menu placeholder for layout preview',
        ),
      ],
    ),
    CafePreview(
      id: 'demo-dadar-terracotta-corner',
      name: 'Terracotta Corner Room',
      stationSlug: 'dadar',
      stationName: 'Dadar',
      editorialSummary:
          'Quiet neighbourhood refuge with accessible daily filter pours.',
      description:
          'Demo editorial preview demonstrating how compact, budget-friendly '
          'neighbourhood hidden gems around Dadar Station will be showcased.',
      moodSlugs: <String>['hidden-gems', 'quiet-corners', 'slow-mornings'],
      collectionSlugs: <String>[
        'hidden-gems',
        'under-300',
        'solo-cafe-dates',
        'slow-morning-energy',
        'independent-homegrown',
      ],
      cafeType: CafeType.neighbourhoodCafe,
      budgetBracket: BudgetBracket.under300,
      foodCategories: <FoodDrinkCategory>[
        FoodDrinkCategory.coffee,
        FoodDrinkCategory.breakfast,
      ],
      facilities: <CafeFacility>[
        CafeFacility.quietSeating,
        CafeFacility.wifi,
        CafeFacility.powerOutlets,
        CafeFacility.accessible,
      ],
      samplePriceTier: 'Sample ₹',
      samplePriceNote:
          'Illustrative tier only — verified menu prices connect later',
      seatingNote: 'Demo seating layout: cosy corner benches & solo bar',
      whyPeopleLoveIt:
          'Demo editorial summary: approachable daily filter coffee paired '
          'with quiet Shivaji Park neighbourhood calm.',
      bestSuitedFor: <String>[
        'Under-₹300 daily coffee stops',
        'Post-walk morning reading',
      ],
      whatToTry: <String>['South Indian Filter Reserve (Demo Sample)'],
      thingsToKnow: <String>['This card is an isolated Demo Preview fixture.'],
      gallery: <DemoGalleryPlate>[
        DemoGalleryPlate(
          plateTitle: 'Corner Nook · Plate 01',
          caption: 'Demo preview plate — warm plaster & soft lamp light',
          toneHex: 0xFFE2CDBB,
          accentHex: 0xFFA64F35,
        ),
      ],
      sampleMenu: <SampleMenuItem>[
        SampleMenuItem(
          name: 'South Indian Filter Reserve (Demo)',
          category: 'Filter',
          samplePriceLabel: 'Sample ₹180',
          note: 'Illustrative menu placeholder for layout preview',
        ),
      ],
    ),
    CafePreview(
      id: 'demo-marine-lines-promenade',
      name: 'Promenade Sunset Room',
      stationSlug: 'marine-lines',
      stationName: 'Marine Lines',
      editorialSummary:
          'Art Deco corner frames, coastal light, and sweet plates.',
      description:
          'Demo editorial preview showcasing sunset coffee and dessert '
          'discovery moments near Marine Lines and the seafront promenade.',
      moodSlugs: <String>[
        'date-spot',
        'aesthetic-cafes',
        'catch-up-with-friends',
      ],
      collectionSlugs: <String>[
        'sunset-cafes',
        'sweet-tooth-heaven',
        'date-night-worthy',
        'pretty-little-cafes',
        'under-500',
      ],
      cafeType: CafeType.bakeryPatisserie,
      budgetBracket: BudgetBracket.under500,
      foodCategories: <FoodDrinkCategory>[
        FoodDrinkCategory.desserts,
        FoodDrinkCategory.coldBrew,
        FoodDrinkCategory.coffee,
      ],
      facilities: <CafeFacility>[
        CafeFacility.outdoorTables,
        CafeFacility.specialtyBrew,
      ],
      samplePriceTier: 'Sample ₹₹',
      samplePriceNote:
          'Illustrative tier only — verified menu prices connect later',
      seatingNote: 'Demo seating layout: sea-breeze window seats & dessert bar',
      whyPeopleLoveIt:
          'Demo editorial summary: catches golden-hour Deco light with cold '
          'brews and plated patisserie.',
      bestSuitedFor: <String>[
        'Sunset walks & dessert stops',
        'Evening date catch-ups',
      ],
      whatToTry: <String>[
        'Burnt Basque Cheesecake (Demo Sample)',
        'Cold Brew Tonic (Demo Sample)',
      ],
      thingsToKnow: <String>['This card is an isolated Demo Preview fixture.'],
      isFeatured: true,
      gallery: <DemoGalleryPlate>[
        DemoGalleryPlate(
          plateTitle: 'Golden Hour Window · Plate 01',
          caption: 'Demo preview plate — Deco pastel & evening light',
          toneHex: 0xFFE7CED3,
          accentHex: 0xFFA52D45,
        ),
      ],
      sampleMenu: <SampleMenuItem>[
        SampleMenuItem(
          name: 'Burnt Basque Cheesecake (Demo)',
          category: 'Patisserie',
          samplePriceLabel: 'Sample ₹320',
          note: 'Illustrative menu placeholder for layout preview',
        ),
      ],
    ),
    CafePreview(
      id: 'demo-andheri-foundry-table',
      name: 'Foundry Coffee Table',
      stationSlug: 'andheri',
      stationName: 'Andheri',
      editorialSummary:
          'Spacious group tables, brunch plates, and steady outlets.',
      description:
          'Demo editorial preview illustrating social and work-friendly cafe '
          'discovery near Andheri and Versova.',
      moodSlugs: <String>[
        'catch-up-with-friends',
        'work-friendly',
        'coffee-conversations',
      ],
      collectionSlugs: <String>[
        'friends-good-times',
        'work-from-cafe',
        'coffee-conversations',
        'outdoor-seating',
        'under-500',
      ],
      cafeType: CafeType.allDayCafe,
      budgetBracket: BudgetBracket.under500,
      foodCategories: <FoodDrinkCategory>[
        FoodDrinkCategory.brunch,
        FoodDrinkCategory.coldBrew,
        FoodDrinkCategory.coffee,
      ],
      facilities: <CafeFacility>[
        CafeFacility.wifi,
        CafeFacility.powerOutlets,
        CafeFacility.workTables,
        CafeFacility.outdoorTables,
      ],
      samplePriceTier: 'Sample ₹₹',
      samplePriceNote:
          'Illustrative tier only — verified menu prices connect later',
      seatingNote: 'Demo seating layout: four-top tables & terrace benches',
      whyPeopleLoveIt:
          'Demo editorial summary: flexible seating that scales from '
          'afternoon script-writing to lively friend brunches.',
      bestSuitedFor: <String>['Friend catch-ups', 'Afternoon remote work'],
      whatToTry: <String>[
        'Cascara Fizz (Demo Sample)',
        'Roasted Mushroom Toast (Demo Sample)',
      ],
      thingsToKnow: <String>['This card is an isolated Demo Preview fixture.'],
      gallery: <DemoGalleryPlate>[
        DemoGalleryPlate(
          plateTitle: 'Communal Room · Plate 01',
          caption: 'Demo preview plate — warm timber & open glass frontage',
          toneHex: 0xFFD5C4AE,
          accentHex: 0xFF211713,
        ),
      ],
      sampleMenu: <SampleMenuItem>[
        SampleMenuItem(
          name: 'Cascara Fizz (Demo)',
          category: 'Cold Coffee',
          samplePriceLabel: 'Sample ₹250',
          note: 'Illustrative menu placeholder for layout preview',
        ),
        SampleMenuItem(
          name: 'Roasted Mushroom Toast (Demo)',
          category: 'All-Day Plates',
          samplePriceLabel: 'Sample ₹340',
          note: 'Illustrative menu placeholder for layout preview',
        ),
      ],
    ),
  ];

  static Station? stationBySlug(String slug) {
    for (final station in stations) {
      if (station.slug == slug) {
        return station;
      }
    }
    return null;
  }

  static Mood? moodBySlug(String slug) {
    for (final mood in moods) {
      if (mood.slug == slug) {
        return mood;
      }
    }
    return null;
  }

  static DiscoveryCollection? collectionBySlug(String slug) {
    for (final collection in collections) {
      if (collection.slug == slug) {
        return collection;
      }
    }
    return null;
  }

  static CafePreview? cafeById(String id) {
    for (final cafe in demoCafes) {
      if (cafe.id == id) {
        return cafe;
      }
    }
    return null;
  }
}
