import 'package:vibora/features/explore/domain/entities/station.dart';

/// Scalable Mumbai Suburban Railway station & neighbourhood dossier catalog.
///
/// Covers key Western, Central, Harbour, and Trans-Harbour stations.
/// Factual historical & architectural statements include source references and
/// `lastVerifiedDate` (`2026-12-07`). Editorial personas and taglines are
/// creative descriptors, not official civic nicknames. Stations without full
/// local research yet carry [StationResearchStatus.pendingDossier].
abstract final class MumbaiStationsData {
  static const String verifiedDate = '2026-12-07';

  static const List<Station> stations = <Station>[
    // ── FEATURED VERIFIED DOSSIERS ───────────────────────────────────────────
    Station(
      id: 'st-bandra',
      name: 'Bandra',
      slug: 'bandra',
      city: 'Mumbai',
      corridors: <RailwayCorridor>[
        RailwayCorridor.western,
        RailwayCorridor.harbour,
      ],
      editorialPersona: 'Queen of the Suburbs',
      tagline: 'Where old Bombay charm meets a new generation of culture, creativity, and coffee.',
      introduction:
          'From 16th-century Jesuit churches and East Indian gaothan lanes to '
          'contemporary roasteries tucked inside heritage bungalows, Bandra '
          'bridges old coastal Bombay with Mumbai’s creative youth culture.',
      palette: NeighbourhoodPalette(
        heroBackgroundHex: 0xFFDCCBB5,
        surfaceTintHex: 0xFFF3E9DC,
        accentHex: 0xFF702638,
        inkHex: 0xFF211713,
        motifLabel: 'Gaothan Veranda · Terracotta & Burgundy',
      ),
      knownFor: <NeighbourhoodKnownFor>[
        NeighbourhoodKnownFor.heritage,
        NeighbourhoodKnownFor.architecture,
        NeighbourhoodKnownFor.streetCulture,
        NeighbourhoodKnownFor.food,
        NeighbourhoodKnownFor.art,
        NeighbourhoodKnownFor.independentBusinesses,
      ],
      researchStatus: StationResearchStatus.verifiedEditorial,
      story: NeighbourhoodStory(
        development:
            'Originally a cluster of coastal fishing settlements, Bandra was '
            'granted to the Portuguese Jesuit order in the 16th century before '
            'coming under Maratha and later British control. The Mahim Causeway, '
            'completed in 1845, physically linked Bandra to Bombay Island.',
        culturalPersonality:
            'Steeped in East Indian Catholic traditions alongside cosmopolitan '
            'suburban life, Bandra blends quiet gaothan bylanes with art, '
            'independent design studios, and evening promenades.',
        architecturalCharacter:
            'Single- and double-storied heritage cottages featuring wooden '
            'verandahs, pitched Mangalore-tile roofs, and shell-pane windows '
            'stand beside mid-century bungalows and modern apartments.',
        famousStreetsAndLandmarks:
            'Mount Mary Basilica, St. Andrew’s Church, Bandra Fort (Castella '
            'de Aguada), Bandstand Promenade, Hill Road, and Chapel Road.',
        cafeCulture:
            'Many of Mumbai’s independent specialty coffee rooms and dessert '
            'ateliers operate inside adapted bungalow ground floors and quiet '
            'garden courtyards off Pali and Ranwar.',
        sourceNote:
            'Summarised from Mumbai heritage records and Bandra civic history.',
        lastVerifiedDate: verifiedDate,
      ),
      facts: <VerifiedFact>[
        VerifiedFact(
          title: 'Mahim Causeway Link (1845)',
          detail:
              'Completed in 1845 with philanthropic funding led by Lady Jamsetjee '
              'Jeejeebhoy, linking Salsette Island (Bandra) to Mahim.',
          category: 'Urban History',
          sourceName: 'Mumbai Heritage Conservation Society / Wikipedia',
          sourceUrl: 'https://en.wikipedia.org/wiki/Bandra',
          lastVerifiedDate: verifiedDate,
        ),
        VerifiedFact(
          title: 'Early 17th-Century Churches',
          detail:
              'St. Andrew’s Church dates to the early 1600s Portuguese Jesuit '
              'period, making it one of Mumbai’s oldest standing churches.',
          category: 'Heritage',
          sourceName: 'Archdiocese / Civic Heritage Records',
          sourceUrl:
              'https://en.wikipedia.org/wiki/St._Andrew%27s_Church,_Mumbai',
          lastVerifiedDate: verifiedDate,
        ),
      ],
    ),
    Station(
      id: 'st-churchgate',
      name: 'Churchgate',
      slug: 'churchgate',
      city: 'Mumbai',
      corridors: <RailwayCorridor>[RailwayCorridor.western],
      editorialPersona: 'Old Bombay Charm',
      tagline: 'Victorian Gothic colonnades, sunlit maidans, and heritage espresso rooms.',
      introduction:
          'Named after a 17th-century gate in the old Bombay Fort walls '
          'leading toward St. Thomas Cathedral, Churchgate anchors the city’s '
          'UNESCO-recognised architectural heart.',
      palette: NeighbourhoodPalette(
        heroBackgroundHex: 0xFFD8C6A8,
        surfaceTintHex: 0xFFF2E9D9,
        accentHex: 0xFF89632F,
        inkHex: 0xFF211713,
        motifLabel: 'Basalt Gothic & Art Deco Brass',
      ),
      knownFor: <NeighbourhoodKnownFor>[
        NeighbourhoodKnownFor.architecture,
        NeighbourhoodKnownFor.heritage,
        NeighbourhoodKnownFor.art,
        NeighbourhoodKnownFor.food,
      ],
      researchStatus: StationResearchStatus.verifiedEditorial,
      story: NeighbourhoodStory(
        development:
            'After the British Fort walls were dismantled in the 1860s, '
            'monumental civic buildings rose east of Oval Maidan while early '
            '20th-century Backbay Reclamation shaped the Art Deco precinct to '
            'the west.',
        culturalPersonality:
            'Crisp, academic, and unhurried in the mornings—defined by '
            'colleges, cricket on the Oval, legal chambers, and historic Irani '
            'and contemporary cafes.',
        architecturalCharacter:
            'Part of the UNESCO World Heritage "Victorian Gothic and Art Deco '
            'Ensembles of Mumbai," pairing dark Malad-basalt Gothic stone '
            'across the maidan with pastel Streamline Moderne facades.',
        famousStreetsAndLandmarks:
            'Oval Maidan, Mumbai University Convocation Hall, Rajabai Clock '
            'Tower, Bombay High Court, Eros Cinema, and Veer Nariman Road.',
        cafeCulture:
            'Morning filter coffees before lectures, quiet bookshop-adjacent '
            'tables, and late-afternoon espresso stops near Horniman Circle.',
        sourceNote: 'UNESCO World Heritage Centre & Art Deco Mumbai.',
        lastVerifiedDate: verifiedDate,
      ),
      facts: <VerifiedFact>[
        VerifiedFact(
          title: 'UNESCO World Heritage Ensemble',
          detail:
              'The Victorian Gothic and Art Deco Ensembles facing Oval Maidan '
              'were inscribed by UNESCO in 2018.',
          category: 'Architecture',
          sourceName: 'UNESCO World Heritage Centre',
          sourceUrl: 'https://whc.unesco.org/en/list/1480/',
          lastVerifiedDate: verifiedDate,
        ),
        VerifiedFact(
          title: 'Origin of the Name "Churchgate"',
          detail:
              'Named for one of the three gates in Bombay’s 18th-century fort '
              'walls that opened directly toward St. Thomas Cathedral.',
          category: 'History',
          sourceName: 'Mumbai City District Gazetteer',
          sourceUrl: 'https://mumbaicity.gov.in/',
          lastVerifiedDate: verifiedDate,
        ),
      ],
    ),
    Station(
      id: 'st-marine-lines',
      name: 'Marine Lines',
      slug: 'marine-lines',
      city: 'Mumbai',
      corridors: <RailwayCorridor>[RailwayCorridor.western],
      editorialPersona: 'Sunsets and Sea Breeze',
      tagline: 'Sweeping Art Deco balconies facing the Arabian Sea horizon.',
      introduction:
          'Steps from Marine Drive’s sweeping crescent promenade, Marine Lines '
          'carries coastal calm, pastel Art Deco apartments, and golden-hour '
          'walks.',
      palette: NeighbourhoodPalette(
        heroBackgroundHex: 0xFFD0D8C8,
        surfaceTintHex: 0xFFECEFE6,
        accentHex: 0xFF344C3B,
        inkHex: 0xFF211713,
        motifLabel: 'Seafront Deco · Champagne & Forest',
      ),
      knownFor: <NeighbourhoodKnownFor>[
        NeighbourhoodKnownFor.architecture,
        NeighbourhoodKnownFor.beaches,
        NeighbourhoodKnownFor.heritage,
        NeighbourhoodKnownFor.food,
      ],
      researchStatus: StationResearchStatus.verifiedEditorial,
      story: NeighbourhoodStory(
        development:
            'Created through the Backbay Reclamation Scheme of the 1920s–30s '
            'and named after the Marine Battalion lines once stationed nearby, '
            'the strip quickly became a showcase of modern Bombay living.',
        culturalPersonality:
            'Reflective and breeze-swept: students, evening walkers on the '
            'tetrapods, and heritage theatre goers linger between seafront and '
            'bylanes.',
        architecturalCharacter:
            'Streamline Moderne Art Deco residences built in the 1930s–40s '
            'featuring nautical porthole motifs, rounded corner balconies, '
            'terrazzo floors, and horizontal sun-breakers.',
        famousStreetsAndLandmarks:
            'Marine Drive Promenade, Liberty Cinema, Metro Cinema, Princess '
            'Street, and the Parsi Gymkhana seafront stretch.',
        cafeCulture:
            'Early-evening cold brews and slow dessert stops paired with walks '
            'along the Arabian Sea curve.',
        sourceNote: 'Art Deco Mumbai & UNESCO Ensemble documentation.',
        lastVerifiedDate: verifiedDate,
      ),
      facts: <VerifiedFact>[
        VerifiedFact(
          title: 'Second-Largest Art Deco Collection',
          detail:
              'Mumbai’s Marine Drive and Oval precinct holds the world’s '
              'second-largest concentration of Art Deco buildings after Miami.',
          category: 'Architecture',
          sourceName: 'Art Deco Mumbai / UNESCO',
          sourceUrl: 'https://www.artdecomumbai.com/',
          lastVerifiedDate: verifiedDate,
        ),
      ],
    ),
    Station(
      id: 'st-lower-parel',
      name: 'Lower Parel',
      slug: 'lower-parel',
      city: 'Mumbai',
      corridors: <RailwayCorridor>[RailwayCorridor.western],
      editorialPersona: 'Coffee Meets Corporate',
      tagline: '19th-century cotton mill brickwork reimagined into airy design lofts.',
      introduction:
          'Once the engine room of Bombay’s cotton textile mills, Lower Parel '
          'now pairs industrial chimneys and brick warehouses with design '
          'studios, towers, and specialty coffee bars.',
      palette: NeighbourhoodPalette(
        heroBackgroundHex: 0xFFDCC5B7,
        surfaceTintHex: 0xFFF3E6DE,
        accentHex: 0xFFA64F35,
        inkHex: 0xFF211713,
        motifLabel: 'Mill Brick & Burnt Terracotta',
      ),
      knownFor: <NeighbourhoodKnownFor>[
        NeighbourhoodKnownFor.architecture,
        NeighbourhoodKnownFor.food,
        NeighbourhoodKnownFor.art,
        NeighbourhoodKnownFor.nightlife,
      ],
      researchStatus: StationResearchStatus.verifiedEditorial,
      story: NeighbourhoodStory(
        development:
            'From the mid-19th century, proximity to rail lines made Lower '
            'Parel the core of Bombay’s textile mill belt. After mill closures '
            'in the late 20th century, sprawling mill compounds underwent '
            'adaptive reuse and high-rise redevelopment.',
        culturalPersonality:
            'Fast-paced weekday creative and corporate energy that settles into '
            'gallery visits, book talks, and evening dining inside brick '
            'courtyards.',
        architecturalCharacter:
            'High-ceilinged basalt and red-brick industrial sheds, tall '
            'chimneys, and steel trusses standing beside glass corporate '
            'towers.',
        famousStreetsAndLandmarks:
            'Senapati Bapat Marg, Phoenix Mill Compound, Kamala Mills, and '
            'Todi Mills cultural spaces.',
        cafeCulture:
            'Built for laptop mornings, design reviews, and post-work espresso '
            'catch-ups under tall industrial ceilings.',
        sourceNote: 'Mumbai industrial textile district urban history.',
        lastVerifiedDate: verifiedDate,
      ),
      facts: <VerifiedFact>[
        VerifiedFact(
          title: 'Bombay’s 19th-Century Textile Heartland',
          detail:
              'Lower Parel formed a central part of Bombay’s historic cotton '
              'textile district, with iconic brick mill compounds later adapted '
              'into commercial and cultural quarters.',
          category: 'Industrial Heritage',
          sourceName: 'Wikipedia / Urban Design Research',
          sourceUrl: 'https://en.wikipedia.org/wiki/Lower_Parel',
          lastVerifiedDate: verifiedDate,
        ),
      ],
    ),
    Station(
      id: 'st-dadar',
      name: 'Dadar',
      slug: 'dadar',
      city: 'Mumbai',
      corridors: <RailwayCorridor>[
        RailwayCorridor.western,
        RailwayCorridor.central,
      ],
      editorialPersona: 'Heart of Planned Bombay',
      tagline: 'Tree-lined Shivaji Park avenues, Tropical Deco balconies, and everyday warmth.',
      introduction:
          'Connecting Mumbai’s Western and Central corridors, Dadar combines '
          'early 20th-century planned residential neighbourhoods with flower '
          'markets, Marathi theatre culture, and quiet morning cafes.',
      palette: NeighbourhoodPalette(
        heroBackgroundHex: 0xFFD4DBC7,
        surfaceTintHex: 0xFFEDF0E4,
        accentHex: 0xFF596443,
        inkHex: 0xFF211713,
        motifLabel: 'Shivaji Park Canopy · Olive & Sand',
      ),
      knownFor: <NeighbourhoodKnownFor>[
        NeighbourhoodKnownFor.heritage,
        NeighbourhoodKnownFor.architecture,
        NeighbourhoodKnownFor.streetCulture,
        NeighbourhoodKnownFor.food,
      ],
      researchStatus: StationResearchStatus.verifiedEditorial,
      story: NeighbourhoodStory(
        development:
            'Planned under the Bombay City Improvement Trust’s Dadar-Matunga '
            'scheme at the turn of the 20th century to ease overcrowding in '
            'South Bombay, introducing gridded avenues and public parks.',
        culturalPersonality:
            'Deeply rooted in community life—morning cricketers at Shivaji '
            'Park, historic flower markets at dawn, and lively theatre halls.',
        architecturalCharacter:
            'Low-rise cooperative housing blocks, chawls, and 1930s–40s '
            '"Tropical Deco" residential buildings with curved balconies and '
            'shaded overhangs.',
        famousStreetsAndLandmarks:
            'Shivaji Park, Dadar Flower Market, Shivaji Mandir Theatre, Chaitya '
            'Bhoomi, and Dadar Chowpatty.',
        cafeCulture:
            'Unpretentious neighbourhood coffee rooms around Shivaji Park '
            'designed for quiet reading and early-morning walks.',
        sourceNote:
            'City Improvement Trust planning history & Art Deco Mumbai.',
        lastVerifiedDate: verifiedDate,
      ),
      facts: <VerifiedFact>[
        VerifiedFact(
          title: 'Mumbai’s First Planned Suburban Scheme',
          detail:
              'Launched around 1899–1900 by the Bombay City Improvement Trust, '
              'Dadar-Matunga pioneered gridded avenues and open parks after the '
              '1896 plague.',
          category: 'Urban Planning',
          sourceName: 'Art Deco Mumbai / Civic Planning History',
          sourceUrl: 'https://www.artdecomumbai.com/',
          lastVerifiedDate: verifiedDate,
        ),
      ],
    ),
    Station(
      id: 'st-andheri',
      name: 'Andheri',
      slug: 'andheri',
      city: 'Mumbai',
      corridors: <RailwayCorridor>[
        RailwayCorridor.western,
        RailwayCorridor.harbour,
      ],
      editorialPersona: 'Always On The Move',
      tagline: 'Film studios, Versova’s coastal lanes, and round-the-clock creative energy.',
      introduction:
          'One of Mumbai’s busiest cross-suburban junctions—linking rail and '
          'Metro—Andheri stretches from bustling production offices to '
          'Versova’s leafy lanes and indigenous Koli coastline.',
      palette: NeighbourhoodPalette(
        heroBackgroundHex: 0xFFE2C9CD,
        surfaceTintHex: 0xFFF5E9EB,
        accentHex: 0xFFA52D45,
        inkHex: 0xFF211713,
        motifLabel: 'Studio Reel & Rich Cherry',
      ),
      knownFor: <NeighbourhoodKnownFor>[
        NeighbourhoodKnownFor.streetCulture,
        NeighbourhoodKnownFor.food,
        NeighbourhoodKnownFor.beaches,
        NeighbourhoodKnownFor.independentBusinesses,
      ],
      researchStatus: StationResearchStatus.verifiedEditorial,
      story: NeighbourhoodStory(
        development:
            'Named after historic village settlements, Andheri grew from salt '
            'pans and agricultural pockets into a sprawling residential hub '
            'anchored by film, television, and digital media studios.',
        culturalPersonality:
            'Energetic, eclectic, and nocturnal—writers, actors, students, and '
            'founders fill neighbourhood cafes across Lokhandwala and Versova.',
        architecturalCharacter:
            'Contemporary high-rises mixed with low-rise bungalow pockets in '
            'Seven Bungalows and Aram Nagar, alongside ancient Mahakali rock '
            'caves inland.',
        famousStreetsAndLandmarks:
            'Versova Beach & Koli Village, Aram Nagar creative bungalows, '
            'Seven Bungalows, and Mahakali Caves.',
        cafeCulture:
            'Dense clusters of script-writing tables, late-evening dessert '
            'spots, and community-driven indie coffee corners in Versova.',
        sourceNote: 'Andheri & Mahakali Caves historical records.',
        lastVerifiedDate: verifiedDate,
      ),
      facts: <VerifiedFact>[
        VerifiedFact(
          title: 'Ancient Mahakali (Kondivite) Caves',
          detail:
              'Located in Andheri East, this group of 19 rock-cut Buddhist '
              'caves dates between the 1st century BCE and 6th century CE.',
          category: 'Archaeology',
          sourceName: 'Archaeological Survey / Wikipedia',
          sourceUrl: 'https://en.wikipedia.org/wiki/Mahakali_Caves',
          lastVerifiedDate: verifiedDate,
        ),
      ],
    ),
    Station(
      id: 'st-csmt',
      name: 'CSMT',
      slug: 'csmt',
      city: 'Mumbai',
      corridors: <RailwayCorridor>[
        RailwayCorridor.central,
        RailwayCorridor.harbour,
      ],
      editorialPersona: 'Grand Railway Crown',
      tagline: 'Spire-topped Victorian Gothic grandeur anchoring the historic Fort precinct.',
      introduction:
          'Chhatrapati Shivaji Maharaj Terminus is Mumbai’s most celebrated '
          'architectural terminus, opening straight onto Fort’s booklined '
          'streets, galleries, and century-old heritage avenues.',
      palette: NeighbourhoodPalette(
        heroBackgroundHex: 0xFFD7C4AC,
        surfaceTintHex: 0xFFF2E6D6,
        accentHex: 0xFF571D2A,
        inkHex: 0xFF211713,
        motifLabel: 'Gothic Dome & Deep Oxblood',
      ),
      knownFor: <NeighbourhoodKnownFor>[
        NeighbourhoodKnownFor.architecture,
        NeighbourhoodKnownFor.heritage,
        NeighbourhoodKnownFor.art,
        NeighbourhoodKnownFor.food,
      ],
      researchStatus: StationResearchStatus.verifiedEditorial,
      story: NeighbourhoodStory(
        development:
            'Completed in 1887 as Victoria Terminus to mark India’s expanding '
            'railways, the station became the administrative and symbolic heart '
            'of the historic Fort business district.',
        culturalPersonality:
            'Ceremonial and bustling by day, serene on weekend mornings when '
            'heritage walkers and art lovers gather around Kala Ghoda.',
        architecturalCharacter:
            'Designed by F. W. Stevens in High Victorian Gothic Revival style '
            'fused with traditional Indian carved stone motifs, domes, and '
            'turrets.',
        famousStreetsAndLandmarks:
            'CSMT UNESCO Terminus, BMC Headquarters, Flora Fountain, Asiatic '
            'Society Town Hall, and Kala Ghoda Art Precinct.',
        cafeCulture:
            'A crossroads of heritage bakeries, art-gallery coffee counters, '
            'and intimate espresso rooms tucked in Fort’s stone lanes.',
        sourceNote: 'UNESCO World Heritage & Mumbai City Collectorate.',
        lastVerifiedDate: verifiedDate,
      ),
      facts: <VerifiedFact>[
        VerifiedFact(
          title: 'UNESCO World Heritage Station (2004)',
          detail:
              'Completed in 1887 by architect Frederick William Stevens, CSMT '
              'was inscribed by UNESCO in 2004 for its Indo-Gothic synthesis.',
          category: 'Architecture',
          sourceName: 'UNESCO World Heritage Centre',
          sourceUrl: 'https://whc.unesco.org/en/list/945/',
          lastVerifiedDate: verifiedDate,
        ),
      ],
    ),
    Station(
      id: 'st-vile-parle',
      name: 'Vile Parle',
      slug: 'vile-parle',
      city: 'Mumbai',
      corridors: <RailwayCorridor>[
        RailwayCorridor.western,
        RailwayCorridor.harbour,
      ],
      editorialPersona: 'Main Character Energy · Juhu Gateway',
      tagline: 'Campus bookstores, quiet Parle wadis, and the coastal road into Juhu.',
      introduction:
          'Rooted in educational institutions and traditional wadis on one '
          'side, Vile Parle also serves as the closest suburban rail gateway '
          'to Juhu’s seafront avenues.',
      palette: NeighbourhoodPalette(
        heroBackgroundHex: 0xFFDDCBB5,
        surfaceTintHex: 0xFFF3EADB,
        accentHex: 0xFF89632F,
        inkHex: 0xFF211713,
        motifLabel: 'Campus Breeze & Antique Brass',
      ),
      knownFor: <NeighbourhoodKnownFor>[
        NeighbourhoodKnownFor.heritage,
        NeighbourhoodKnownFor.beaches,
        NeighbourhoodKnownFor.food,
        NeighbourhoodKnownFor.streetCulture,
      ],
      researchStatus: StationResearchStatus.verifiedEditorial,
      story: NeighbourhoodStory(
        development:
            'Named after the historic villages of Vadla and Pali, Vile Parle '
            'developed around early 20th-century nationalist schools while '
            'adjacent Juhu grew into a celebrated seaside retreat.',
        culturalPersonality:
            'Youthful campus energy blends with unhurried family neighbourhoods '
            'and sunset trips toward Juhu Beach.',
        architecturalCharacter:
            'Early mid-century residential bungalows, academic campuses, and '
            'coastal modern villas west toward Juhu.',
        famousStreetsAndLandmarks:
            'Juhu Beach, Prithvi Theatre (Juhu), Mithibai & NMIMS campus '
            'quarter, and Parle Tilak lanes.',
        cafeCulture:
            'Student study spots near the college belt alongside sunlit '
            'coastal brunch rooms and theatre-side coffee counters in Juhu.',
        sourceNote: 'Suburban civic history of Vile Parle & Juhu.',
        lastVerifiedDate: verifiedDate,
      ),
      facts: <VerifiedFact>[
        VerifiedFact(
          title: 'Gateway to Juhu’s Coastal Quarter',
          detail:
              'Vile Parle West connects directly to Juhu, home to Juhu Beach '
              'and cultural landmarks such as Prithvi Theatre.',
          category: 'Geography & Culture',
          sourceName: 'Mumbai Suburban Civic Records',
          sourceUrl: 'https://en.wikipedia.org/wiki/Vile_Parle',
          lastVerifiedDate: verifiedDate,
        ),
      ],
    ),
    Station(
      id: 'st-byculla',
      name: 'Byculla',
      slug: 'byculla',
      city: 'Mumbai',
      corridors: <RailwayCorridor>[RailwayCorridor.central],
      editorialPersona: 'Victorian Gardens & Museum Lanes',
      tagline: 'Mumbai’s oldest museum, botanical grounds, and quiet stone heritage.',
      introduction:
          'An early 19th-century garden suburb turned mill quarter, Byculla '
          'preserves Palladian museum halls, Gothic spires, and one of India’s '
          'oldest railway stops.',
      palette: NeighbourhoodPalette(
        heroBackgroundHex: 0xFFCFD8CA,
        surfaceTintHex: 0xFFECF0E7,
        accentHex: 0xFF344C3B,
        inkHex: 0xFF211713,
        motifLabel: 'Botanical Lawn & Forest Stone',
      ),
      knownFor: <NeighbourhoodKnownFor>[
        NeighbourhoodKnownFor.heritage,
        NeighbourhoodKnownFor.architecture,
        NeighbourhoodKnownFor.art,
        NeighbourhoodKnownFor.nature,
      ],
      researchStatus: StationResearchStatus.verifiedEditorial,
      story: NeighbourhoodStory(
        development:
            'Expanding beyond the old Fort walls in the late 18th and 19th '
            'centuries, Byculla became home to grand merchant estates before '
            'growing alongside the Great Indian Peninsula Railway.',
        culturalPersonality:
            'Unhurried and historic, anchored by museum visitors, botanical '
            'gardens, and long-standing neighbourhood bakeries.',
        architecturalCharacter:
            'Palladian Renaissance-revival interiors at Dr. Bhau Daji Lad '
            'Museum, Victorian synagogues, and Gothic church spires.',
        famousStreetsAndLandmarks:
            'Dr. Bhau Daji Lad Museum (1872), Rani Baug Botanical Gardens, '
            'Magen David Synagogue (1861), and Gloria Church.',
        cafeCulture:
            'Quiet, heritage-adjacent coffee moments suited to museum '
            'afternoons and slow Sunday walks.',
        sourceNote: 'Dr. Bhau Daji Lad Museum & MMR Heritage records.',
        lastVerifiedDate: verifiedDate,
      ),
      facts: <VerifiedFact>[
        VerifiedFact(
          title: 'Mumbai’s Oldest Museum (1872)',
          detail:
              'Dr. Bhau Daji Lad Museum opened to the public in 1872 in Byculla '
              'as the Victoria and Albert Museum.',
          category: 'Heritage',
          sourceName: 'Dr. Bhau Daji Lad Museum / Civic Records',
          sourceUrl: 'https://en.wikipedia.org/wiki/Dr._Bhau_Daji_Lad_Museum',
          lastVerifiedDate: verifiedDate,
        ),
      ],
    ),
    Station(
      id: 'st-matunga',
      name: 'Matunga',
      slug: 'matunga',
      city: 'Mumbai',
      corridors: <RailwayCorridor>[RailwayCorridor.central],
      editorialPersona: 'Filter Coffee & Deco Avenues',
      tagline: 'Rain-tree canopies, heritage South Indian coffee houses, and planned avenues.',
      introduction:
          'Conceived alongside Dadar as Mumbai’s pioneering planned township, '
          'Matunga blends Art Deco residential blocks with timeless South '
          'Indian filter coffee culture.',
      palette: NeighbourhoodPalette(
        heroBackgroundHex: 0xFFD6CEBE,
        surfaceTintHex: 0xFFF0EAE0,
        accentHex: 0xFFA64F35,
        inkHex: 0xFF211713,
        motifLabel: 'Rain-Tree Shade & Terracotta Filter',
      ),
      knownFor: <NeighbourhoodKnownFor>[
        NeighbourhoodKnownFor.food,
        NeighbourhoodKnownFor.architecture,
        NeighbourhoodKnownFor.heritage,
      ],
      researchStatus: StationResearchStatus.verifiedEditorial,
      story: NeighbourhoodStory(
        development:
            'Developed under the early 20th-century Dadar-Matunga City '
            'Improvement Trust scheme with gridded roads, gardens, and '
            'academic campuses.',
        culturalPersonality:
            'Scholarly, warm, and deeply culinary—famous across Mumbai for '
            'historic breakfast tiffin rooms and cultural sabhas.',
        architecturalCharacter:
            'Tropical Art Deco and Streamline Moderne apartments framing '
            'wide tree-lined avenues around King’s Circle.',
        famousStreetsAndLandmarks:
            'King’s Circle (Maheshwari Udyan), Five Gardens, Ruia & Podar '
            'colleges, and iconic South Indian coffee institutions.',
        cafeCulture:
            'A natural bridge between Mumbai’s brass-tumbler filter coffee '
            'tradition and modern specialty pour-overs.',
        sourceNote: 'Art Deco Mumbai & Dadar-Matunga Township records.',
        lastVerifiedDate: verifiedDate,
      ),
      facts: <VerifiedFact>[
        VerifiedFact(
          title: 'Five Gardens Planned Precinct',
          detail:
              'Designed under the Dadar-Matunga Improvement Trust layout, '
              'Matunga preserves gridded residential gardens and early Deco '
              'apartment blocks.',
          category: 'Urban Planning',
          sourceName: 'Art Deco Mumbai',
          sourceUrl: 'https://www.artdecomumbai.com/',
          lastVerifiedDate: verifiedDate,
        ),
      ],
    ),
    Station(
      id: 'st-khar-road',
      name: 'Khar Road',
      slug: 'khar-road',
      city: 'Mumbai',
      corridors: <RailwayCorridor>[
        RailwayCorridor.western,
        RailwayCorridor.harbour,
      ],
      editorialPersona: 'Quiet Leafy Lanes',
      tagline: 'Standalone bungalows, hidden garden corners, and unhurried afternoons.',
      introduction:
          'Just one stop north of Bandra, Khar Road trades main-street bustle '
          'for shaded residential lanes, 1950s bungalows, and calm independent '
          'cafes.',
      palette: NeighbourhoodPalette(
        heroBackgroundHex: 0xFFC9D4BD,
        surfaceTintHex: 0xFFEAF0E2,
        accentHex: 0xFF344C3B,
        inkHex: 0xFF211713,
        motifLabel: 'Pistachio Courtyard & Forest Shade',
      ),
      knownFor: <NeighbourhoodKnownFor>[
        NeighbourhoodKnownFor.food,
        NeighbourhoodKnownFor.independentBusinesses,
        NeighbourhoodKnownFor.streetCulture,
      ],
      researchStatus: StationResearchStatus.verifiedEditorial,
      story: NeighbourhoodStory(
        development:
            'Expanding northward along the BBCI Railway in the 1940s–50s, Khar '
            'developed as a quieter residential suburb adjacent to Bandra.',
        culturalPersonality:
            'Relaxed, design-literate, and intimate—popular for unhurried '
            'weekday work sessions and low-key weekend brunches.',
        architecturalCharacter:
            'Mid-century standalone houses and low-rise apartment streets '
            'interspersed with leafy courtyards.',
        famousStreetsAndLandmarks: '14th–17th Roads, Linking Road edge, and Khar Danda coastal pocket.',
        cafeCulture:
            'Ideal for hidden gems, quiet corners, and botanical courtyard '
            'seating away from heavy arterial traffic.',
        sourceNote: 'Western suburbs residential evolution records.',
        lastVerifiedDate: verifiedDate,
      ),
      facts: <VerifiedFact>[
        VerifiedFact(
          title: 'Mid-Century Suburban Growth',
          detail:
              'Developed heavily in the 1940s–1950s along the suburban rail '
              'corridor as a low-rise residential alternative to South Mumbai.',
          category: 'History',
          sourceName: 'Suburban Mumbai Historical Archive',
          sourceUrl: 'https://en.wikipedia.org/wiki/Khar,_Mumbai',
          lastVerifiedDate: verifiedDate,
        ),
      ],
    ),
    Station(
      id: 'st-borivali',
      name: 'Borivali',
      slug: 'borivali',
      city: 'Mumbai',
      corridors: <RailwayCorridor>[RailwayCorridor.western],
      editorialPersona: 'Forest Edge & Ancient Caves',
      tagline: 'Where northern suburban life opens onto 2,000-year-old basalt caves and forest air.',
      introduction:
          'Anchoring Mumbai’s northern green edge, Borivali sits beside Sanjay '
          'Gandhi National Park and the ancient rock-cut Buddhist heritage of '
          'Kanheri Caves.',
      palette: NeighbourhoodPalette(
        heroBackgroundHex: 0xFFC8D3BE,
        surfaceTintHex: 0xFFE9EFE3,
        accentHex: 0xFF344C3B,
        inkHex: 0xFF211713,
        motifLabel: 'Kanheri Basalt & Forest Canopy',
      ),
      knownFor: <NeighbourhoodKnownFor>[
        NeighbourhoodKnownFor.nature,
        NeighbourhoodKnownFor.heritage,
        NeighbourhoodKnownFor.food,
      ],
      researchStatus: StationResearchStatus.verifiedEditorial,
      story: NeighbourhoodStory(
        development:
            'Growing rapidly after independence as a northern suburban anchor, '
            'Borivali borders over 100 sq. km of protected urban forest inside '
            'Sanjay Gandhi National Park.',
        culturalPersonality:
            'Active morning walkers, cyclists, and weekend explorers pairing '
            'forest trails with relaxed neighbourhood coffee stops.',
        architecturalCharacter:
            'Contemporary residential townships contrasted with 1st-century BCE '
            'to 10th-century CE basalt rock-cut caves at Kanheri.',
        famousStreetsAndLandmarks:
            'Sanjay Gandhi National Park (SGNP), Kanheri Caves (109 rock-cut '
            'caves), Tulsi & Vihar Lakes, and IC Colony.',
        cafeCulture:
            'Morning post-trail filter coffees and casual neighbourhood spots '
            'growing rapidly around IC Colony and Borivali West.',
        sourceNote: 'SGNP & Kanheri Caves archaeological documentation.',
        lastVerifiedDate: verifiedDate,
      ),
      facts: <VerifiedFact>[
        VerifiedFact(
          title: '109 Rock-Cut Caves at Kanheri',
          detail:
              'Carved between the 1st century BCE and 10th century CE inside '
              'present-day SGNP, Kanheri was a major Buddhist monastic centre.',
          category: 'Archaeology',
          sourceName: 'Archaeological Survey / Wikipedia',
          sourceUrl: 'https://en.wikipedia.org/wiki/Kanheri_Caves',
          lastVerifiedDate: verifiedDate,
        ),
      ],
    ),
    Station(
      id: 'st-thane',
      name: 'Thane',
      slug: 'thane',
      city: 'Thane',
      corridors: <RailwayCorridor>[
        RailwayCorridor.central,
        RailwayCorridor.transHarbour,
      ],
      editorialPersona: 'City of Lakes',
      tagline: 'Historic port city, lakefront promenades, and India’s first passenger railway terminus.',
      introduction:
          'Connecting Central and Trans-Harbour lines, Thane carries centuries '
          'of port history, tranquil lakefronts, and an expanding specialty '
          'cafe scene.',
      palette: NeighbourhoodPalette(
        heroBackgroundHex: 0xFFCBD6CD,
        surfaceTintHex: 0xFFEBF0EC,
        accentHex: 0xFF344C3B,
        inkHex: 0xFF211713,
        motifLabel: 'Upvan Water & Historic Rail',
      ),
      knownFor: <NeighbourhoodKnownFor>[
        NeighbourhoodKnownFor.heritage,
        NeighbourhoodKnownFor.nature,
        NeighbourhoodKnownFor.food,
      ],
      researchStatus: StationResearchStatus.verifiedEditorial,
      story: NeighbourhoodStory(
        development:
            'Mentioned by ancient geographers and ruled successively by '
            'Silahara, Yadava, Sultanate, Portuguese, Maratha, and British '
            'powers, Thane also received India’s historic first passenger '
            'train from Bori Bunder in 1853.',
        culturalPersonality:
            'Calm lakefront evenings around Upvan and Masunda lakes paired '
            'with a thriving student and young-professional community.',
        architecturalCharacter:
            'Historic lakefronts, remnants of Portuguese-era fortifications, '
            'and expansive modern townships.',
        famousStreetsAndLandmarks:
            'Upvan Lake, Masunda Lake (Talao Pali), Kopineshwar Temple, and '
            'Yeoor Hills edge.',
        cafeCulture:
            'Spacious lakeside and neighbourhood cafes welcoming weekend '
            'groups and remote workers.',
        sourceNote: 'Thane civic and Indian railway historical records.',
        lastVerifiedDate: verifiedDate,
      ),
      facts: <VerifiedFact>[
        VerifiedFact(
          title: '1853 First Passenger Train Terminus',
          detail:
              'On 16 April 1853, India’s first passenger train ran 34 km from '
              'Bori Bunder (Mumbai) to Thane.',
          category: 'Railway Heritage',
          sourceName: 'Indian Railways / Wikipedia',
          sourceUrl: 'https://en.wikipedia.org/wiki/Thane_railway_station',
          lastVerifiedDate: verifiedDate,
        ),
      ],
    ),
    Station(
      id: 'st-vashi',
      name: 'Vashi',
      slug: 'vashi',
      city: 'Navi Mumbai',
      corridors: <RailwayCorridor>[
        RailwayCorridor.harbour,
        RailwayCorridor.transHarbour,
      ],
      editorialPersona: 'Planned Creekside Node',
      tagline: 'Wide tree-lined sectors, Thane Creek vistas, and modern Navi Mumbai coffee stops.',
      introduction:
          'One of Navi Mumbai’s foundational planned nodes across the creek, '
          'Vashi bridges Harbour and Trans-Harbour travel with wide roads and '
          'calm waterfront parks.',
      palette: NeighbourhoodPalette(
        heroBackgroundHex: 0xFFCED7CF,
        surfaceTintHex: 0xFFECF1ED,
        accentHex: 0xFF596443,
        inkHex: 0xFF211713,
        motifLabel: 'Creek Bridge & Olive Sectors',
      ),
      knownFor: <NeighbourhoodKnownFor>[
        NeighbourhoodKnownFor.architecture,
        NeighbourhoodKnownFor.food,
        NeighbourhoodKnownFor.nature,
      ],
      researchStatus: StationResearchStatus.verifiedEditorial,
      story: NeighbourhoodStory(
        development:
            'Developed in the 1970s by CIDCO as one of Navi Mumbai’s earliest '
            'planned nodes to relieve congestion in the island city.',
        culturalPersonality:
            'Spacious, orderly, and youth-filled across college sectors and '
            'creekside promenades.',
        architecturalCharacter:
            'Modernist sector planning with wide green boulevards, exhibition '
            'centres, and waterfront vistas.',
        famousStreetsAndLandmarks:
            'Vashi Creek Bridge, Mini Seashore, Sagar Vihar Garden, and CIDCO '
            'Exhibition Centre.',
        cafeCulture:
            'Wide-table study cafes and relaxed evening hangouts serving Navi '
            'Mumbai’s college and tech community.',
        sourceNote: 'CIDCO / Navi Mumbai planned development history.',
        lastVerifiedDate: verifiedDate,
      ),
      facts: <VerifiedFact>[
        VerifiedFact(
          title: 'Early 1970s CIDCO Planned Node',
          detail:
              'Vashi was among the first nodes planned by CIDCO in the 1970s '
              'when establishing Navi Mumbai across Thane Creek.',
          category: 'Urban Planning',
          sourceName: 'CIDCO / Wikipedia',
          sourceUrl: 'https://en.wikipedia.org/wiki/Vashi',
          lastVerifiedDate: verifiedDate,
        ),
      ],
    ),
    Station(
      id: 'st-chembur',
      name: 'Chembur',
      slug: 'chembur',
      city: 'Mumbai',
      corridors: <RailwayCorridor>[RailwayCorridor.harbour],
      editorialPersona: 'Cinema Heritage & Garden Colonies',
      tagline: 'Post-independence refugee colonies, RK Studios legacy, and green neighbourhood pockets.',
      introduction:
          'Set across eastern Mumbai’s Harbour corridor, Chembur pairs rich '
          'Hindi cinema heritage with Sindhi culinary lanes and peaceful '
          'garden residential pockets.',
      palette: NeighbourhoodPalette(
        heroBackgroundHex: 0xFFDFC9C4,
        surfaceTintHex: 0xFFF4E9E6,
        accentHex: 0xFFA52D45,
        inkHex: 0xFF211713,
        motifLabel: 'Celluloid Heritage & Cherry Gardens',
      ),
      knownFor: <NeighbourhoodKnownFor>[
        NeighbourhoodKnownFor.heritage,
        NeighbourhoodKnownFor.food,
        NeighbourhoodKnownFor.streetCulture,
      ],
      researchStatus: StationResearchStatus.verifiedEditorial,
      story: NeighbourhoodStory(
        development:
            'Once surrounded by salt marshes, Chembur expanded after 1947 with '
            'planned housing colonies and became synonymous with cinema history '
            'when RK Studios was founded in 1948.',
        culturalPersonality:
            'Warm, nostalgic, and food-loving—famous for Chembur Camp’s '
            'Sindhi food heritage and peaceful residential avenues.',
        architecturalCharacter:
            'Low-rise cooperative colonies, green golf-edge stretches, and '
            'modern residential towers.',
        famousStreetsAndLandmarks:
            'Chembur Camp, Diamond Garden, Ambedkar Garden, and the historic '
            'RK Studios site.',
        cafeCulture:
            'Cosy neighbourhood bakeries and emerging indie espresso bars '
            'serving eastern suburban regulars.',
        sourceNote: 'Chembur civic and cinema heritage records.',
        lastVerifiedDate: verifiedDate,
      ),
      facts: <VerifiedFact>[
        VerifiedFact(
          title: 'RK Studios Legacy (1948)',
          detail:
              'Actor-filmmaker Raj Kapoor founded RK Studios in Chembur in 1948, '
              'anchoring decades of Hindi cinema history.',
          category: 'Cultural Heritage',
          sourceName: 'Cinema & Civic Archives',
          sourceUrl: 'https://en.wikipedia.org/wiki/Chembur',
          lastVerifiedDate: verifiedDate,
        ),
      ],
    ),
    Station(
      id: 'st-ghatkopar',
      name: 'Ghatkopar',
      slug: 'ghatkopar',
      city: 'Mumbai',
      corridors: <RailwayCorridor>[RailwayCorridor.central],
      editorialPersona: 'Metro Interchange & Khau Galli',
      tagline: 'Where eastern rail meets Metro Line 1 alongside bustling evening street food.',
      introduction:
          'Linking Mumbai’s Central Railway directly with Metro Line 1 toward '
          'Andheri, Ghatkopar blends historic gaothan roots with vibrant '
          'community markets.',
      palette: NeighbourhoodPalette(
        heroBackgroundHex: 0xFFD9C9B6,
        surfaceTintHex: 0xFFF1E8DC,
        accentHex: 0xFFA64F35,
        inkHex: 0xFF211713,
        motifLabel: 'Metro Ridge & Burnt Terracotta',
      ),
      knownFor: <NeighbourhoodKnownFor>[
        NeighbourhoodKnownFor.food,
        NeighbourhoodKnownFor.streetCulture,
        NeighbourhoodKnownFor.shopping,
      ],
      researchStatus: StationResearchStatus.verifiedEditorial,
      story: NeighbourhoodStory(
        development:
            'Translating roughly to "at the foot of the hills," Ghatkopar grew '
            'from agrarian villages and early gaothans into a key central '
            'suburban interchange.',
        culturalPersonality:
            'Lively, community-oriented, and famous across the city for its '
            'bustling evening vegetarian street-food culture.',
        architecturalCharacter:
            'Historic gaothan pockets and community wadis alongside modern '
            'commercial complexes around the Metro corridor.',
        famousStreetsAndLandmarks: 'Ghatkopar Khau Galli, R City corridor, and historic Khotwadi lanes.',
        cafeCulture:
            'Accessible dessert cafes and quick coffee stops serving Metro and '
            'Central line commuters.',
        sourceNote: 'Ghatkopar local settlement & transit history.',
        lastVerifiedDate: verifiedDate,
      ),
      facts: <VerifiedFact>[
        VerifiedFact(
          title: 'Central Railway & Metro Line 1 Hub',
          detail:
              'Ghatkopar serves as the eastern terminus of Mumbai Metro Line 1, '
              'linking eastern and western suburbs via Andheri.',
          category: 'Transit',
          sourceName: 'Mumbai Metro / Suburban Rail',
          sourceUrl: 'https://en.wikipedia.org/wiki/Ghatkopar',
          lastVerifiedDate: verifiedDate,
        ),
      ],
    ),

    // ── SCALABLE NETWORK COVERAGE (RESEARCH DOSSIERS PENDING) ────────────────
    Station(
      id: 'st-charni-road',
      name: 'Charni Road',
      slug: 'charni-road',
      city: 'Mumbai',
      corridors: <RailwayCorridor>[RailwayCorridor.western],
      editorialPersona: 'Girgaon Coastline',
      tagline: 'Beside Girgaon Chowpatty and classic South Bombay lanes.',
    ),
    Station(
      id: 'st-grant-road',
      name: 'Grant Road',
      slug: 'grant-road',
      city: 'Mumbai',
      corridors: <RailwayCorridor>[RailwayCorridor.western],
      editorialPersona: 'Vintage Theatre Quarter',
      tagline: 'Historic bazaar streets and classic Bombay theatres.',
    ),
    Station(
      id: 'st-mumbai-central',
      name: 'Mumbai Central',
      slug: 'mumbai-central',
      city: 'Mumbai',
      corridors: <RailwayCorridor>[RailwayCorridor.western],
      editorialPersona: 'Long-Distance Crossroads',
      tagline: 'Western Railway’s historic long-distance terminus.',
    ),
    Station(
      id: 'st-mahalaxmi',
      name: 'Mahalaxmi',
      slug: 'mahalaxmi',
      city: 'Mumbai',
      corridors: <RailwayCorridor>[RailwayCorridor.western],
      editorialPersona: 'Racecourse & Sea Link',
      tagline: 'Green racecourse grounds meeting coastal Worli & Haji Ali.',
    ),
    Station(
      id: 'st-prabhadevi',
      name: 'Prabhadevi',
      slug: 'prabhadevi',
      city: 'Mumbai',
      corridors: <RailwayCorridor>[RailwayCorridor.western],
      editorialPersona: 'Quiet Sea-Facing Lanes',
      tagline: 'Calm residential streets between Dadar and Worli.',
    ),
    Station(
      id: 'st-matunga-road',
      name: 'Matunga Road',
      slug: 'matunga-road',
      city: 'Mumbai',
      corridors: <RailwayCorridor>[RailwayCorridor.western],
      editorialPersona: 'Leafy Western Pocket',
      tagline: 'Quiet tree-shaded lanes connecting Mahim and Shivaji Park.',
    ),
    Station(
      id: 'st-mahim',
      name: 'Mahim',
      slug: 'mahim',
      city: 'Mumbai',
      corridors: <RailwayCorridor>[
        RailwayCorridor.western,
        RailwayCorridor.harbour,
      ],
      editorialPersona: 'Causeway Junction',
      tagline: 'Historic fort shoreline where island city meets the suburbs.',
    ),
    Station(
      id: 'st-santacruz',
      name: 'Santacruz',
      slug: 'santacruz',
      city: 'Mumbai',
      corridors: <RailwayCorridor>[
        RailwayCorridor.western,
        RailwayCorridor.harbour,
      ],
      editorialPersona: 'Tree-Lined Avenues',
      tagline: 'Quiet suburban lanes between Khar and Vile Parle.',
    ),
    Station(
      id: 'st-jogeshwari',
      name: 'Jogeshwari',
      slug: 'jogeshwari',
      city: 'Mumbai',
      corridors: <RailwayCorridor>[RailwayCorridor.western],
      editorialPersona: 'Caves & Cross-Suburb Link',
      tagline: 'Suburban neighbourhood connecting JVLR and Western corridors.',
    ),
    Station(
      id: 'st-goregaon',
      name: 'Goregaon',
      slug: 'goregaon',
      city: 'Mumbai',
      corridors: <RailwayCorridor>[RailwayCorridor.western],
      editorialPersona: 'Green Film City Edge',
      tagline: 'Suburban hub beside Aarey greens and studio campuses.',
    ),
    Station(
      id: 'st-malad',
      name: 'Malad',
      slug: 'malad',
      city: 'Mumbai',
      corridors: <RailwayCorridor>[RailwayCorridor.western],
      editorialPersona: 'Coastal Creeks & Studios',
      tagline: 'Gateway to Mindspace, Madh Island, and Marve coastline.',
    ),
    Station(
      id: 'st-kandivali',
      name: 'Kandivali',
      slug: 'kandivali',
      city: 'Mumbai',
      corridors: <RailwayCorridor>[RailwayCorridor.western],
      editorialPersona: 'Northern Suburban Hub',
      tagline: 'Residential avenues spanning Thakur Village and Charkop.',
    ),
    Station(
      id: 'st-parel',
      name: 'Parel',
      slug: 'parel',
      city: 'Mumbai',
      corridors: <RailwayCorridor>[RailwayCorridor.central],
      editorialPersona: 'Heritage & Hospital Precinct',
      tagline: 'Historic mill-era core neighbouring Lalbaug and Lower Parel.',
    ),
    Station(
      id: 'st-sion',
      name: 'Sion',
      slug: 'sion',
      city: 'Mumbai',
      corridors: <RailwayCorridor>[RailwayCorridor.central],
      editorialPersona: 'Hilltop Fort Gateway',
      tagline: 'Historic boundary between island city and Salsette suburbs.',
    ),
    Station(
      id: 'st-kurla',
      name: 'Kurla',
      slug: 'kurla',
      city: 'Mumbai',
      corridors: <RailwayCorridor>[
        RailwayCorridor.central,
        RailwayCorridor.harbour,
      ],
      editorialPersona: 'BKC & Rail Interchange',
      tagline: 'Major Central-Harbour junction adjacent to BKC.',
    ),
    Station(
      id: 'st-vikhroli',
      name: 'Vikhroli',
      slug: 'vikhroli',
      city: 'Mumbai',
      corridors: <RailwayCorridor>[RailwayCorridor.central],
      editorialPersona: 'Mangroves & Design Campus',
      tagline: 'Green creekside mangroves meeting eastern business parks.',
    ),
    Station(
      id: 'st-kanjurmarg',
      name: 'Kanjurmarg',
      slug: 'kanjurmarg',
      city: 'Mumbai',
      corridors: <RailwayCorridor>[RailwayCorridor.central],
      editorialPersona: 'Powai Lake Gateway',
      tagline: 'Eastern rail access point toward Powai’s hillside cafes.',
    ),
    Station(
      id: 'st-mulund',
      name: 'Mulund',
      slug: 'mulund',
      city: 'Mumbai',
      corridors: <RailwayCorridor>[RailwayCorridor.central],
      editorialPersona: 'Garden Suburb Edge',
      tagline: 'Tree-lined avenues bordering eastern SGNP hills.',
    ),
    Station(
      id: 'st-wadala-road',
      name: 'Wadala Road',
      slug: 'wadala-road',
      city: 'Mumbai',
      corridors: <RailwayCorridor>[RailwayCorridor.harbour],
      editorialPersona: 'Harbour Junction',
      tagline: 'Historic Harbour branch junction linking island and east.',
    ),
    Station(
      id: 'st-kings-circle',
      name: "King's Circle",
      slug: 'kings-circle',
      city: 'Mumbai',
      corridors: <RailwayCorridor>[RailwayCorridor.harbour],
      editorialPersona: 'Garden Circle & Sabhas',
      tagline: 'Harbour-line access to Matunga’s gardens and coffee rooms.',
    ),
    Station(
      id: 'st-nerul',
      name: 'Nerul',
      slug: 'nerul',
      city: 'Navi Mumbai',
      corridors: <RailwayCorridor>[
        RailwayCorridor.harbour,
        RailwayCorridor.transHarbour,
      ],
      editorialPersona: 'Campus & Palm Beach Node',
      tagline: 'Quiet Navi Mumbai sectors beside lakes and Palm Beach Road.',
    ),
    Station(
      id: 'st-seawoods',
      name: 'Seawoods-Darave',
      slug: 'seawoods-darave',
      city: 'Navi Mumbai',
      corridors: <RailwayCorridor>[
        RailwayCorridor.harbour,
        RailwayCorridor.transHarbour,
      ],
      editorialPersona: 'Flamingo Creek Promenade',
      tagline: 'Creekside walkways and contemporary retail avenues.',
    ),
    Station(
      id: 'st-belapur',
      name: 'Belapur CBD',
      slug: 'belapur-cbd',
      city: 'Navi Mumbai',
      corridors: <RailwayCorridor>[
        RailwayCorridor.harbour,
        RailwayCorridor.transHarbour,
      ],
      editorialPersona: 'Hills & Civic Centre',
      tagline: 'CBD avenues framed by Parsik Hill greenery.',
    ),
    Station(
      id: 'st-kharghar',
      name: 'Kharghar',
      slug: 'kharghar',
      city: 'Navi Mumbai',
      corridors: <RailwayCorridor>[
        RailwayCorridor.harbour,
        RailwayCorridor.transHarbour,
      ],
      editorialPersona: 'Central Park & Hills',
      tagline: 'Spacious campuses and monsoon hill backdrops.',
    ),
    Station(
      id: 'st-panvel',
      name: 'Panvel',
      slug: 'panvel',
      city: 'Navi Mumbai',
      corridors: <RailwayCorridor>[
        RailwayCorridor.harbour,
        RailwayCorridor.transHarbour,
      ],
      editorialPersona: 'Southern Gateway Terminus',
      tagline: 'Historic town and Harbour/Trans-Harbour terminus.',
    ),
    Station(
      id: 'st-airoli',
      name: 'Airoli',
      slug: 'airoli',
      city: 'Navi Mumbai',
      corridors: <RailwayCorridor>[RailwayCorridor.transHarbour],
      editorialPersona: 'Trans-Harbour Creek Edge',
      tagline: 'Creek-bridge gateway linking Mulund, Thane, and Navi Mumbai.',
    ),
    Station(
      id: 'st-ghansoli',
      name: 'Ghansoli',
      slug: 'ghansoli',
      city: 'Navi Mumbai',
      corridors: <RailwayCorridor>[RailwayCorridor.transHarbour],
      editorialPersona: 'Trans-Harbour Tech Corridor',
      tagline: 'Modern Trans-Harbour node overlooking Thane Creek.',
    ),
  ];

  static const List<String> featuredStationSlugs = <String>[
    'bandra',
    'churchgate',
    'marine-lines',
    'lower-parel',
    'dadar',
    'andheri',
    'csmt',
    'vile-parle',
    'thane',
    'vashi',
    'chembur',
    'borivali',
  ];
}
