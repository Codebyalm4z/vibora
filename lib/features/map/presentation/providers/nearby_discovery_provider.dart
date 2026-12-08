import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vibora/core/location/location_service.dart';
import 'package:vibora/core/network/supabase_error_mapper.dart';
import 'package:vibora/features/cafes/domain/repositories/cafe_repository.dart';
import 'package:vibora/features/explore/presentation/providers/discovery_providers.dart';

/// Overridable location service provider (enables clean testing of granted &
/// denied permission states).
final locationServiceProvider = Provider<LocationService>(
  (ref) => const LocationService(),
);

/// Permission phase for on-demand nearby discovery.
enum NearbyFlowPhase {
  awaitingActivation,
  requestingPermission,
  granted,
  denied,
  deniedForever,
  serviceDisabled,
}

class NearbyDiscoveryState {
  const NearbyDiscoveryState({
    this.phase = NearbyFlowPhase.awaitingActivation,
    this.radiusKm = 3,
    this.sortOrder = NearbySortOrder.distance,
    this.viewMode = NearbyViewMode.list,
    this.keyword = '',
    this.selectedFoodChip,
    this.latitude,
    this.longitude,
    this.searchResult,
    this.manualStationSlug,
    this.isRefreshing = false,
  });

  final NearbyFlowPhase phase;
  final int radiusKm;
  final NearbySortOrder sortOrder;
  final NearbyViewMode viewMode;
  final String keyword;
  final String? selectedFoodChip;
  final double? latitude;
  final double? longitude;
  final NearbySearchResult? searchResult;
  final String? manualStationSlug;
  final bool isRefreshing;

  NearbyDiscoveryState copyWith({
    NearbyFlowPhase? phase,
    int? radiusKm,
    NearbySortOrder? sortOrder,
    NearbyViewMode? viewMode,
    String? keyword,
    String? selectedFoodChip,
    bool clearFoodChip = false,
    double? latitude,
    double? longitude,
    NearbySearchResult? searchResult,
    String? manualStationSlug,
    bool clearManualStation = false,
    bool? isRefreshing,
  }) {
    return NearbyDiscoveryState(
      phase: phase ?? this.phase,
      radiusKm: radiusKm ?? this.radiusKm,
      sortOrder: sortOrder ?? this.sortOrder,
      viewMode: viewMode ?? this.viewMode,
      keyword: keyword ?? this.keyword,
      selectedFoodChip: clearFoodChip
          ? null
          : (selectedFoodChip ?? this.selectedFoodChip),
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      searchResult: searchResult ?? this.searchResult,
      manualStationSlug: clearManualStation
          ? null
          : (manualStationSlug ?? this.manualStationSlug),
      isRefreshing: isRefreshing ?? this.isRefreshing,
    );
  }
}

class NearbyDiscoveryNotifier extends Notifier<NearbyDiscoveryState> {
  static const List<int> radiusOptionsKm = <int>[1, 3, 5, 10, 15];

  static const List<String> quickIntentChips = <String>[
    'Coffee',
    'Matcha',
    'Cold Brew',
    'Desserts',
    'Brunch',
    'Breakfast',
    'Work-friendly',
    'Date spots',
    'Quiet cafes',
    'Pet-friendly',
  ];

  @override
  NearbyDiscoveryState build() => const NearbyDiscoveryState();

  /// Requests permission only on explicit user interaction, then queries the
  /// configured [CafeRepository] (`find_nearby_cafes` RPC) without fabricating
  /// nearby venues.
  Future<void> activateNearbyDiscovery() async {
    state = state.copyWith(phase: NearbyFlowPhase.requestingPermission);
    final LocationCheckResult result;
    try {
      result = await ref.read(locationServiceProvider).requestAndGetPosition();
    } catch (_) {
      state = state.copyWith(phase: NearbyFlowPhase.denied);
      return;
    }

    switch (result.access) {
      case DeviceLocationAccess.granted:
        final lat = result.latitude!;
        final lng = result.longitude!;
        state = state.copyWith(
          phase: NearbyFlowPhase.granted,
          latitude: lat,
          longitude: lng,
          isRefreshing: true,
        );
        await _refreshGrantedQuery();
      case DeviceLocationAccess.denied:
        state = state.copyWith(phase: NearbyFlowPhase.denied);
      case DeviceLocationAccess.deniedForever:
        state = state.copyWith(phase: NearbyFlowPhase.deniedForever);
      case DeviceLocationAccess.serviceDisabled:
        state = state.copyWith(phase: NearbyFlowPhase.serviceDisabled);
    }
  }

  Future<void> retrySearch() async {
    if (state.phase == NearbyFlowPhase.granted &&
        state.latitude != null &&
        state.longitude != null) {
      await _refreshGrantedQuery();
    } else {
      await activateNearbyDiscovery();
    }
  }

  Future<void> setRadius(int radiusKm) async {
    state = state.copyWith(radiusKm: radiusKm);
    if (state.phase == NearbyFlowPhase.granted &&
        state.latitude != null &&
        state.longitude != null) {
      await _refreshGrantedQuery();
    }
  }

  Future<void> setSortOrder(NearbySortOrder sort) async {
    state = state.copyWith(sortOrder: sort);
    if (state.phase == NearbyFlowPhase.granted &&
        state.latitude != null &&
        state.longitude != null) {
      await _refreshGrantedQuery();
    }
  }

  void setViewMode(NearbyViewMode mode) {
    state = state.copyWith(viewMode: mode);
  }

  Future<void> setKeyword(String value) async {
    state = state.copyWith(keyword: value);
    if (state.phase == NearbyFlowPhase.granted &&
        state.latitude != null &&
        state.longitude != null) {
      await _refreshGrantedQuery();
    }
  }

  Future<void> selectFoodChip(String? chip) async {
    if (chip == null || state.selectedFoodChip == chip) {
      state = state.copyWith(clearFoodChip: true);
    } else {
      state = state.copyWith(selectedFoodChip: chip);
    }
    if (state.phase == NearbyFlowPhase.granted &&
        state.latitude != null &&
        state.longitude != null) {
      await _refreshGrantedQuery();
    }
  }

  void selectManualStation(String? slug) {
    if (slug == null) {
      state = state.copyWith(clearManualStation: true);
    } else {
      state = state.copyWith(manualStationSlug: slug);
    }
  }

  Future<void> _refreshGrantedQuery() async {
    state = state.copyWith(isRefreshing: true);
    try {
      final searchResult = await ref
          .read(cafeRepositoryProvider)
          .findNearby(
            NearbySearchQuery(
              latitude: state.latitude!,
              longitude: state.longitude!,
              radiusKm: state.radiusKm,
              sortOrder: state.sortOrder,
              searchKeyword: state.keyword,
              foodTag: state.selectedFoodChip,
            ),
          );
      state = state.copyWith(searchResult: searchResult, isRefreshing: false);
    } catch (error, stackTrace) {
      final mapped = SupabaseErrorMapper.map(error, stackTrace);
      state = state.copyWith(
        isRefreshing: false,
        searchResult: NearbySearchResult(
          status: NearbySearchStatus.error,
          providerMessage: mapped.message,
        ),
      );
    }
  }
}

final nearbyDiscoveryProvider =
    NotifierProvider<NearbyDiscoveryNotifier, NearbyDiscoveryState>(
      NearbyDiscoveryNotifier.new,
    );
