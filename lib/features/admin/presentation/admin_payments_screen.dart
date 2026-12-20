import 'package:cached_network_image/cached_network_image.dart';
import 'package:farmfleet/core/data/data_providers.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/utils/app_formatters.dart';
import 'package:farmfleet/core/utils/paged.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/admin/presentation/admin_guard.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/features/plans/domain/payment_request.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AdminPaymentsScreen extends ConsumerStatefulWidget {
  const AdminPaymentsScreen({super.key});

  @override
  ConsumerState<AdminPaymentsScreen> createState() =>
      _AdminPaymentsScreenState();
}

class _AdminPaymentsScreenState extends ConsumerState<AdminPaymentsScreen> {
  final List<PaymentRequest> _items = <PaymentRequest>[];
  Paged<PaymentRequest>? _lastPage;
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
          .read(planRequestRepositoryProvider)
          .listForAdmin(status: PaymentRequestStatus.pending);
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
      final next = await ref.read(planRequestRepositoryProvider).listForAdmin(
        status: PaymentRequestStatus.pending,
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

  Future<void> _approve(PaymentRequest req) async {
    final adminUid = ref.read(authStateProvider).value?.uid;
    if (adminUid == null || _busy) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final now = DateTime.now();
      DateTime expiry;
      if (req.requestedPlan == RequestedPlan.featured) {
        expiry = now.add(const Duration(days: 30));
      } else {
        final targetUser = await ref
            .read(authRepositoryProvider)
            .getUserById(req.userId);
        final currentExpiry = targetUser?.planExpiry;
        final base = (currentExpiry != null && currentExpiry.isAfter(now))
            ? currentExpiry
            : now;
        expiry = base.add(const Duration(days: 30));
      }

      await ref.read(planRequestRepositoryProvider).reviewByAdmin(
        request: req,
        adminUid: adminUid,
        approve: true,
        planOrFeatureExpiry: expiry,
        notificationTitle: l10n.adminPaymentApprovedNotifTitle,
        notificationBody: l10n.adminPaymentApprovedNotifBody(
          req.requestedPlan.name.toUpperCase(),
          AppFormatters.formatDate(expiry),
        ),
      );
      if (!mounted) return;
      setState(() => _items.removeWhere((e) => e.id == req.id));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.adminSavedMessage)),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.actionFailedError)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reject(PaymentRequest req) async {
    final adminUid = ref.read(authStateProvider).value?.uid;
    if (adminUid == null || _busy) return;
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    final note = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.adminRejectPaymentTitle),
        content: AppTextField(
          controller: controller,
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
              final text = controller.text.trim();
              if (text.isEmpty) return;
              Navigator.of(ctx).pop(text);
            },
            child: Text(l10n.rejectAction),
          ),
        ],
      ),
    );
    controller.dispose();
    if (note == null || note.isEmpty || !mounted) return;

    setState(() => _busy = true);
    try {
      await ref.read(planRequestRepositoryProvider).reviewByAdmin(
        request: req,
        adminUid: adminUid,
        approve: false,
        adminNote: note,
        notificationTitle: l10n.adminPaymentRejectedNotifTitle,
        notificationBody: l10n.adminPaymentRejectedNotifBody(note),
      );
      if (!mounted) return;
      setState(() => _items.removeWhere((e) => e.id == req.id));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.adminSavedMessage)),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.actionFailedError)),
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
        appBar: AppBar(title: Text(l10n.adminPaymentRequests)),
        body: _loading
            ? Padding(
                padding: EdgeInsetsDirectional.all(spacing.lg),
                child: const SkeletonLoader(itemCount: 3),
              )
            : _error != null
            ? ErrorState(message: l10n.actionFailedError, onRetry: _loadFirst)
            : _items.isEmpty
            ? EmptyState(
                icon: Icons.payments_outlined,
                message: l10n.adminNoPendingPayments,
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
                    final req = _items[index];
                    return AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              StatusPill(
                                label: req.requestedPlan.name.toUpperCase(),
                                variant: StatusPillVariant.ochre,
                              ),
                              Text(
                                AppFormatters.formatPkr(req.amount),
                                style: textStyles.titleMedium,
                              ),
                            ],
                          ),
                          SizedBox(height: spacing.sm),
                          Text(
                            '${l10n.adminUserIdLabel}: ${req.userId}',
                            style: textStyles.bodySmall?.copyWith(
                              color: colors.textMuted,
                            ),
                          ),
                          Text(
                            '${l10n.planMethodLabel}: ${req.method.name} · TX: ${req.transactionId}',
                            style: textStyles.bodyMedium,
                          ),
                          if (req.equipmentId != null)
                            Text(
                              '${l10n.adminEquipmentIdLabel}: ${req.equipmentId}',
                              style: textStyles.bodySmall?.copyWith(
                                color: colors.textMuted,
                              ),
                            ),
                          if (req.createdAt != null)
                            Text(
                              AppFormatters.formatDate(req.createdAt!),
                              style: textStyles.bodySmall?.copyWith(
                                color: colors.textMuted,
                              ),
                            ),
                          if (req.screenshotUrl != null &&
                              req.screenshotUrl!.isNotEmpty) ...<Widget>[
                            SizedBox(height: spacing.sm),
                            ClipRRect(
                              borderRadius: context.sizes.cardBorderRadius,
                              child: CachedNetworkImage(
                                imageUrl: req.screenshotUrl!,
                                height: 180,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ],
                          SizedBox(height: spacing.md),
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: AppButton.primary(
                                  label: l10n.adminApproveAction,
                                  isLoading: _busy,
                                  onPressed: () => _approve(req),
                                ),
                              ),
                              SizedBox(width: spacing.sm),
                              Expanded(
                                child: AppButton.secondary(
                                  label: l10n.rejectAction,
                                  onPressed: _busy ? null : () => _reject(req),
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
