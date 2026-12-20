import 'package:farmfleet/core/data/data_providers.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> showDisputeFormSheet({
  required BuildContext context,
  required String bookingId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _DisputeFormSheet(bookingId: bookingId),
  );
}

class _DisputeFormSheet extends ConsumerStatefulWidget {
  const _DisputeFormSheet({required this.bookingId});

  final String bookingId;

  @override
  ConsumerState<_DisputeFormSheet> createState() => _DisputeFormSheetState();
}

class _DisputeFormSheetState extends ConsumerState<_DisputeFormSheet> {
  final TextEditingController _descCtrl = TextEditingController();
  String? _selectedReason;
  bool _submitting = false;

  @override
  void dispose() {
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final uid = ref.read(authStateProvider).value?.uid;
    final reason = _selectedReason;
    if (uid == null || reason == null || _submitting) return;
    final l10n = AppLocalizations.of(context);

    setState(() => _submitting = true);
    try {
      await ref.read(disputeRepositoryProvider).create(
        bookingId: widget.bookingId,
        raisedBy: uid,
        reason: reason,
        description: _descCtrl.text.trim(),
      );
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.disputeSubmittedMessage)),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.actionFailedError)),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.spacing;
    final textStyles = context.textStyles;

    final reasons = <String>[
      l10n.disputeReasonNoShow,
      l10n.disputeReasonDamage,
      l10n.disputeReasonPayment,
      l10n.disputeReasonNotAsDescribed,
      l10n.disputeReasonOther,
    ];
    _selectedReason ??= reasons.first;

    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        spacing.lg,
        spacing.lg,
        spacing.lg,
        MediaQuery.of(context).viewInsets.bottom + spacing.lg,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(l10n.disputeFormTitle, style: textStyles.titleLarge),
            SizedBox(height: spacing.xs),
            Text(
              l10n.disputeFormSubtitle,
              style: textStyles.bodyMedium?.copyWith(
                color: context.colors.textMuted,
              ),
            ),
            SizedBox(height: spacing.md),
            DropdownButtonFormField<String>(
              initialValue: _selectedReason,
              decoration: InputDecoration(
                labelText: l10n.disputeReasonLabel,
              ),
              items: reasons
                  .map(
                    (r) => DropdownMenuItem<String>(value: r, child: Text(r)),
                  )
                  .toList(growable: false),
              onChanged: (v) {
                if (v != null) setState(() => _selectedReason = v);
              },
            ),
            SizedBox(height: spacing.md),
            AppTextField(
              controller: _descCtrl,
              label: l10n.disputeDescriptionLabel,
              maxLines: 4,
            ),
            SizedBox(height: spacing.lg),
            AppButton.primary(
              label: l10n.disputeSubmitAction,
              isExpanded: true,
              isLoading: _submitting,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
