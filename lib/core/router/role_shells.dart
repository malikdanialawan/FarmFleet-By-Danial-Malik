import 'package:farmfleet/core/router/app_mode_provider.dart';
import 'package:farmfleet/core/router/placeholder_screens.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/listings/presentation/my_machines_screen.dart';
import 'package:farmfleet/features/profile/presentation/profile_screen.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// Role-aware Owner shell with 5 bottom navigation tabs (48dp+ tap targets):
/// Dashboard (placeholder), My machines, Requests (placeholder),
/// Earnings (placeholder), Profile.
class OwnerShellScreen extends StatefulWidget {
  const OwnerShellScreen({
    this.initialTab = 0,
    super.key,
  });

  final int initialTab;

  @override
  State<OwnerShellScreen> createState() => _OwnerShellScreenState();
}

class _OwnerShellScreenState extends State<OwnerShellScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialTab.clamp(0, 4);
  }

  @override
  void didUpdateWidget(covariant OwnerShellScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialTab != oldWidget.initialTab) {
      _currentIndex = widget.initialTab.clamp(0, 4);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final Widget activePage = switch (_currentIndex) {
      0 => _ShellPlaceholderTab(
        title: l10n.navDashboard,
        icon: Icons.dashboard_outlined,
        body: l10n.ownerDashboardPlaceholderBody,
        actionLabel: l10n.navMyMachines,
        onAction: () {
          setState(() {
            _currentIndex = 1;
          });
        },
      ),
      1 => const MyMachinesScreen(),
      2 => _ShellPlaceholderTab(
        title: l10n.navRequests,
        icon: Icons.assignment_outlined,
        body: l10n.ownerRequestsPlaceholderBody,
      ),
      3 => _ShellPlaceholderTab(
        title: l10n.navEarnings,
        icon: Icons.account_balance_wallet_outlined,
        body: l10n.ownerEarningsPlaceholderBody,
      ),
      _ => const ProfileScreen(shellMode: ActiveAppMode.owner),
    };

    return Scaffold(
      body: activePage,
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: <AppBottomNavItem>[
          AppBottomNavItem(
            icon: Icons.dashboard_outlined,
            selectedIcon: Icons.dashboard_rounded,
            label: l10n.navDashboard,
          ),
          AppBottomNavItem(
            icon: Icons.agriculture_outlined,
            selectedIcon: Icons.agriculture_rounded,
            label: l10n.navMyMachines,
          ),
          AppBottomNavItem(
            icon: Icons.assignment_outlined,
            selectedIcon: Icons.assignment_rounded,
            label: l10n.navRequests,
          ),
          AppBottomNavItem(
            icon: Icons.account_balance_wallet_outlined,
            selectedIcon: Icons.account_balance_wallet_rounded,
            label: l10n.navEarnings,
          ),
          AppBottomNavItem(
            icon: Icons.person_outline_rounded,
            selectedIcon: Icons.person_rounded,
            label: l10n.navProfile,
          ),
        ],
      ),
    );
  }
}

/// Role-aware Renter shell keeping placeholder tabs plus Profile tab for
/// switching to Owner mode.
class RenterShellScreen extends StatefulWidget {
  const RenterShellScreen({
    this.initialTab = 0,
    super.key,
  });

  final int initialTab;

  @override
  State<RenterShellScreen> createState() => _RenterShellScreenState();
}

class _RenterShellScreenState extends State<RenterShellScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialTab.clamp(0, 4);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    // Use active child rendering rather than IndexedStack so duplicate buttons
    // (such as Log out on both RenterHomePlaceholderScreen and ProfileScreen)
    // do not coexist simultaneously in the active widget tree.
    final Widget activePage = switch (_currentIndex) {
      0 => const RenterHomePlaceholderScreen(),
      1 => _ShellPlaceholderTab(
        title: l10n.navBookings,
        icon: Icons.calendar_today_outlined,
        body: l10n.placeholderComingSoon,
      ),
      2 => _ShellPlaceholderTab(
        title: l10n.navRequests,
        icon: Icons.assignment_outlined,
        body: l10n.placeholderComingSoon,
      ),
      3 => _ShellPlaceholderTab(
        title: l10n.navAlerts,
        icon: Icons.notifications_none_rounded,
        body: l10n.placeholderComingSoon,
      ),
      _ => const ProfileScreen(shellMode: ActiveAppMode.renter),
    };

    return Scaffold(
      body: activePage,
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: <AppBottomNavItem>[
          AppBottomNavItem(
            icon: Icons.explore_outlined,
            selectedIcon: Icons.explore_rounded,
            label: l10n.navExplore,
          ),
          AppBottomNavItem(
            icon: Icons.calendar_today_outlined,
            selectedIcon: Icons.calendar_today_rounded,
            label: l10n.navBookings,
          ),
          AppBottomNavItem(
            icon: Icons.assignment_outlined,
            selectedIcon: Icons.assignment_rounded,
            label: l10n.navRequests,
          ),
          AppBottomNavItem(
            icon: Icons.notifications_none_rounded,
            selectedIcon: Icons.notifications_rounded,
            label: l10n.navAlerts,
          ),
          AppBottomNavItem(
            icon: Icons.person_outline_rounded,
            selectedIcon: Icons.person_rounded,
            label: l10n.navProfile,
          ),
        ],
      ),
    );
  }
}

class _ShellPlaceholderTab extends StatelessWidget {
  const _ShellPlaceholderTab({
    required this.title,
    required this.icon,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final IconData icon;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final spacing = context.spacing;

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsetsDirectional.all(spacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const OfflineBanner(),
              Expanded(
                child: EmptyState(
                  icon: icon,
                  title: title,
                  message: body,
                  actionLabel: actionLabel,
                  onAction: onAction,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
