import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vibora/app/router/app_routes.dart';
import 'package:vibora/app/theme/app_colors.dart';
import 'package:vibora/app/theme/app_spacing.dart';
import 'package:vibora/core/layout/app_breakpoints.dart';
import 'package:vibora/core/network/supabase_error_mapper.dart';
import 'package:vibora/core/widgets/editorial_card_grid.dart';
import 'package:vibora/core/widgets/editorial_page_body.dart';
import 'package:vibora/core/widgets/editorial_section_header.dart';
import 'package:vibora/core/widgets/empty_state_view.dart';
import 'package:vibora/core/widgets/error_state_view.dart';
import 'package:vibora/core/widgets/loading_skeleton.dart';
import 'package:vibora/core/widgets/station_chip_card.dart';
import 'package:vibora/features/explore/domain/entities/station.dart';
import 'package:vibora/features/explore/presentation/providers/discovery_providers.dart';

/// Scalable Mumbai Suburban Railway Station Directory covering Western,
/// Central, Harbour, and Trans-Harbour stations as independent neighbourhood
/// destinations.
class StationDiscoveryScreen extends ConsumerStatefulWidget {
  const StationDiscoveryScreen({super.key});

  @override
  ConsumerState<StationDiscoveryScreen> createState() =>
      _StationDiscoveryScreenState();
}

class _StationDiscoveryScreenState
    extends ConsumerState<StationDiscoveryScreen> {
  final TextEditingController _filterController = TextEditingController();
  String _stationQuery = '';
  RailwayCorridor? _corridorFilter;
  bool _verifiedDossiersOnly = false;

  @override
  void dispose() {
    _filterController.dispose();
    super.dispose();
  }

  void _handleBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final stationsAsync = ref.watch(stationsProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => _handleBack(context),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Mumbai Station Directory'),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      body: stationsAsync.when(
        loading: () => EditorialPageBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const EditorialSectionHeader(
                eyebrow: 'SUBURBAN RAILWAY DISCOVERY',
                title: 'Mumbai & MMR Stations',
                subtitle:
                    'Loading Western, Central, Harbour, and Trans-Harbour '
                    'station dossiers…',
              ),
              const SizedBox(height: AppSpacing.lg),
              LayoutBuilder(
                builder: (context, constraints) {
                  final size = AppBreakpoints.sizeForWidth(
                    constraints.maxWidth,
                  );
                  final columns = switch (size) {
                    ScreenSize.mobile => 1,
                    ScreenSize.tablet => 2,
                    ScreenSize.desktop => 3,
                  };
                  return LoadingSkeletonGrid(columns: columns, itemCount: 6);
                },
              ),
            ],
          ),
        ),
        error: (error, stackTrace) => EditorialPageBody(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
            child: ErrorStateView.fromException(
              error: SupabaseErrorMapper.map(error, stackTrace),
              onRetry: () => ref.invalidate(stationsProvider),
            ),
          ),
        ),
        data: (allStations) {
          final query = _stationQuery.trim().toLowerCase();
          final visibleStations = allStations
              .where((s) {
                if (_corridorFilter != null &&
                    !s.corridors.contains(_corridorFilter)) {
                  return false;
                }
                if (_verifiedDossiersOnly &&
                    s.researchStatus !=
                        StationResearchStatus.verifiedEditorial) {
                  return false;
                }
                if (query.isNotEmpty &&
                    !s.name.toLowerCase().contains(query) &&
                    !s.editorialPersona.toLowerCase().contains(query)) {
                  return false;
                }
                return true;
              })
              .toList(growable: false);

          return EditorialPageBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                EditorialSectionHeader(
                  eyebrow: 'SUBURBAN RAILWAY DISCOVERY',
                  title: '${allStations.length} Mumbai & MMR Stations',
                  subtitle:
                      'Covering Western, Central, Harbour, and Trans-Harbour stops. '
                      'Tap any station to open its neighbourhood editorial story.',
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _filterController,
                  onChanged: (value) => setState(() => _stationQuery = value),
                  decoration: InputDecoration(
                    hintText:
                        'Search stations (Bandra, CSMT, Thane, Vashi, Dadar)…',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      size: 20,
                      color: AppColors.burgundy,
                    ),
                    suffixIcon: _stationQuery.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear station filter',
                            onPressed: () {
                              _filterController.clear();
                              setState(() => _stationQuery = '');
                            },
                            icon: const Icon(Icons.close_rounded, size: 18),
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Optional Corridor & Verified Dossier Filters
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: <Widget>[
                    ChoiceChip(
                      label: const Text('All stations'),
                      selected: _corridorFilter == null,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _corridorFilter = null),
                    ),
                    for (final corridor in RailwayCorridor.values)
                      ChoiceChip(
                        label: Text(corridor.label),
                        selected: _corridorFilter == corridor,
                        showCheckmark: false,
                        onSelected: (_) => setState(
                          () => _corridorFilter = _corridorFilter == corridor
                              ? null
                              : corridor,
                        ),
                      ),
                    FilterChip(
                      label: const Text('With full dossier'),
                      selected: _verifiedDossiersOnly,
                      showCheckmark: false,
                      onSelected: (value) =>
                          setState(() => _verifiedDossiersOnly = value),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),

                if (visibleStations.isEmpty)
                  EmptyStateView(
                    icon: Icons.train_outlined,
                    title: 'No matching Mumbai station',
                    description:
                        'Clear the station query or corridor filter to view all '
                        '${allStations.length} suburban stops.',
                    actionLabel: 'Show all stations',
                    onAction: () {
                      _filterController.clear();
                      setState(() {
                        _stationQuery = '';
                        _corridorFilter = null;
                        _verifiedDossiersOnly = false;
                      });
                    },
                  )
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final size = AppBreakpoints.sizeForWidth(
                        constraints.maxWidth,
                      );
                      final columns = switch (size) {
                        ScreenSize.mobile => 1,
                        ScreenSize.tablet => 2,
                        ScreenSize.desktop => 3,
                      };
                      return EditorialCardGrid(
                        columns: columns,
                        horizontalSpacing: AppSpacing.sm,
                        verticalSpacing: AppSpacing.sm,
                        children: visibleStations
                            .asMap()
                            .entries
                            .map((entry) {
                              final index = entry.key;
                              final station = entry.value;
                              return StationChipCard(
                                station: station,
                                indexNumber: index + 1,
                                onTap: () => context.push(
                                  AppRoutes.stationDetailPath(station.slug),
                                ),
                              );
                            })
                            .toList(growable: false),
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
