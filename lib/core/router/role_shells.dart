import 'package:farmfleet/features/dashboard/presentation/owner_dashboard_screen.dart';
import 'dart:async';

import 'package:farmfleet/core/router/app_mode_provider.dart';
import 'package:farmfleet/core/services/local_notification_service.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/domain/app_user.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/features/bookings/presentation/owner_requests_screen.dart';
import 'package:farmfleet/features/bookings/presentation/renter_bookings_screen.dart';
import 'package:farmfleet/features/discovery/presentation/home_screen.dart';
import 'package:farmfleet/features/discovery/presentation/search_screen.dart';
import 'package:farmfleet/features/listings/presentation/my_machines_screen.dart';
import 'package:farmfleet/features/notifications/domain/notification_item.dart';
import 'package:farmfleet/features/notifications/presentation/notification_providers.dart';
import 'package:farmfleet/features/notifications/presentation/notifications_screen.dart';
import 'package:farmfleet/features/profile/presentation/profile_screen.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Role-aware Owner shell with 5 bottom navigation tabs (48dp+ tap targets):
/// Requests, My machines, Dashboard (placeholder), Notifications (badge), Profile.
class OwnerShellScreen extends ConsumerStatefulWidget {
  const OwnerShellScreen({
    this.initialTab = 0,
    super.key,
  });

  final int initialTab;

  @override
  ConsumerState<OwnerShellScreen> createState() => _OwnerShellScreenState();
}

class _OwnerShellScreenState extends ConsumerState<OwnerShellScreen> {
  late int _currentIndex;
  late final NotificationRealtimeBridge _notifBridge;
  StreamSubscription<String>? _tapSub;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialTab.clamp(0, 4);
    _notifBridge = NotificationRealtimeBridge(ref);
    _tapSub = ref
        .read(localNotificationServiceProvider)
        .tapStream
        .listen(_handleDeepLink);
  }

  @override
  void didUpdateWidget(covariant OwnerShellScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialTab != oldWidget.initialTab) {
      _currentIndex = widget.initialTab.clamp(0, 4);
    }
  }

  @override
  void dispose() {
    _tapSub?.cancel();
    super.dispose();
  }

  void _handleDeepLink(String link) {
    if (!mounted) return;
    final trimmed = link.trim();
    if (trimmed.startsWith('/')) {
      context.push(trimmed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final unreadCount = ref.watch(unreadNotificationsCountProvider);
    final uid = ref.watch(authStateProvider).value?.uid;
    final isAdmin =
        ref.watch(currentUserDocProvider).value?.role == UserRole.admin;

    ref.listen<AsyncValue<List<NotificationItem>>>(
      recentNotificationsStreamProvider,
      (_, next) {
        _notifBridge.handleSnapshot(
          uid: uid,
          items: next.value,
          reminderTitle: l10n.reminderStartTomorrowTitle,
          reminderBodyBuilder: l10n.reminderStartTomorrowBody,
        );
      },
    );

    final Widget activePage = switch (_currentIndex) {
      0 => const OwnerRequestsScreen(),
      1 => const MyMachinesScreen(),
      2 => const OwnerDashboardScreen(),
      3 => const NotificationsScreen(),
      _ => const ProfileScreen(shellMode: ActiveAppMode.owner),
    };

    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      body: AnimatedSwitcher(
        duration:
            disableAnimations ? Duration.zero : const Duration(milliseconds: 220),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          if (disableAnimations) return child;
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.97, end: 1.0).animate(animation),
              child: child,
            ),
          );
        },
        child: KeyedSubtree(
          key: ValueKey<int>(_currentIndex),
          child: activePage,
        ),
      ),
      extendBody: true,
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (isAdmin && index == 5) {
            context.go('/admin');
            return;
          }
          setState(() {
            _currentIndex = index;
          });
        },
        items: <AppBottomNavItem>[
          AppBottomNavItem(
            icon: Icons.assignment_outlined,
            selectedIcon: Icons.assignment_rounded,
            label: l10n.navRequests,
          ),
          AppBottomNavItem(
            icon: Icons.agriculture_outlined,
            selectedIcon: Icons.agriculture_rounded,
            label: l10n.navMyMachines,
          ),
          AppBottomNavItem(
            icon: Icons.dashboard_outlined,
            selectedIcon: Icons.dashboard_rounded,
            label: l10n.navDashboard,
          ),
          AppBottomNavItem(
            icon: Icons.notifications_none_rounded,
            selectedIcon: Icons.notifications_rounded,
            label: l10n.navNotifications,
            badgeCount: unreadCount,
          ),
          AppBottomNavItem(
            icon: Icons.person_outline_rounded,
            selectedIcon: Icons.person_rounded,
            label: l10n.navProfile,
          ),
          if (isAdmin)
            AppBottomNavItem(
              icon: Icons.admin_panel_settings_outlined,
              selectedIcon: Icons.admin_panel_settings_rounded,
              label: l10n.navAdmin,
            ),
        ],
      ),
    );
  }
}

/// Role-aware Renter shell with 5 bottom navigation tabs (48dp+ tap targets):
/// Home, Search, Bookings, Notifications (badge), Profile.
class RenterShellScreen extends ConsumerStatefulWidget {
  const RenterShellScreen({
    this.initialTab = 0,
    super.key,
  });

  final int initialTab;

  @override
  ConsumerState<RenterShellScreen> createState() => _RenterShellScreenState();
}

class _RenterShellScreenState extends ConsumerState<RenterShellScreen> {
  late int _currentIndex;
  late final NotificationRealtimeBridge _notifBridge;
  StreamSubscription<String>? _tapSub;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialTab.clamp(0, 4);
    _notifBridge = NotificationRealtimeBridge(ref);
    _tapSub = ref
        .read(localNotificationServiceProvider)
        .tapStream
        .listen(_handleDeepLink);
  }

  @override
  void didUpdateWidget(covariant RenterShellScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialTab != oldWidget.initialTab) {
      _currentIndex = widget.initialTab.clamp(0, 4);
    }
  }

  @override
  void dispose() {
    _tapSub?.cancel();
    super.dispose();
  }

  void _handleDeepLink(String link) {
    if (!mounted) return;
    final trimmed = link.trim();
    if (trimmed.startsWith('/')) {
      context.push(trimmed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final unreadCount = ref.watch(unreadNotificationsCountProvider);
    final uid = ref.watch(authStateProvider).value?.uid;
    final isAdmin =
        ref.watch(currentUserDocProvider).value?.role == UserRole.admin;

    ref.listen<AsyncValue<List<NotificationItem>>>(
      recentNotificationsStreamProvider,
      (_, next) {
        _notifBridge.handleSnapshot(
          uid: uid,
          items: next.value,
          reminderTitle: l10n.reminderStartTomorrowTitle,
          reminderBodyBuilder: l10n.reminderStartTomorrowBody,
        );
      },
    );

    final Widget activePage = switch (_currentIndex) {
      0 => HomeScreen(
        onJumpToSearch: () {
          setState(() {
            _currentIndex = 1;
          });
        },
      ),
      1 => const SearchScreen(),
      2 => const RenterBookingsScreen(),
      3 => const NotificationsScreen(),
      _ => const ProfileScreen(shellMode: ActiveAppMode.renter),
    };

    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      body: AnimatedSwitcher(
        duration:
            disableAnimations ? Duration.zero : const Duration(milliseconds: 220),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          if (disableAnimations) return child;
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.97, end: 1.0).animate(animation),
              child: child,
            ),
          );
        },
        child: KeyedSubtree(
          key: ValueKey<int>(_currentIndex),
          child: activePage,
        ),
      ),
      extendBody: true,
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          if (isAdmin && index == 5) {
            context.go('/admin');
            return;
          }
          setState(() {
            _currentIndex = index;
          });
        },
        items: <AppBottomNavItem>[
          AppBottomNavItem(
            icon: Icons.home_outlined,
            selectedIcon: Icons.home_rounded,
            label: l10n.navHome,
          ),
          AppBottomNavItem(
            icon: Icons.search_rounded,
            selectedIcon: Icons.search_rounded,
            label: l10n.navSearch,
          ),
          AppBottomNavItem(
            icon: Icons.calendar_today_outlined,
            selectedIcon: Icons.calendar_today_rounded,
            label: l10n.navBookings,
          ),
          AppBottomNavItem(
            icon: Icons.notifications_none_rounded,
            selectedIcon: Icons.notifications_rounded,
            label: l10n.navNotifications,
            badgeCount: unreadCount,
          ),
          AppBottomNavItem(
            icon: Icons.person_outline_rounded,
            selectedIcon: Icons.person_rounded,
            label: l10n.navProfile,
          ),
          if (isAdmin)
            AppBottomNavItem(
              icon: Icons.admin_panel_settings_outlined,
              selectedIcon: Icons.admin_panel_settings_rounded,
              label: l10n.navAdmin,
            ),
        ],
      ),
    );
  }
}
