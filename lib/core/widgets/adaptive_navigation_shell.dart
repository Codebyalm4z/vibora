import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:vibora/app/router/app_routes.dart';
import 'package:vibora/app/theme/app_colors.dart';
import 'package:vibora/app/theme/app_spacing.dart';
import 'package:vibora/app/theme/app_typography.dart';
import 'package:vibora/core/constants/app_constants.dart';
import 'package:vibora/core/layout/app_breakpoints.dart';
import 'package:vibora/features/auth/presentation/providers/auth_providers.dart';
import 'package:vibora/features/explore/presentation/providers/discovery_providers.dart';
import 'package:vibora/features/saved/presentation/providers/saved_cafes_provider.dart';

class _NavDestination {
  const _NavDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

const List<_NavDestination> _destinations = <_NavDestination>[
  _NavDestination(
    label: 'Home',
    icon: Icons.home_outlined,
    selectedIcon: Icons.home_rounded,
  ),
  _NavDestination(
    label: 'Explore',
    icon: Icons.explore_outlined,
    selectedIcon: Icons.explore_rounded,
  ),
  _NavDestination(
    label: 'Nearby',
    icon: Icons.near_me_outlined,
    selectedIcon: Icons.near_me_rounded,
  ),
  _NavDestination(
    label: 'Search',
    icon: Icons.search_rounded,
    selectedIcon: Icons.search_rounded,
  ),
  _NavDestination(
    label: 'Saved',
    icon: Icons.bookmark_border_rounded,
    selectedIcon: Icons.bookmark_rounded,
  ),
];

/// Adaptive navigation container switching cleanly across mobile, tablet, and
/// desktop/web viewports.
class AdaptiveNavigationShell extends ConsumerWidget {
  const AdaptiveNavigationShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _onSelectBranch(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final savedCount = ref.watch(savedCafeIdsProvider).length;
    final currentUser = ref.watch(currentAuthUserProvider);
    final stationsCount = ref.watch(stationsProvider).asData?.value.length;
    final collectionsCount = ref
        .watch(discoveryCollectionsProvider)
        .asData
        ?.value
        .length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final screenSize = AppBreakpoints.sizeForWidth(constraints.maxWidth);

        return switch (screenSize) {
          ScreenSize.mobile => Scaffold(
            body: navigationShell,
            bottomNavigationBar: DecoratedBox(
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: NavigationBar(
                selectedIndex: navigationShell.currentIndex,
                onDestinationSelected: _onSelectBranch,
                destinations: _destinations
                    .asMap()
                    .entries
                    .map((entry) {
                      final index = entry.key;
                      final item = entry.value;
                      return NavigationDestination(
                        icon: _NavIcon(
                          icon: item.icon,
                          badgeCount: index == 4 ? savedCount : 0,
                        ),
                        selectedIcon: _NavIcon(
                          icon: item.selectedIcon,
                          badgeCount: index == 4 ? savedCount : 0,
                        ),
                        label: item.label,
                      );
                    })
                    .toList(growable: false),
              ),
            ),
          ),
          ScreenSize.tablet => Scaffold(
            body: Row(
              children: <Widget>[
                NavigationRail(
                  selectedIndex: navigationShell.currentIndex,
                  onDestinationSelected: _onSelectBranch,
                  labelType: NavigationRailLabelType.all,
                  leading: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.md,
                    ),
                    child: Text(
                      'V.',
                      style: Theme.of(context).textTheme.displayMedium
                          ?.copyWith(
                            fontFamily: AppTypography.displayFontFamily,
                            color: AppColors.burgundy,
                          ),
                    ),
                  ),
                  destinations: _destinations
                      .asMap()
                      .entries
                      .map((entry) {
                        final index = entry.key;
                        final item = entry.value;
                        return NavigationRailDestination(
                          icon: _NavIcon(
                            icon: item.icon,
                            badgeCount: index == 4 ? savedCount : 0,
                          ),
                          selectedIcon: _NavIcon(
                            icon: item.selectedIcon,
                            badgeCount: index == 4 ? savedCount : 0,
                          ),
                          label: Text(item.label),
                        );
                      })
                      .toList(growable: false),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: navigationShell),
              ],
            ),
          ),
          ScreenSize.desktop => Scaffold(
            body: Row(
              children: <Widget>[
                _DesktopSidebar(
                  currentIndex: navigationShell.currentIndex,
                  savedCount: savedCount,
                  isAuthenticated: currentUser != null,
                  accountLabel: currentUser?.displayName ?? currentUser?.email,
                  stationsCount: stationsCount,
                  collectionsCount: collectionsCount,
                  onSelectBranch: _onSelectBranch,
                  onOpenStations: () => context.push(AppRoutes.stations),
                  onOpenMoods: () => context.push(AppRoutes.moods),
                  onOpenAccount: () => context.push(
                    currentUser != null ? AppRoutes.profile : AppRoutes.login,
                  ),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: navigationShell),
              ],
            ),
          ),
        };
      },
    );
  }
}

class _NavIcon extends StatelessWidget {
  const _NavIcon({required this.icon, required this.badgeCount});

  final IconData icon;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    if (badgeCount <= 0) {
      return Icon(icon);
    }
    return Badge(
      label: Text('$badgeCount'),
      backgroundColor: AppColors.burgundy,
      textColor: AppColors.warmIvory,
      child: Icon(icon),
    );
  }
}

class _DesktopSidebar extends StatelessWidget {
  const _DesktopSidebar({
    required this.currentIndex,
    required this.savedCount,
    required this.isAuthenticated,
    this.accountLabel,
    this.stationsCount,
    this.collectionsCount,
    required this.onSelectBranch,
    required this.onOpenStations,
    required this.onOpenMoods,
    required this.onOpenAccount,
  });

  final int currentIndex;
  final int savedCount;
  final bool isAuthenticated;
  final String? accountLabel;
  final int? stationsCount;
  final int? collectionsCount;
  final ValueChanged<int> onSelectBranch;
  final VoidCallback onOpenStations;
  final VoidCallback onOpenMoods;
  final VoidCallback onOpenAccount;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: 252,
      color: AppColors.warmSand,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  AppConstants.appName,
                  style: textTheme.displayMedium?.copyWith(
                    fontFamily: AppTypography.displayFontFamily,
                    letterSpacing: 1.8,
                    fontSize: 28,
                    color: AppColors.deepEspresso,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'MUMBAI ROYALTY EDITION',
                  style: AppTypography.eyebrow.copyWith(
                    fontSize: 9.5,
                    letterSpacing: 1.5,
                    color: AppColors.burgundy,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Divider(),
          const SizedBox(height: AppSpacing.md),
          ..._destinations.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            final selected = index == currentIndex;

            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: _SidebarNavItem(
                icon: selected ? item.selectedIcon : item.icon,
                label: item.label,
                selected: selected,
                trailingText: index == 4 && savedCount > 0
                    ? '$savedCount'
                    : null,
                onTap: () => onSelectBranch(index),
              ),
            );
          }),
          const SizedBox(height: AppSpacing.sm),
          const Divider(),
          const SizedBox(height: AppSpacing.sm),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Text(
              'DIRECTORIES',
              style: AppTypography.eyebrow.copyWith(
                fontSize: 9.5,
                color: AppColors.textMuted,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          _SidebarNavItem(
            icon: Icons.train_outlined,
            label: 'Stations',
            selected: false,
            trailingText: stationsCount != null ? '$stationsCount' : null,
            onTap: onOpenStations,
          ),
          const SizedBox(height: 4),
          _SidebarNavItem(
            icon: Icons.auto_awesome_outlined,
            label: 'Moods & Collections',
            selected: false,
            trailingText: collectionsCount != null ? '$collectionsCount' : null,
            onTap: onOpenMoods,
          ),
          const SizedBox(height: 4),
          _SidebarNavItem(
            icon: isAuthenticated
                ? Icons.person_rounded
                : Icons.person_outline_rounded,
            label: isAuthenticated
                ? (accountLabel ?? 'Member Profile')
                : 'Sign In',
            selected: false,
            onTap: onOpenAccount,
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: AppColors.lightCard,
              border: Border.all(color: AppColors.borderStrong),
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'CITY EDITION',
                  style: AppTypography.eyebrow.copyWith(
                    fontSize: 9.5,
                    color: AppColors.deepForestGreen,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Western · Central · Harbour · Trans-Harbour discovery.',
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarNavItem extends StatelessWidget {
  const _SidebarNavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.trailingText,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String? trailingText;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: selected ? AppColors.deepOxblood : Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        side: BorderSide(
          color: selected ? AppColors.royalBurgundy : Colors.transparent,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: 11,
          ),
          child: Row(
            children: <Widget>[
              Icon(
                icon,
                size: 19,
                color: selected
                    ? AppColors.richWarmIvory
                    : AppColors.warmCharcoal,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  label,
                  style: textTheme.labelLarge?.copyWith(
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected
                        ? AppColors.richWarmIvory
                        : AppColors.warmCharcoal,
                  ),
                ),
              ),
              if (trailingText != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.royalBurgundy
                        : AppColors.lightCard,
                    border: Border.all(
                      color: selected
                          ? AppColors.antiqueGold
                          : AppColors.borderStrong,
                    ),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusXs),
                  ),
                  child: Text(
                    trailingText!,
                    style: textTheme.labelMedium?.copyWith(
                      fontSize: 11,
                      color: selected
                          ? AppColors.richWarmIvory
                          : AppColors.royalBurgundy,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
