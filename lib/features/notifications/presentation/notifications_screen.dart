import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:farmfleet/core/data/data_providers.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/utils/app_formatters.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/features/auth/presentation/widgets/inline_alert_banner.dart';
import 'package:farmfleet/features/notifications/data/notification_repository.dart';
import 'package:farmfleet/features/notifications/domain/notification_item.dart';
import 'package:farmfleet/features/notifications/presentation/notification_providers.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  final List<NotificationItem> _olderItems = <NotificationItem>[];
  DocumentSnapshot<Map<String, dynamic>>? _olderCursor;
  bool _hasMoreOlder = true;
  bool _isLoadingOlder = false;
  bool _initialCursorFetched = false;
  bool _isMarkingAll = false;
  String? _errorBanner;

  Future<void> _ensureInitialCursor(String uid) async {
    if (_initialCursorFetched) return;
    _initialCursorFetched = true;
    try {
      final res = await ref
          .read(notificationRepositoryProvider)
          .fetchFeedBatch(
            uid: uid,
            limit: NotificationRepository.maxRealtimeLimit,
          );
      if (!mounted) return;
      setState(() {
        _olderCursor = res.lastDoc;
        _hasMoreOlder = res.hasMore;
      });
    } catch (_) {
      _initialCursorFetched = false;
    }
  }

  Future<void> _loadMoreOlder(String uid) async {
    if (_isLoadingOlder || !_hasMoreOlder) return;
    setState(() {
      _isLoadingOlder = true;
      _errorBanner = null;
    });
    try {
      if (!_initialCursorFetched) {
        await _ensureInitialCursor(uid);
      }
      if (!_hasMoreOlder || _olderCursor == null) {
        if (mounted) {
          setState(() {
            _isLoadingOlder = false;
            _hasMoreOlder = false;
          });
        }
        return;
      }
      final next = await ref
          .read(notificationRepositoryProvider)
          .fetchFeedBatch(
            uid: uid,
            startAfterDoc: _olderCursor,
            limit: 15,
          );
      if (!mounted) return;
      setState(() {
        _olderItems.addAll(next.items);
        _olderCursor = next.lastDoc;
        _hasMoreOlder = next.hasMore;
        _isLoadingOlder = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingOlder = false;
        _errorBanner = AppLocalizations.of(context).actionFailedError;
      });
    }
  }

  Future<void> _markAllRead(
    String uid,
    List<NotificationItem> allVisible,
  ) async {
    final unreadIds = allVisible
        .where((n) => !n.read)
        .map((n) => n.id)
        .toSet()
        .toList(growable: false);
    if (unreadIds.isEmpty || _isMarkingAll) return;

    setState(() {
      _isMarkingAll = true;
      _errorBanner = null;
    });
    try {
      await ref
          .read(notificationRepositoryProvider)
          .markBatchAsRead(uid: uid, notificationIds: unreadIds);
      if (!mounted) return;
      setState(() {
        for (var i = 0; i < _olderItems.length; i++) {
          if (!_olderItems[i].read) {
            _olderItems[i] = _olderItems[i].copyWith(read: true);
          }
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorBanner = AppLocalizations.of(context).actionFailedError;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isMarkingAll = false;
        });
      }
    }
  }

  Future<void> _onTapNotification(String uid, NotificationItem item) async {
    if (!item.read) {
      try {
        await ref
            .read(notificationRepositoryProvider)
            .markAsRead(uid: uid, notificationId: item.id);
        final idx = _olderItems.indexWhere((e) => e.id == item.id);
        if (idx >= 0 && mounted) {
          setState(() {
            _olderItems[idx] = _olderItems[idx].copyWith(read: true);
          });
        }
      } catch (_) {
        // Proceed with navigation even if offline mark-read is queued/fails.
      }
    }

    if (!mounted) return;
    final link = item.deepLink.trim();
    if (link.isNotEmpty && link.startsWith('/')) {
      context.push(link);
    } else if (item.bookingId != null && item.bookingId!.isNotEmpty) {
      context.push('/bookings/${item.bookingId}');
    }
  }

  IconData _iconForType(NotificationType type) {
    return switch (type) {
      NotificationType.bookingRequest => Icons.assignment_outlined,
      NotificationType.bookingAccepted => Icons.check_circle_outline_rounded,
      NotificationType.bookingRejected ||
      NotificationType.bookingCancelled => Icons.cancel_outlined,
      NotificationType.bookingStarted => Icons.agriculture_rounded,
      NotificationType.bookingReturned => Icons.assignment_return_outlined,
      NotificationType.bookingCompleted => Icons.task_alt_rounded,
      NotificationType.paymentMarked ||
      NotificationType.paymentReceived => Icons.payments_outlined,
      NotificationType.review => Icons.star_outline_rounded,
      NotificationType.planActive ||
      NotificationType.planRejected ||
      NotificationType.planExpiry => Icons.workspace_premium_outlined,
      NotificationType.requestResponse => Icons.reply_rounded,
      NotificationType.broadcast => Icons.notifications_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);
    final uid = ref.watch(authStateProvider).value?.uid;
    final recentAsync = ref.watch(recentNotificationsStreamProvider);

    if (uid != null && uid.isNotEmpty && !_initialCursorFetched) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _ensureInitialCursor(uid);
        }
      });
    }

    final recentList = recentAsync.value ?? const <NotificationItem>[];
    final recentIds = recentList.map((e) => e.id).toSet();
    final combined = <NotificationItem>[
      ...recentList,
      ..._olderItems.where((e) => !recentIds.contains(e.id)),
    ];
    final hasAnyUnread = combined.any((e) => !e.read);

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          HeroHeader(
            compact: true,
            height: 180,
            title: l10n.navNotifications,
            backgroundAssetPath: 'assets/images/cat_sprayer.jpg',
            trailing: (uid != null && hasAnyUnread)
                ? TextButton(
                    onPressed:
                        _isMarkingAll ? null : () => _markAllRead(uid, combined),
                    style: TextButton.styleFrom(
                      foregroundColor: colors.accent,
                    ),
                    child: Text(l10n.markAllReadAction),
                  )
                : null,
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                spacing.lg,
                spacing.sm,
                spacing.lg,
                spacing.zero,
              ),
              child: const OfflineBanner(),
            ),
            if (_errorBanner != null)
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  spacing.lg,
                  spacing.sm,
                  spacing.lg,
                  spacing.zero,
                ),
                child: InlineAlertBanner(message: _errorBanner!),
              ),
            Expanded(
              child: recentAsync.when(
                loading: () => SingleChildScrollView(
                  padding: EdgeInsetsDirectional.all(spacing.lg),
                  child: const SkeletonLoader(itemCount: 3),
                ),
                error: (_, _) => ErrorState(
                  message: l10n.actionFailedError,
                  onRetry: () => ref.invalidate(recentNotificationsStreamProvider),
                ),
                data: (_) {
                  if (combined.isEmpty) {
                    return EmptyState(
                      icon: Icons.notifications_none_rounded,
                      title: l10n.emptyNotificationsTitle,
                      message: l10n.emptyNotificationsFriendly,
                    );
                  }

                  final canPaginate =
                      combined.length >= NotificationRepository.maxRealtimeLimit &&
                      _hasMoreOlder;

                  return FurrowRefreshIndicator(
                    onRefresh: () async {
                      _olderItems.clear();
                      _initialCursorFetched = false;
                      ref.invalidate(recentNotificationsStreamProvider);
                      if (uid != null) {
                        await _ensureInitialCursor(uid);
                      }
                    },
                    child: ListView.separated(
                      padding: EdgeInsetsDirectional.all(spacing.lg),
                      itemCount: combined.length + (canPaginate ? 1 : 0),
                      separatorBuilder: (_, _) => SizedBox(height: spacing.sm),
                      itemBuilder: (context, index) {
                        if (index >= combined.length) {
                          return Padding(
                            padding: EdgeInsetsDirectional.only(top: spacing.sm),
                            child: AppButton.secondary(
                              label: l10n.loadMoreAction,
                              isLoading: _isLoadingOlder,
                              onPressed: uid == null
                                  ? null
                                  : () => _loadMoreOlder(uid),
                            ),
                          );
                        }

                        final item = combined[index];
                        final isUnread = !item.read;
                        return AccentEdge(
                          tone: isUnread
                              ? AccentEdgeTone.featured
                              : AccentEdgeTone.neutral,
                          backgroundColor: isUnread
                              ? colors.primaryContainer
                              : colors.surface,
                          borderColor: isUnread
                              ? colors.accentBorder
                              : colors.border,
                          onTap: uid == null
                              ? null
                              : () => _onTapNotification(uid, item),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  color: isUnread
                                      ? colors.accentContainer
                                      : colors.primaryContainer,
                                  shape: BoxShape.circle,
                                ),
                                child: SizedBox(
                                  width: sizes.actionIconBox,
                                  height: sizes.actionIconBox,
                                  child: Icon(
                                    _iconForType(item.type),
                                    size: sizes.iconMd,
                                    color: isUnread
                                        ? colors.onAccentContainer
                                        : colors.onPrimaryContainer,
                                  ),
                                ),
                              ),
                              SizedBox(width: spacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Row(
                                      children: <Widget>[
                                        if (isUnread) ...<Widget>[
                                          DecoratedBox(
                                            decoration: BoxDecoration(
                                              color: colors.accent,
                                              shape: BoxShape.circle,
                                            ),
                                            child: const SizedBox(
                                              width: 8,
                                              height: 8,
                                            ),
                                          ),
                                          SizedBox(width: spacing.xs),
                                        ],
                                        Expanded(
                                          child: Text(
                                            item.title,
                                            style: textStyles.titleSmall
                                                ?.copyWith(
                                                  fontWeight: isUnread
                                                      ? FontWeight.w800
                                                      : FontWeight.w600,
                                                ),
                                          ),
                                        ),
                                        if (item.createdAt != null) ...<Widget>[
                                          SizedBox(width: spacing.sm),
                                          Text(
                                            AppFormatters.formatDate(
                                              item.createdAt!,
                                            ),
                                            style: textStyles.labelSmall
                                                ?.copyWith(
                                                  color: colors.textMuted,
                                                ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    SizedBox(height: spacing.xs),
                                    Text(
                                      item.body,
                                      style: textStyles.bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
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
