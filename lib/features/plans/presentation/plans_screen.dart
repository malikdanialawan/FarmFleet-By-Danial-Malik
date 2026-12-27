import 'dart:io';

import 'package:farmfleet/core/data/data_providers.dart';
import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/core/services/image_service.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/utils/app_formatters.dart';
import 'package:farmfleet/core/utils/paged.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/domain/app_user.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/features/auth/presentation/widgets/inline_alert_banner.dart';
import 'package:farmfleet/features/bookings/domain/booking.dart';
import 'package:farmfleet/features/bookings/presentation/booking_payment_section.dart';
import 'package:farmfleet/features/listings/domain/equipment.dart';
import 'package:farmfleet/features/plans/domain/payment_request.dart';
import 'package:farmfleet/features/settings/domain/config_models.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// `config/plans` with placeholder fallback.
final plansConfigProvider = FutureProvider.autoDispose<PlansConfig>((ref) async {
  try {
    return await ref.read(configRepositoryProvider).getPlansConfig();
  } catch (_) {
    return const PlansConfig();
  }
});

final _ownerMachinesProvider = FutureProvider.autoDispose
    .family<List<Equipment>, String>((ref, uid) async {
      final page = await ref
          .read(equipmentRepositoryProvider)
          .ownerListings(ownerId: uid, onlyActive: true);
      return page.items;
    });

final _myPlanRequestsProvider = FutureProvider.autoDispose
    .family<List<PaymentRequest>, String>((ref, uid) async {
      final page = await ref
          .read(planRequestRepositoryProvider)
          .listForUser(userId: uid);
      return page.items;
    });

String planProofLocation(RequestedPlan plan, {String? equipmentId}) =>
    '/plans/proof?plan=${plan.name}'
    '${equipmentId == null ? '' : '&equipmentId=$equipmentId'}';

/// True when [expiry] is within 5 days (and still in the future).
bool planExpiresSoon(DateTime? expiry, [DateTime? now]) {
  if (expiry == null) return false;
  final n = now ?? DateTime.now();
  return expiry.isAfter(n) && expiry.difference(n).inDays < 5;
}

class PlansScreen extends ConsumerWidget {
  const PlansScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.spacing;
    final colors = context.colors;
    final plan = ref.watch(effectivePlanProvider);
    final user = ref.watch(currentUserDocProvider).value;
    final cfgAsync = ref.watch(plansConfigProvider);
    final cfg = cfgAsync.value ?? const PlansConfig();
    final expiry = user?.planExpiry;
    final expired = user != null &&
        user.plan != UserPlan.free &&
        plan == UserPlan.free;

    String name(UserPlan p) => switch (p) {
      UserPlan.free => l10n.planFree,
      UserPlan.plus => l10n.badgePlus,
      UserPlan.pro => l10n.badgePro,
    };

    Widget card(UserPlan p, PlanDisplayTier t) {
      final current = p == plan;
      final isPro = p == UserPlan.pro;
      return Padding(
        padding: EdgeInsetsDirectional.only(bottom: spacing.md),
        child: AppCard(
          padding: EdgeInsetsDirectional.zero,
          borderColor: isPro
              ? colors.accent
              : (current ? colors.primary : null),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (isPro)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.accent,
                  ),
                  child: Padding(
                    padding: EdgeInsetsDirectional.symmetric(
                      horizontal: spacing.lg,
                      vertical: spacing.xs,
                    ),
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.star_rounded,
                          size: context.sizes.iconSm,
                          color: colors.onAccent,
                        ),
                        SizedBox(width: spacing.xs),
                        Text(
                          l10n.badgeFeatured,
                          style: context.textStyles.labelMedium?.copyWith(
                            color: colors.onAccent,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              Padding(
                padding: EdgeInsetsDirectional.all(spacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            name(p),
                            style: context.textStyles.headlineSmall,
                          ),
                        ),
                        if (current)
                          StatusPill(
                            label: l10n.planCurrent,
                            variant: StatusPillVariant.success,
                          ),
                      ],
                    ),
                    SizedBox(height: spacing.xs),
                    Text(
                      p == UserPlan.free
                          ? AppFormatters.formatPkr(0)
                          : l10n.planPerMonth(
                              AppFormatters.formatPkr(t.monthlyPrice),
                            ),
                      style: context.textStyles.titleLarge?.copyWith(
                        color: isPro ? colors.primary : colors.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: spacing.md),
                    _Bullet(l10n.planMachines(t.slotLimit)),
                    _Bullet(l10n.planPhotos(t.photoLimit)),
                    _Bullet(
                      l10n.planCommission((t.commissionRate * 100).round()),
                    ),
                    if (p == UserPlan.plus) _Bullet(l10n.planBasicAnalytics),
                    if (isPro) ...<Widget>[
                      _Bullet(l10n.planFeaturedPlacement),
                      _Bullet(l10n.planFullAnalytics),
                    ],
                    if (p != UserPlan.free && !current) ...<Widget>[
                      SizedBox(height: spacing.md),
                      if (isPro)
                        AccentButton(
                          label: l10n.planChooseAction(name(p)),
                          trailingArrow: true,
                          onPressed: () async {
                            await context.push(
                              planProofLocation(RequestedPlan.pro),
                            );
                            if (user != null) {
                              ref.invalidate(_myPlanRequestsProvider(user.uid));
                            }
                          },
                        )
                      else
                        AppButton.primary(
                          label: l10n.planChooseAction(name(p)),
                          isExpanded: true,
                          onPressed: () async {
                            await context.push(
                              planProofLocation(RequestedPlan.plus),
                            );
                            if (user != null) {
                              ref.invalidate(_myPlanRequestsProvider(user.uid));
                            }
                          },
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    TableRow row(String a, String b, String c, String d, {bool head = false}) {
      final style = head
          ? context.textStyles.titleSmall
          : context.textStyles.bodyMedium;
      Widget cell(String s) => Padding(
        padding: EdgeInsetsDirectional.symmetric(
          vertical: spacing.sm,
          horizontal: spacing.xs,
        ),
        child: Text(s, style: style),
      );
      return TableRow(children: <Widget>[cell(a), cell(b), cell(c), cell(d)]);
    }

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          HeroHeader(
            compact: true,
            height: 180,
            title: l10n.plansScreenTitle,
            backgroundAssetPath: 'assets/images/welcome_3.jpg',
            leading: BackButton(color: colors.heroText),
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: cfgAsync.isLoading && !cfgAsync.hasValue
            ? Padding(
                padding: EdgeInsetsDirectional.all(spacing.lg),
                child: const SkeletonLoader(itemCount: 3),
              )
            : ListView(
                padding: EdgeInsetsDirectional.all(spacing.lg),
                children: <Widget>[
                  const OfflineBanner(),
                  Text(l10n.plansHeroSubtitle),
                  SizedBox(height: spacing.sm),
                  if (plan != UserPlan.free && expiry != null)
                    StatusPill(
                      label: l10n.planActiveUntil(AppFormatters.formatDate(expiry)),
                      variant: planExpiresSoon(expiry)
                          ? StatusPillVariant.warning
                          : StatusPillVariant.success,
                    ),
                  if (expired) InlineAlertBanner(message: l10n.planExpiredNote),
                  SizedBox(height: spacing.md),
                  card(UserPlan.free, cfg.free),
                  card(UserPlan.plus, cfg.plus),
                  card(UserPlan.pro, cfg.pro),
                  SectionHeader(title: l10n.planCompareHeading),
                  SizedBox(height: spacing.sm),
                  Table(
                    border: TableBorder.all(color: colors.borderSubtle),
                    children: <TableRow>[
                      row('', l10n.planFree, l10n.badgePlus, l10n.badgePro,
                          head: true),
                      row(l10n.cmpMachines, '${cfg.free.slotLimit}',
                          '${cfg.plus.slotLimit}', '${cfg.pro.slotLimit}'),
                      row(l10n.cmpPhotos, '${cfg.free.photoLimit}',
                          '${cfg.plus.photoLimit}', '${cfg.pro.photoLimit}'),
                      row(
                        l10n.cmpCommission,
                        '${(cfg.free.commissionRate * 100).round()}%',
                        '${(cfg.plus.commissionRate * 100).round()}%',
                        '${(cfg.pro.commissionRate * 100).round()}%',
                      ),
                      row(l10n.cmpAnalytics, l10n.cmpNone, l10n.cmpBasic,
                          l10n.cmpFull),
                      row(l10n.cmpFeatured, l10n.cmpNo, l10n.cmpNo,
                          l10n.cmpYes),
                    ],
                  ),
                  SizedBox(height: spacing.xl),
                  SectionHeader(title: l10n.planFeaturedHeading),
                  SizedBox(height: spacing.sm),
                  Text(
                    l10n.planFeaturedBody(
                      AppFormatters.formatPkr(cfg.featuredPrice),
                      cfg.featuredDays,
                    ),
                  ),
                  SizedBox(height: spacing.sm),
                  if (plan != UserPlan.pro)
                    Text(l10n.planFeaturedProOnly)
                  else if (user != null)
                    _FeaturedPicker(uid: user.uid),
                  if (user != null) ...<Widget>[
                    SizedBox(height: spacing.xl),
                    _MyRequestsSection(uid: user.uid),
                  ],
                  SizedBox(height: spacing.md),
                  AppButton.secondary(
                    label: l10n.planMyRequestsAction,
                    icon: Icons.receipt_long_outlined,
                    isExpanded: true,
                    onPressed: () => context.push('/plans/requests'),
                  ),
                ],
              ),
      ),
          ),
        ],
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(bottom: context.spacing.xs),
      child: Row(
        children: <Widget>[
          Icon(Icons.check_rounded,
              size: context.sizes.iconMd, color: context.colors.success),
          SizedBox(width: context.spacing.sm),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

class _FeaturedPicker extends ConsumerWidget {
  const _FeaturedPicker({required this.uid});
  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(_ownerMachinesProvider(uid));
    return async.when(
      loading: () => const SkeletonLoader(itemCount: 1),
      error: (_, _) => ErrorState(
        message: l10n.actionFailedError,
        onRetry: () => ref.invalidate(_ownerMachinesProvider(uid)),
      ),
      data: (items) {
        if (items.isEmpty) {
          return Text(l10n.planNoMachines);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(l10n.planPickMachine, style: context.textStyles.titleSmall),
            for (final e in items)
              ListTile(
                minTileHeight: context.sizes.minTapTarget,
                contentPadding: EdgeInsetsDirectional.zero,
                title: Text(e.title),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push(
                  planProofLocation(RequestedPlan.featured, equipmentId: e.id),
                ),
              ),
          ],
        );
      },
    );
  }
}

class PlanProofScreen extends ConsumerStatefulWidget {
  const PlanProofScreen({
    required this.plan,
    this.equipmentId,
    super.key,
  });

  final RequestedPlan plan;
  final String? equipmentId;

  @override
  ConsumerState<PlanProofScreen> createState() => _PlanProofScreenState();
}

class _PlanProofScreenState extends ConsumerState<PlanProofScreen> {
  final _txCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  PaymentMethod _method = PaymentMethod.jazzcash;
  File? _shot;
  bool _busy = false;
  bool _failed = false;
  bool _hasPending = false;
  bool _txError = false;
  bool _amountError = false;
  bool _amountMismatch = false;
  bool _amountSeeded = false;

  @override
  void initState() {
    super.initState();
    _checkPending();
  }

  @override
  void dispose() {
    _txCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _checkPending() async {
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null) return;
    try {
      final page = await ref
          .read(planRequestRepositoryProvider)
          .listForUser(userId: uid);
      if (mounted) {
        setState(() {
          _hasPending = page.items.any(
            (r) => r.status == PaymentRequestStatus.pending,
          );
        });
      }
    } catch (_) {}
  }

  int _price(PlansConfig c) => switch (widget.plan) {
    RequestedPlan.plus => c.plus.monthlyPrice,
    RequestedPlan.pro => c.pro.monthlyPrice,
    RequestedPlan.featured => c.featuredPrice,
  };

  Future<void> _submit() async {
    final uid = ref.read(authStateProvider).value?.uid;
    final cfg = ref.read(plansConfigProvider).value ?? const PlansConfig();
    final expectedPrice = _price(cfg);
    final tx = _txCtrl.text.trim();
    final amount = int.tryParse(_amountCtrl.text.trim());
    setState(() {
      _txError = tx.length < 4 || tx.length > 40;
      _amountError = amount == null || amount <= 0;
      _amountMismatch = !_amountError && amount != expectedPrice;
    });
    if (uid == null || _txError || _amountError || _amountMismatch) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      String? url;
      if (_shot != null) {
        url = await ref
            .read(imageServiceProvider)
            .uploadToCloudinary(_shot!, folder: 'farmfleet/proofs');
      }
      await ref
          .read(planRequestRepositoryProvider)
          .create(
            userId: uid,
            requestedPlan: widget.plan,
            equipmentId: widget.equipmentId,
            amount: amount!,
            method: _method,
            transactionId: tx,
            screenshotUrl: url,
          );
      await ref
          .read(firebaseAnalyticsProvider)
          .logEvent(name: 'plan_upgrade_requested');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).planProofSent)),
      );
      context.pop();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.spacing;
    final cfg = ref.watch(plansConfigProvider).value ?? const PlansConfig();
    final pay = ref.watch(paymentConfigProvider).value ?? const PaymentConfig();
    final price = _price(cfg);
    if (!_amountSeeded) {
      _amountSeeded = true;
      _amountCtrl.text = '$price';
    }
    final methods = <PaymentMethod, String>{
      PaymentMethod.jazzcash: l10n.paymentJazzCash,
      PaymentMethod.easypaisa: l10n.paymentEasypaisa,
      PaymentMethod.bank: l10n.paymentBank,
    };
    final selectedInfo = PaymentAccountsList.resolveMethod(pay, _method, l10n);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.planProofTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsetsDirectional.all(spacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const OfflineBanner(),
              Text(l10n.planProofIntro(AppFormatters.formatPkr(price))),
              SizedBox(height: spacing.md),
              if (_hasPending) ...<Widget>[
                InlineAlertBanner(message: l10n.planPendingExists),
                SizedBox(height: spacing.md),
              ],
              Text(l10n.planMethodLabel,
                  style: context.textStyles.titleSmall),
              SizedBox(height: spacing.xs),
              Wrap(
                spacing: spacing.sm,
                children: <Widget>[
                  for (final e in methods.entries)
                    ChoiceChip(
                      label: Text(e.value),
                      selected: _method == e.key,
                      onSelected: (_) => setState(() => _method = e.key),
                    ),
                ],
              ),
              SizedBox(height: spacing.md),
              PaymentAccountTile(
                title: selectedInfo.title,
                number: selectedInfo.number,
                holder: selectedInfo.holder,
              ),
              SizedBox(height: spacing.sm),
              Text(
                l10n.planRefFormatHint(widget.plan.name.toUpperCase()),
                style: context.textStyles.bodySmall?.copyWith(
                  color: context.colors.textMuted,
                ),
              ),
              SizedBox(height: spacing.md),
              AppTextField(
                label: l10n.planTxnLabel,
                controller: _txCtrl,
                textDirection: TextDirection.ltr,
                errorText: _txError ? l10n.planTxnError : null,
              ),
              SizedBox(height: spacing.md),
              AppTextField(
                label: l10n.planAmountLabel,
                controller: _amountCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.digitsOnly,
                ],
                errorText: _amountError
                    ? l10n.planAmountError
                    : (_amountMismatch
                          ? l10n.planAmountMismatchError(
                              AppFormatters.formatPkr(price),
                            )
                          : null),
              ),
              SizedBox(height: spacing.md),
              AppButton.secondary(
                label: _shot == null ? l10n.payReceiptAdd : l10n.payReceiptChange,
                icon: Icons.image_outlined,
                isExpanded: true,
                onPressed: _busy
                    ? null
                    : () async {
                        final f = await ref
                            .read(imageServiceProvider)
                            .pickAndCompress(AppImageSource.gallery);
                        if (f != null && mounted) setState(() => _shot = f);
                      },
              ),
              if (_failed) ...<Widget>[
                SizedBox(height: spacing.md),
                InlineAlertBanner(message: l10n.actionFailedError),
              ],
              SizedBox(height: spacing.xl),
              AppButton.primary(
                label: l10n.paySubmitAction,
                isExpanded: true,
                isLoading: _busy,
                onPressed: _hasPending ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PlanRequestsScreen extends ConsumerStatefulWidget {
  const PlanRequestsScreen({super.key});

  @override
  ConsumerState<PlanRequestsScreen> createState() => _PlanRequestsScreenState();
}

class _PlanRequestsScreenState extends ConsumerState<PlanRequestsScreen> {
  Paged<PaymentRequest>? _page;
  bool _loading = true;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool more = false}) async {
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null) return;
    setState(() {
      _loading = true;
      _error = false;
    });
    try {
      final p = await ref
          .read(planRequestRepositoryProvider)
          .listForUser(userId: uid, previousPage: more ? _page : null);
      if (mounted) setState(() => _page = p);
    } catch (_) {
      if (mounted) setState(() => _error = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.spacing;
    final items = _page?.items ?? const <PaymentRequest>[];
    String planName(PaymentRequest r) => switch (r.requestedPlan) {
      RequestedPlan.plus => l10n.badgePlus,
      RequestedPlan.pro => l10n.badgePro,
      RequestedPlan.featured => l10n.planFeaturedHeading,
    };
    Widget body;
    if (_error && items.isEmpty) {
      body = ErrorState(message: l10n.actionFailedError, onRetry: _load);
    } else if (_loading && items.isEmpty) {
      body = Padding(
        padding: EdgeInsetsDirectional.all(spacing.lg),
        child: const SkeletonLoader(itemCount: 3),
      );
    } else if (items.isEmpty) {
      body = EmptyState(
        icon: Icons.receipt_long_outlined,
        message: l10n.planRequestsEmpty,
      );
    } else {
      body = ListView(
        padding: EdgeInsetsDirectional.all(spacing.lg),
        children: <Widget>[
          for (final r in items)
            Padding(
              padding: EdgeInsetsDirectional.only(bottom: spacing.sm),
              child: AppCard(
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(planName(r),
                              style: context.textStyles.titleSmall),
                          Text(AppFormatters.formatPkr(r.amount)),
                          if (r.createdAt != null)
                            Text(AppFormatters.formatDate(r.createdAt!)),
                          if (r.adminNote.isNotEmpty) Text(r.adminNote),
                        ],
                      ),
                    ),
                    StatusPill(
                      label: switch (r.status) {
                        PaymentRequestStatus.pending => l10n.reqStatusPending,
                        PaymentRequestStatus.approved => l10n.reqStatusApproved,
                        PaymentRequestStatus.rejected => l10n.reqStatusRejected,
                      },
                      variant: switch (r.status) {
                        PaymentRequestStatus.pending => StatusPillVariant.ochre,
                        PaymentRequestStatus.approved =>
                          StatusPillVariant.success,
                        PaymentRequestStatus.rejected =>
                          StatusPillVariant.warning,
                      },
                    ),
                  ],
                ),
              ),
            ),
          if (_page?.hasMore ?? false)
            AppButton.secondary(
              label: l10n.loadMoreAction,
              isLoading: _loading,
              onPressed: () => _load(more: true),
            ),
        ],
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(l10n.planRequestsTitle)),
      body: SafeArea(child: body),
    );
  }
}

class _MyRequestsSection extends ConsumerWidget {
  const _MyRequestsSection({required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.spacing;
    final async = ref.watch(_myPlanRequestsProvider(uid));

    String planName(PaymentRequest r) => switch (r.requestedPlan) {
      RequestedPlan.plus => l10n.badgePlus,
      RequestedPlan.pro => l10n.badgePro,
      RequestedPlan.featured => l10n.planFeaturedHeading,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SectionHeader(title: l10n.planRequestsTitle),
        SizedBox(height: spacing.sm),
        async.when(
          loading: () => const SkeletonLoader(itemCount: 1),
          error: (_, _) => ErrorState(
            message: l10n.actionFailedError,
            onRetry: () => ref.invalidate(_myPlanRequestsProvider(uid)),
          ),
          data: (items) {
            if (items.isEmpty) {
              return Text(
                l10n.planRequestsEmpty,
                style: context.textStyles.bodyMedium?.copyWith(
                  color: context.colors.textMuted,
                ),
              );
            }
            final preview = items.take(5).toList(growable: false);
            return Column(
              children: <Widget>[
                for (final r in preview)
                  Padding(
                    padding: EdgeInsetsDirectional.only(bottom: spacing.sm),
                    child: AppCard(
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  planName(r),
                                  style: context.textStyles.titleSmall,
                                ),
                                Text(AppFormatters.formatPkr(r.amount)),
                                if (r.createdAt != null)
                                  Text(
                                    AppFormatters.formatDate(r.createdAt!),
                                    style: context.textStyles.bodySmall
                                        ?.copyWith(
                                          color: context.colors.textMuted,
                                        ),
                                  ),
                                if (r.status == PaymentRequestStatus.rejected &&
                                    r.adminNote.isNotEmpty)
                                  Text(
                                    r.adminNote,
                                    style: context.textStyles.bodySmall
                                        ?.copyWith(
                                          color: context.colors.warning,
                                        ),
                                  ),
                              ],
                            ),
                          ),
                          StatusPill(
                            label: switch (r.status) {
                              PaymentRequestStatus.pending =>
                                l10n.reqStatusPending,
                              PaymentRequestStatus.approved =>
                                l10n.reqStatusApproved,
                              PaymentRequestStatus.rejected =>
                                l10n.reqStatusRejected,
                            },
                            variant: switch (r.status) {
                              PaymentRequestStatus.pending =>
                                StatusPillVariant.ochre,
                              PaymentRequestStatus.approved =>
                                StatusPillVariant.success,
                              PaymentRequestStatus.rejected =>
                                StatusPillVariant.warning,
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Once per day on app open: self `plan_expiry` notification when the plan
/// ends within 5 days.
final planExpiryReminderProvider = Provider<void>((ref) {
  var done = false;
  ref.listen<AsyncValue<AppUser?>>(currentUserDocProvider, (_, next) async {
    final u = next.value;
    if (done || u == null || u.plan == UserPlan.free) return;
    if (!planExpiresSoon(u.planExpiry)) return;
    done = true;
    final prefs = ref.read(sharedPreferencesProvider);
    final key = 'plan_expiry_notified_${u.uid}';
    final today = DateTime.now().toIso8601String().substring(0, 10);
    if (prefs.getString(key) == today) return;
    await prefs.setString(key, today);
    final l10n = lookupAppLocalizations(ref.read(localeProvider));
    try {
      await ref
          .read(notificationRepositoryProvider)
          .createPlanExpiryReminder(
            uid: u.uid,
            title: l10n.planExpiryNotifTitle,
            body: l10n.planExpiryNotifBody(
              AppFormatters.formatDate(u.planExpiry!),
            ),
          );
    } catch (_) {}
  }, fireImmediately: true);
});