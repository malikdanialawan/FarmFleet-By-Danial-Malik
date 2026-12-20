import 'package:farmfleet/core/data/data_providers.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/utils/app_formatters.dart';
import 'package:farmfleet/core/utils/paged.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/admin/data/admin_repository.dart';
import 'package:farmfleet/features/admin/domain/report.dart';
import 'package:farmfleet/features/admin/presentation/admin_guard.dart';
import 'package:farmfleet/features/admin/presentation/admin_providers.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/features/auth/presentation/widgets/inline_alert_banner.dart';
import 'package:farmfleet/features/bookings/domain/dispute.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AdminReportsScreen extends ConsumerStatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  ConsumerState<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends ConsumerState<AdminReportsScreen> {
  final List<Report> _items = <Report>[];
  Paged<Report>? _lastPage;
  bool _loading = true;
  bool _loadingMore = false;
  bool _busy = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _loadFirst();
  }

  Future<void> _loadFirst() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await ref
          .read(reportRepositoryProvider)
          .listForAdmin(status: ReportStatus.open);
      if (!mounted) return;
      setState(() {
        _items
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
      final next = await ref.read(reportRepositoryProvider).listForAdmin(
        status: ReportStatus.open,
        previousPage: _lastPage,
      );
      if (!mounted) return;
      setState(() {
        _items.addAll(next.items);
        _lastPage = next;
        _loadingMore = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  Future<void> _hideReview(Report report) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ref.read(adminRepositoryProvider).hideReportedReview(
        reportId: report.id,
        reviewId: report.targetId,
      );
      if (!mounted) return;
      setState(() => _items.removeWhere((r) => r.id == report.id));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _dismiss(Report report) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await ref.read(reportRepositoryProvider).updateStatusByAdmin(
        reportId: report.id,
        status: ReportStatus.dismissed,
      );
      if (!mounted) return;
      setState(() => _items.removeWhere((r) => r.id == report.id));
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
        appBar: AppBar(title: Text(l10n.adminReports)),
        body: _loading
            ? Padding(
                padding: EdgeInsetsDirectional.all(spacing.lg),
                child: const SkeletonLoader(itemCount: 3),
              )
            : _error != null
            ? ErrorState(message: l10n.actionFailedError, onRetry: _loadFirst)
            : _items.isEmpty
            ? EmptyState(
                icon: Icons.flag_outlined,
                message: l10n.adminNoResults,
              )
            : RefreshIndicator(
                onRefresh: _loadFirst,
                child: ListView.separated(
                  padding: EdgeInsetsDirectional.all(spacing.lg),
                  itemCount: _items.length + (_lastPage?.hasMore == true ? 1 : 0),
                  separatorBuilder: (_, _) => SizedBox(height: spacing.md),
                  itemBuilder: (context, index) {
                    if (index >= _items.length) {
                      return AppButton.secondary(
                        label: l10n.loadMoreAction,
                        isLoading: _loadingMore,
                        onPressed: _loadMore,
                      );
                    }
                    final report = _items[index];
                    return AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              StatusPill(
                                label: report.type.name.toUpperCase(),
                                variant: StatusPillVariant.warning,
                              ),
                              if (report.createdAt != null)
                                Text(
                                  AppFormatters.formatDate(report.createdAt!),
                                  style: textStyles.bodySmall?.copyWith(
                                    color: colors.textMuted,
                                  ),
                                ),
                            ],
                          ),
                          SizedBox(height: spacing.sm),
                          Text(report.reason, style: textStyles.bodyMedium),
                          SizedBox(height: spacing.xs),
                          Text(
                            'Target: ${report.targetId}',
                            style: textStyles.bodySmall?.copyWith(
                              color: colors.textMuted,
                            ),
                          ),
                          SizedBox(height: spacing.md),
                          Row(
                            children: <Widget>[
                              if (report.type == ReportType.review) ...<Widget>[
                                Expanded(
                                  child: AppButton.primary(
                                    label: l10n.adminHideReviewAction,
                                    isLoading: _busy,
                                    onPressed: () => _hideReview(report),
                                  ),
                                ),
                                SizedBox(width: spacing.sm),
                              ],
                              Expanded(
                                child: AppButton.secondary(
                                  label: l10n.adminDismissAction,
                                  onPressed: _busy
                                      ? null
                                      : () => _dismiss(report),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
      ),
    );
  }
}

class AdminDisputesScreen extends ConsumerStatefulWidget {
  const AdminDisputesScreen({super.key});

  @override
  ConsumerState<AdminDisputesScreen> createState() =>
      _AdminDisputesScreenState();
}

class _AdminDisputesScreenState extends ConsumerState<AdminDisputesScreen> {
  final List<Dispute> _items = <Dispute>[];
  Paged<Dispute>? _lastPage;
  bool _loading = true;
  bool _loadingMore = false;
  bool _busy = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _loadFirst();
  }

  Future<void> _loadFirst() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await ref
          .read(disputeRepositoryProvider)
          .listForAdmin(status: DisputeStatus.open);
      if (!mounted) return;
      setState(() {
        _items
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
      final next = await ref.read(disputeRepositoryProvider).listForAdmin(
        status: DisputeStatus.open,
        previousPage: _lastPage,
      );
      if (!mounted) return;
      setState(() {
        _items.addAll(next.items);
        _lastPage = next;
        _loadingMore = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  Future<void> _decide(Dispute d, DisputeStatus nextStatus) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final ctrl = TextEditingController();
    final note = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          nextStatus == DisputeStatus.resolved
              ? l10n.adminResolveAction
              : l10n.rejectAction,
        ),
        content: AppTextField(
          controller: ctrl,
          label: l10n.adminNoteRequiredLabel,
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
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (note == null || note.isEmpty || !mounted) return;

    setState(() => _busy = true);
    try {
      await ref.read(disputeRepositoryProvider).updateStatusByAdmin(
        disputeId: d.id,
        status: nextStatus,
        adminNote: note,
      );
      if (!mounted) return;
      setState(() => _items.removeWhere((e) => e.id == d.id));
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
        appBar: AppBar(title: Text(l10n.adminDisputes)),
        body: _loading
            ? Padding(
                padding: EdgeInsetsDirectional.all(spacing.lg),
                child: const SkeletonLoader(itemCount: 3),
              )
            : _error != null
            ? ErrorState(message: l10n.actionFailedError, onRetry: _loadFirst)
            : _items.isEmpty
            ? EmptyState(
                icon: Icons.gavel_outlined,
                message: l10n.adminNoResults,
              )
            : RefreshIndicator(
                onRefresh: _loadFirst,
                child: ListView.separated(
                  padding: EdgeInsetsDirectional.all(spacing.lg),
                  itemCount: _items.length + (_lastPage?.hasMore == true ? 1 : 0),
                  separatorBuilder: (_, _) => SizedBox(height: spacing.md),
                  itemBuilder: (context, index) {
                    if (index >= _items.length) {
                      return AppButton.secondary(
                        label: l10n.loadMoreAction,
                        isLoading: _loadingMore,
                        onPressed: _loadMore,
                      );
                    }
                    final d = _items[index];
                    return AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Text(d.reason, style: textStyles.titleMedium),
                          if (d.description != null &&
                              d.description!.isNotEmpty) ...<Widget>[
                            SizedBox(height: spacing.xs),
                            Text(d.description!, style: textStyles.bodyMedium),
                          ],
                          SizedBox(height: spacing.xs),
                          Text(
                            'Booking: ${d.bookingId} · By: ${d.raisedBy}',
                            style: textStyles.bodySmall?.copyWith(
                              color: colors.textMuted,
                            ),
                          ),
                          SizedBox(height: spacing.md),
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: AppButton.primary(
                                  label: l10n.adminResolveAction,
                                  isLoading: _busy,
                                  onPressed: () =>
                                      _decide(d, DisputeStatus.resolved),
                                ),
                              ),
                              SizedBox(width: spacing.sm),
                              Expanded(
                                child: AppButton.secondary(
                                  label: l10n.rejectAction,
                                  onPressed: _busy
                                      ? null
                                      : () =>
                                            _decide(d, DisputeStatus.rejected),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
      ),
    );
  }
}

class AdminBroadcastScreen extends ConsumerStatefulWidget {
  const AdminBroadcastScreen({super.key});

  @override
  ConsumerState<AdminBroadcastScreen> createState() =>
      _AdminBroadcastScreenState();
}

class _AdminBroadcastScreenState extends ConsumerState<AdminBroadcastScreen> {
  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _bodyCtrl = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final adminUid = ref.read(authStateProvider).value?.uid;
    if (adminUid == null || _sending) return;
    final title = _titleCtrl.text.trim();
    final body = _bodyCtrl.text.trim();
    final l10n = AppLocalizations.of(context);
    if (title.isEmpty || body.isEmpty) return;

    setState(() => _sending = true);
    try {
      final count = await ref.read(adminRepositoryProvider).sendBroadcast(
        adminUid: adminUid,
        title: title,
        body: body,
      );
      if (!mounted) return;
      _titleCtrl.clear();
      _bodyCtrl.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.adminBroadcastSent(count))),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.actionFailedError)),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.spacing;

    return AdminGuard(
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.adminBroadcast)),
        body: ListView(
          padding: EdgeInsetsDirectional.all(spacing.lg),
          children: <Widget>[
            InlineAlertBanner(
              message: l10n.adminBroadcastWarning(
                AdminRepository.maxBroadcastRecipients,
              ),
              tone: InlineAlertTone.info,
            ),
            SizedBox(height: spacing.lg),
            AppTextField(
              controller: _titleCtrl,
              label: l10n.adminBroadcastTitleLabel,
            ),
            SizedBox(height: spacing.md),
            AppTextField(
              controller: _bodyCtrl,
              label: l10n.adminBroadcastBodyLabel,
              maxLines: 4,
            ),
            SizedBox(height: spacing.lg),
            AppButton.primary(
              label: l10n.adminBroadcastSendAction,
              isExpanded: true,
              isLoading: _sending,
              onPressed: _send,
            ),
          ],
        ),
      ),
    );
  }
}
