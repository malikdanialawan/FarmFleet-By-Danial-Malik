import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/utils/app_formatters.dart';
import 'package:farmfleet/core/utils/paged.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/admin/presentation/admin_guard.dart';
import 'package:farmfleet/features/admin/presentation/admin_providers.dart';
import 'package:farmfleet/features/auth/domain/app_user.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class AdminUsersScreen extends ConsumerStatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  ConsumerState<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends ConsumerState<AdminUsersScreen> {
  final List<AppUser> _users = <AppUser>[];
  final TextEditingController _searchController = TextEditingController();
  Paged<AppUser>? _lastPage;
  bool _loading = true;
  bool _loadingMore = false;
  Object? _error;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadFirst();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadFirst() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await ref.read(adminRepositoryProvider).listUsers();
      if (!mounted) return;
      setState(() {
        _users
          ..clear()
          ..addAll(page.items);
        _lastPage = page;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || _lastPage == null || !_lastPage!.hasMore) return;
    setState(() => _loadingMore = true);
    try {
      final next = await ref
          .read(adminRepositoryProvider)
          .listUsers(previousPage: _lastPage);
      if (!mounted) return;
      setState(() {
        _users.addAll(next.items);
        _lastPage = next;
        _loadingMore = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final spacing = context.spacing;
    final textStyles = context.textStyles;

    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? _users
        : _users
              .where(
                (u) =>
                    u.name.toLowerCase().contains(q) ||
                    u.city.toLowerCase().contains(q) ||
                    u.uid.toLowerCase().contains(q),
              )
              .toList(growable: false);

    return AdminGuard(
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.adminUsers)),
        body: Column(
          children: <Widget>[
            Padding(
              padding: EdgeInsetsDirectional.all(spacing.lg),
              child: AppTextField(
                controller: _searchController,
                label: l10n.adminSearchLoadedUsers,
                prefixIcon: Icons.search_rounded,
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            Expanded(
              child: _loading
                  ? Padding(
                      padding: EdgeInsetsDirectional.all(spacing.lg),
                      child: const SkeletonLoader(itemCount: 3),
                    )
                  : _error != null
                  ? ErrorState(
                      message: l10n.actionFailedError,
                      onRetry: _loadFirst,
                    )
                  : filtered.isEmpty
                  ? EmptyState(
                      icon: Icons.people_outline_rounded,
                      message: l10n.adminNoResults,
                    )
                  : RefreshIndicator(
                      onRefresh: _loadFirst,
                      child: ListView.separated(
                        padding: EdgeInsetsDirectional.fromSTEB(
                          spacing.lg,
                          0,
                          spacing.lg,
                          spacing.lg,
                        ),
                        itemCount:
                            filtered.length +
                            (_lastPage?.hasMore == true ? 1 : 0),
                        separatorBuilder: (_, _) =>
                            SizedBox(height: spacing.sm),
                        itemBuilder: (context, index) {
                          if (index >= filtered.length) {
                            return AppButton.secondary(
                              label: l10n.loadMoreAction,
                              isLoading: _loadingMore,
                              onPressed: _loadMore,
                            );
                          }
                          final user = filtered[index];
                          return AppCard(
                            onTap: () async {
                              await context.push('/admin/users/${user.uid}');
                              if (mounted) _loadFirst();
                            },
                            child: Row(
                              children: <Widget>[
                                AppAvatar(
                                  name: user.name,
                                  imageUrl: user.photoUrl,
                                ),
                                SizedBox(width: spacing.md),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        user.name.isEmpty
                                            ? user.uid
                                            : user.name,
                                        style: textStyles.titleMedium,
                                      ),
                                      Text(
                                        '${user.city} · ${user.plan.name.toUpperCase()}',
                                        style: textStyles.bodySmall?.copyWith(
                                          color: colors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (!user.isActive)
                                  StatusPill(
                                    label: l10n.adminSuspendedBadge,
                                    variant: StatusPillVariant.warning,
                                  )
                                else if (user.verified)
                                  const BadgePill(
                                    type: BadgePillType.verified,
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class AdminUserDetailScreen extends ConsumerStatefulWidget {
  const AdminUserDetailScreen({required this.uid, super.key});

  final String uid;

  @override
  ConsumerState<AdminUserDetailScreen> createState() =>
      _AdminUserDetailScreenState();
}

class _AdminUserDetailScreenState
    extends ConsumerState<AdminUserDetailScreen> {
  AppUser? _user;
  bool _loading = true;
  bool _busy = false;
  Object? _error;

  late UserPlan _selectedPlan;
  DateTime _selectedExpiry = DateTime.now().add(const Duration(days: 30));

  @override
  void initState() {
    super.initState();
    _selectedPlan = UserPlan.free;
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final u = await ref.read(authRepositoryProvider).getUserById(widget.uid);
      if (!mounted) return;
      setState(() {
        _user = u;
        if (u != null) {
          _selectedPlan = u.plan;
          _selectedExpiry =
              u.planExpiry ?? DateTime.now().add(const Duration(days: 30));
        }
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  Future<void> _toggleVerified(bool value) async {
    final user = _user;
    if (user == null || _busy) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(adminRepositoryProvider)
          .setUserVerified(uid: user.uid, verified: value);
      await _load();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggleSuspend() async {
    final user = _user;
    if (user == null || _busy) return;
    final l10n = AppLocalizations.of(context);
    final suspending = user.isActive;
    String? note;

    if (suspending) {
      final ctrl = TextEditingController();
      note = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.adminSuspendAction),
          content: AppTextField(
            controller: ctrl,
            label: l10n.adminSuspensionNoteRequired,
            maxLines: 3,
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () {
                final text = ctrl.text.trim();
                if (text.isEmpty) return;
                Navigator.of(ctx).pop(text);
              },
              child: Text(l10n.adminSuspendAction),
            ),
          ],
        ),
      );
      ctrl.dispose();
      if (note == null || note.isEmpty || !mounted) return;
    }

    setState(() => _busy = true);
    try {
      await ref.read(adminRepositoryProvider).setUserSuspended(
        uid: user.uid,
        suspend: suspending,
        suspensionNote: note,
      );
      await _load();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _savePlan() async {
    final user = _user;
    if (user == null || _busy) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(adminRepositoryProvider).setUserPlan(
        uid: user.uid,
        plan: _selectedPlan,
        planExpiry: _selectedPlan == UserPlan.free ? null : _selectedExpiry,
      );
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.adminSavedMessage)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final spacing = context.spacing;
    final textStyles = context.textStyles;

    return AdminGuard(
      child: Scaffold(
        appBar: AppBar(title: Text(_user?.name ?? l10n.adminUsers)),
        body: _loading
            ? Padding(
                padding: EdgeInsetsDirectional.all(spacing.lg),
                child: const SkeletonLoader(itemCount: 3),
              )
            : _error != null || _user == null
            ? ErrorState(message: l10n.actionFailedError, onRetry: _load)
            : ListView(
                padding: EdgeInsetsDirectional.all(spacing.lg),
                children: <Widget>[
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(_user!.name, style: textStyles.titleLarge),
                        SizedBox(height: spacing.xs),
                        Text(
                          '${_user!.city} · ${_user!.uid}',
                          style: textStyles.bodySmall?.copyWith(
                            color: colors.textMuted,
                          ),
                        ),
                        SizedBox(height: spacing.sm),
                        Wrap(
                          spacing: spacing.xs,
                          children: <Widget>[
                            StatusPill(
                              label: _user!.role.name.toUpperCase(),
                              variant: StatusPillVariant.info,
                            ),
                            StatusPill(
                              label: _user!.isActive
                                  ? l10n.statusActive
                                  : l10n.adminSuspendedBadge,
                              variant: _user!.isActive
                                  ? StatusPillVariant.success
                                  : StatusPillVariant.warning,
                            ),
                          ],
                        ),
                        if (_user!.suspensionNote != null &&
                            _user!.suspensionNote!.isNotEmpty) ...<Widget>[
                          SizedBox(height: spacing.sm),
                          Text(
                            _user!.suspensionNote!,
                            style: textStyles.bodyMedium?.copyWith(
                              color: colors.error,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(height: spacing.md),
                  AppCard(
                    child: SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.adminVerifiedToggle),
                      value: _user!.verified,
                      onChanged: _busy ? null : _toggleVerified,
                    ),
                  ),
                  SizedBox(height: spacing.md),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Text(
                          l10n.adminManualPlanTitle,
                          style: textStyles.titleMedium,
                        ),
                        SizedBox(height: spacing.sm),
                        SegmentedButton<UserPlan>(
                          segments: <ButtonSegment<UserPlan>>[
                            ButtonSegment<UserPlan>(
                              value: UserPlan.free,
                              label: Text(l10n.planFree),
                            ),
                            ButtonSegment<UserPlan>(
                              value: UserPlan.plus,
                              label: Text(l10n.planPlusName),
                            ),
                            ButtonSegment<UserPlan>(
                              value: UserPlan.pro,
                              label: Text(l10n.planProName),
                            ),
                          ],
                          selected: <UserPlan>{_selectedPlan},
                          onSelectionChanged: (s) =>
                              setState(() => _selectedPlan = s.first),
                        ),
                        if (_selectedPlan != UserPlan.free) ...<Widget>[
                          SizedBox(height: spacing.md),
                          AppButton.secondary(
                            label:
                                '${l10n.adminPlanExpiryLabel}: ${AppFormatters.formatDate(_selectedExpiry)}',
                            icon: Icons.calendar_today_outlined,
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: _selectedExpiry,
                                firstDate: DateTime.now(),
                                lastDate: DateTime.now().add(
                                  const Duration(days: 730),
                                ),
                              );
                              if (picked != null) {
                                setState(() => _selectedExpiry = picked);
                              }
                            },
                          ),
                        ],
                        SizedBox(height: spacing.md),
                        AppButton.primary(
                          label: l10n.save,
                          isExpanded: true,
                          isLoading: _busy,
                          onPressed: _savePlan,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: spacing.lg),
                  AppButton.secondary(
                    label: _user!.isActive
                        ? l10n.adminSuspendAction
                        : l10n.adminUnsuspendAction,
                    isExpanded: true,
                    isLoading: _busy,
                    onPressed: _toggleSuspend,
                  ),
                ],
              ),
      ),
    );
  }
}
