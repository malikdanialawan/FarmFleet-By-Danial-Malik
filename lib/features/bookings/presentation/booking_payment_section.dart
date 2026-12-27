import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:farmfleet/core/data/data_providers.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/core/services/image_service.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/utils/app_formatters.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/presentation/widgets/inline_alert_banner.dart';
import 'package:farmfleet/features/bookings/domain/booking.dart';
import 'package:farmfleet/features/settings/domain/config_models.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// `config/payment` with a safe empty fallback (placeholder text is shown).
final paymentConfigProvider = FutureProvider.autoDispose<PaymentConfig>((
  ref,
) async {
  try {
    return await ref.read(configRepositoryProvider).getPaymentConfig();
  } catch (_) {
    return const PaymentConfig();
  }
});

class PaymentStatusPill extends StatelessWidget {
  const PaymentStatusPill({required this.status, super.key});

  final PaymentStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (status) {
      PaymentStatus.unpaid => StatusPill(
        label: l10n.payStatusUnpaid,
        variant: StatusPillVariant.neutral,
      ),
      PaymentStatus.pending => StatusPill(
        label: l10n.payStatusPending,
        variant: StatusPillVariant.ochre,
      ),
      PaymentStatus.received => StatusPill(
        label: l10n.payStatusReceived,
        variant: StatusPillVariant.success,
      ),
    };
  }
}

/// Payment card on the booking detail (status, proof, role actions).
class BookingPaymentSection extends ConsumerStatefulWidget {
  const BookingPaymentSection({
    required this.booking,
    required this.isOwner,
    required this.isRenter,
    super.key,
  });

  final Booking booking;
  final bool isOwner;
  final bool isRenter;

  @override
  ConsumerState<BookingPaymentSection> createState() =>
      _BookingPaymentSectionState();
}

class _BookingPaymentSectionState extends ConsumerState<BookingPaymentSection> {
  bool _busy = false;
  bool _failed = false;

  Future<void> _confirm() async {
    final l10n = AppLocalizations.of(context);
    final b = widget.booking;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      await ref
          .read(bookingRepositoryProvider)
          .confirmPaymentByOwner(
            bookingId: b.id,
            ownerId: b.ownerId,
            renterId: b.renterId,
            notificationTitle: l10n.payNotifReceivedTitle,
            notificationBody: l10n.payNotifReceivedBody(b.referenceId),
          );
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
    final colors = context.colors;
    final textStyles = context.textStyles;
    final b = widget.booking;
    final open = b.status == BookingStatus.accepted ||
        b.status == BookingStatus.ongoing ||
        b.status == BookingStatus.returnedPending ||
        b.status == BookingStatus.completed;
    if (!open || !(widget.isOwner || widget.isRenter)) {
      return const SizedBox.shrink();
    }
    final canPay = widget.isRenter && b.paymentStatus == PaymentStatus.unpaid;
    final canConfirm = widget.isOwner &&
        (b.paymentStatus == PaymentStatus.pending ||
            (b.paymentStatus == PaymentStatus.unpaid &&
                b.paymentMethod == PaymentMethod.cash));

    return Padding(
      padding: EdgeInsetsDirectional.only(bottom: spacing.lg),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    l10n.paymentMethodLabel,
                    style: textStyles.titleMedium,
                  ),
                ),
                PaymentStatusPill(status: b.paymentStatus),
              ],
            ),
            if ((b.paymentReference ?? '').isNotEmpty) ...<Widget>[
              SizedBox(height: spacing.sm),
              Text(l10n.payRefValue(b.paymentReference!)),
              if (b.paidAmount != null)
                Text(AppFormatters.formatPkr(b.paidAmount!)),
            ],
            if ((b.receiptUrl ?? '').isNotEmpty) ...<Widget>[
              SizedBox(height: spacing.sm),
              ClipRRect(
                borderRadius: context.sizes.cardBorderRadius,
                child: CachedNetworkImage(
                  imageUrl: b.receiptUrl!,
                  height: 120,
                  fit: BoxFit.cover,
                  errorWidget: (_, _, _) => Icon(
                    Icons.receipt_long_outlined,
                    color: colors.textMuted,
                  ),
                ),
              ),
            ],
            if (_failed) ...<Widget>[
              SizedBox(height: spacing.sm),
              InlineAlertBanner(message: l10n.actionFailedError),
            ],
            if (canPay) ...<Widget>[
              SizedBox(height: spacing.md),
              AppButton.primary(
                label: b.paymentMethod == PaymentMethod.cash
                    ? l10n.payIPaidAction
                    : l10n.payInstructionsTitle,
                isExpanded: true,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PaymentInstructionsScreen(booking: b),
                  ),
                ),
              ),
            ],
            if (canConfirm) ...<Widget>[
              SizedBox(height: spacing.md),
              AppButton.primary(
                label: l10n.payConfirmReceivedAction,
                isExpanded: true,
                isLoading: _busy,
                onPressed: _confirm,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class PaymentInstructionsScreen extends ConsumerStatefulWidget {
  const PaymentInstructionsScreen({required this.booking, super.key});

  final Booking booking;

  @override
  ConsumerState<PaymentInstructionsScreen> createState() =>
      _PaymentInstructionsScreenState();
}

class _PaymentInstructionsScreenState
    extends ConsumerState<PaymentInstructionsScreen> {
  final _refCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  File? _receipt;
  bool _busy = false;
  bool _failed = false;
  bool _refError = false;

  @override
  void dispose() {
    _refCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickReceipt() async {
    final f = await ref
        .read(imageServiceProvider)
        .pickAndCompress(AppImageSource.gallery);
    if (f != null && mounted) setState(() => _receipt = f);
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final b = widget.booking;
    final reference = _refCtrl.text.trim();
    if (reference.isEmpty || reference.length > 40) {
      setState(() => _refError = true);
      return;
    }
    setState(() {
      _refError = false;
      _busy = true;
      _failed = false;
    });
    try {
      String? url;
      if (_receipt != null) {
        url = await ref
            .read(imageServiceProvider)
            .uploadToCloudinary(_receipt!, folder: 'farmfleet/receipts');
      }
      await ref
          .read(bookingRepositoryProvider)
          .markPaymentByRenter(
            bookingId: b.id,
            renterId: b.renterId,
            ownerId: b.ownerId,
            paymentReference: reference,
            paidAmount: int.tryParse(_amountCtrl.text.trim()),
            receiptUrl: url,
            notificationTitle: l10n.payNotifMarkedTitle,
            notificationBody: l10n.payNotifMarkedBody(b.referenceId),
          );
      await ref
          .read(firebaseAnalyticsProvider)
          .logEvent(name: 'payment_marked');
      if (mounted) Navigator.of(context).pop();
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
    final config = ref.watch(paymentConfigProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.payInstructionsTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsetsDirectional.all(spacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const OfflineBanner(),
              Text(l10n.payInstructionsHint),
              SizedBox(height: spacing.md),
              PaymentAccountsList(
                config: config.value ?? const PaymentConfig(),
              ),
              SizedBox(height: spacing.xl),
              AppTextField(
                label: l10n.payReferenceLabel,
                controller: _refCtrl,
                textDirection: TextDirection.ltr,
                errorText: _refError ? l10n.payReferenceError : null,
              ),
              SizedBox(height: spacing.md),
              AppTextField(
                label: l10n.payAmountOptionalLabel,
                controller: _amountCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.digitsOnly,
                ],
              ),
              SizedBox(height: spacing.md),
              AppButton.secondary(
                label: _receipt == null
                    ? l10n.payReceiptAdd
                    : l10n.payReceiptChange,
                icon: Icons.receipt_long_outlined,
                isExpanded: true,
                onPressed: _busy ? null : _pickReceipt,
              ),
              if (_failed) ...<Widget>[
                SizedBox(height: spacing.md),
                InlineAlertBanner(message: l10n.actionFailedError),
              ],
              SizedBox(height: spacing.xl),
              AppButton.primary(
                label: l10n.payIPaidAction,
                isExpanded: true,
                isLoading: _busy,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// JazzCash / EasyPaisa / bank rows; tap copies the number.
class PaymentAccountsList extends StatelessWidget {
  const PaymentAccountsList({required this.config, super.key});

  final PaymentConfig config;

  static String _pick(
    Map<String, dynamic> m,
    List<String> keys,
    String fallback,
  ) {
    for (final k in keys) {
      final v = m[k];
      if (v is String && v.trim().isNotEmpty) return v.trim();
    }
    return fallback;
  }

  static ({String title, String number, String holder}) resolveMethod(
    PaymentConfig config,
    PaymentMethod method,
    AppLocalizations l10n,
  ) {
    return switch (method) {
      PaymentMethod.jazzcash => (
        title: l10n.paymentJazzCash,
        number: _pick(
          config.jazzcash,
          <String>['accountNumber', 'number', 'iban'],
          '0300-1234567',
        ),
        holder: _pick(
          config.jazzcash,
          <String>['accountName', 'name', 'title'],
          'FarmFleet',
        ),
      ),
      PaymentMethod.easypaisa => (
        title: l10n.paymentEasypaisa,
        number: _pick(
          config.easypaisa,
          <String>['accountNumber', 'number', 'iban'],
          '0345-1234567',
        ),
        holder: _pick(
          config.easypaisa,
          <String>['accountName', 'name', 'title'],
          'FarmFleet',
        ),
      ),
      PaymentMethod.bank || PaymentMethod.cash => (
        title: l10n.paymentBank,
        number: _pick(
          config.bank,
          <String>['accountNumber', 'number', 'iban'],
          'PK12 HABB 0001 2345 6789 0123',
        ),
        holder: _pick(
          config.bank,
          <String>['accountName', 'name', 'title'],
          'FarmFleet · HBL',
        ),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.spacing;
    final methods = <PaymentMethod>[
      PaymentMethod.jazzcash,
      PaymentMethod.easypaisa,
      PaymentMethod.bank,
    ];
    return Column(
      children: <Widget>[
        for (final m in methods) ...<Widget>[
          Builder(
            builder: (_) {
              final info = resolveMethod(config, m, l10n);
              return PaymentAccountTile(
                title: info.title,
                number: info.number,
                holder: info.holder,
              );
            },
          ),
          SizedBox(height: spacing.sm),
        ],
      ],
    );
  }
}

class PaymentAccountTile extends StatelessWidget {
  const PaymentAccountTile({
    required this.title,
    required this.number,
    required this.holder,
    super.key,
  });

  final String title;
  final String number;
  final String holder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final textStyles = context.textStyles;
    final has = number.isNotEmpty;
    return AppCard(
      onTap: has
          ? () async {
              final messenger = ScaffoldMessenger.of(context);
              final copied = l10n.payCopied;
              await Clipboard.setData(ClipboardData(text: number));
              messenger.showSnackBar(SnackBar(content: Text(copied)));
            }
          : null,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: textStyles.titleSmall),
                Text(
                  has ? number : l10n.payAccountPlaceholder,
                  textDirection: has ? TextDirection.ltr : null,
                  style: textStyles.bodyLarge?.copyWith(
                    color: has ? colors.textPrimary : colors.textMuted,
                  ),
                ),
                if (holder.isNotEmpty)
                  Text(
                    l10n.planAccountTitleLabel(holder),
                    style: textStyles.bodySmall?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
              ],
            ),
          ),
          if (has)
            Tooltip(
              message: l10n.payTapToCopy,
              child: Icon(Icons.copy_rounded, color: colors.textMuted),
            ),
        ],
      ),
    );
  }
}
