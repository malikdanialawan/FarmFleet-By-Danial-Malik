import 'package:farmfleet/core/data/data_providers.dart';
import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/features/auth/presentation/widgets/inline_alert_banner.dart';
import 'package:farmfleet/features/settings/presentation/settings_providers.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.spacing;
    final textStyles = context.textStyles;

    final faqs = <({String q, String a})>[
      (q: l10n.faqQ1, a: l10n.faqA1),
      (q: l10n.faqQ2, a: l10n.faqA2),
      (q: l10n.faqQ3, a: l10n.faqA3),
      (q: l10n.faqQ4, a: l10n.faqA4),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.helpCenterTitle)),
      body: ListView(
        padding: EdgeInsetsDirectional.all(spacing.lg),
        children: <Widget>[
          PhotoBannerStrip(
            assetPath: 'assets/images/hero_sowing.jpg',
            title: l10n.helpCenterTitle,
          ),
          SizedBox(height: spacing.lg),
          SectionHeader(title: l10n.helpHowItWorksTitle),
          SizedBox(height: spacing.sm),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(l10n.helpStep1, style: textStyles.bodyMedium),
                SizedBox(height: spacing.xs),
                Text(l10n.helpStep2, style: textStyles.bodyMedium),
                SizedBox(height: spacing.xs),
                Text(l10n.helpStep3, style: textStyles.bodyMedium),
                SizedBox(height: spacing.xs),
                Text(l10n.helpStep4, style: textStyles.bodyMedium),
              ],
            ),
          ),
          SizedBox(height: spacing.lg),

          SectionHeader(title: l10n.helpFaqTitle),
          SizedBox(height: spacing.sm),
          AppCard(
            padding: EdgeInsetsDirectional.zero,
            child: Column(
              children: <Widget>[
                for (final f in faqs)
                  ExpansionTile(
                    title: Text(f.q, style: textStyles.titleSmall),
                    childrenPadding: EdgeInsetsDirectional.fromSTEB(
                      spacing.lg,
                      0,
                      spacing.lg,
                      spacing.md,
                    ),
                    children: <Widget>[
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(f.a, style: textStyles.bodyMedium),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          SizedBox(height: spacing.lg),

          SectionHeader(title: l10n.helpSafetyTitle),
          SizedBox(height: spacing.sm),
          AppCard(
            child: Text(l10n.helpSafetyBody, style: textStyles.bodyMedium),
          ),
          SizedBox(height: spacing.lg),

          SectionHeader(title: l10n.helpDisputePolicyTitle),
          SizedBox(height: spacing.sm),
          AppCard(
            child: Text(
              l10n.helpDisputePolicyBody,
              style: textStyles.bodyMedium,
            ),
          ),
          SizedBox(height: spacing.lg),

          SectionHeader(title: l10n.helpPlansWorkTitle),
          SizedBox(height: spacing.sm),
          AppCard(
            child: Text(l10n.helpPlansWorkBody, style: textStyles.bodyMedium),
          ),
        ],
      ),
    );
  }
}

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final spacing = context.spacing;
    final textStyles = context.textStyles;
    final pkgAsync = ref.watch(packageInfoProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.aboutTitle)),
      body: ListView(
        padding: EdgeInsetsDirectional.all(spacing.lg),
        children: <Widget>[
          PhotoBannerStrip(
            assetPath: 'assets/images/welcome_3.jpg',
            title: l10n.aboutTitle,
          ),
          SizedBox(height: spacing.lg),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(l10n.appName, style: textStyles.headlineSmall),
                SizedBox(height: spacing.xs),
                pkgAsync.when(
                  loading: () => const SizedBox.shrink(),
                  error: (_, _) => const SizedBox.shrink(),
                  data: (info) => Text(
                    l10n.aboutVersionBuild(info.version, info.buildNumber),
                    style: textStyles.bodyMedium?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                ),
                SizedBox(height: spacing.md),
                Text(l10n.aboutDescription, style: textStyles.bodyMedium),
              ],
            ),
          ),
          SizedBox(height: spacing.lg),
          SectionHeader(title: l10n.aboutCreditsTitle),
          SizedBox(height: spacing.sm),
          AppCard(
            child: Text(l10n.aboutCreditsBody, style: textStyles.bodyMedium),
          ),
        ],
      ),
    );
  }
}

enum LegalDocType { privacy, terms }

class LegalDocumentScreen extends ConsumerWidget {
  const LegalDocumentScreen({required this.docType, super.key});

  final LegalDocType docType;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider);
    final spacing = context.spacing;
    final textStyles = context.textStyles;

    final lang = locale.languageCode == 'ur' ? 'ur' : 'en';
    final name = docType == LegalDocType.privacy ? 'privacy' : 'terms';
    final assetPath = 'assets/legal/${name}_$lang.txt';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          docType == LegalDocType.privacy
              ? l10n.privacyPolicyTitle
              : l10n.termsTitle,
        ),
      ),
      body: FutureBuilder<String>(
        future: rootBundle.loadString(assetPath),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Padding(
              padding: EdgeInsetsDirectional.all(spacing.lg),
              child: const SkeletonLoader(itemCount: 3),
            );
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return ErrorState(
              message: l10n.actionFailedError,
              onRetry: () => ref.invalidate(localeProvider),
            );
          }
          return ListView(
            padding: EdgeInsetsDirectional.all(spacing.lg),
            children: <Widget>[
              InlineAlertBanner(
                message: l10n.legalPlaceholderNotice,
                tone: InlineAlertTone.info,
              ),
              SizedBox(height: spacing.lg),
              AppCard(
                child: Text(
                  snapshot.data!,
                  style: textStyles.bodyMedium,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class FeedbackScreen extends ConsumerStatefulWidget {
  const FeedbackScreen({super.key});

  @override
  ConsumerState<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends ConsumerState<FeedbackScreen> {
  final TextEditingController _msgCtrl = TextEditingController();
  String _category = 'general';
  bool _submitting = false;

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null || _submitting) return;
    final l10n = AppLocalizations.of(context);
    final msg = _msgCtrl.text.trim();
    if (msg.isEmpty) return;

    setState(() => _submitting = true);
    try {
      await ref.read(feedbackRepositoryProvider).submit(
        userId: uid,
        category: _category,
        message: msg,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.feedbackSentMessage)),
      );
      Navigator.of(context).pop();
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

    return Scaffold(
      appBar: AppBar(title: Text(l10n.feedbackTitle)),
      body: ListView(
        padding: EdgeInsetsDirectional.all(spacing.lg),
        children: <Widget>[
          DropdownButtonFormField<String>(
            initialValue: _category,
            decoration: InputDecoration(labelText: l10n.feedbackCategoryLabel),
            items: <DropdownMenuItem<String>>[
              DropdownMenuItem<String>(
                value: 'general',
                child: Text(l10n.feedbackCatGeneral),
              ),
              DropdownMenuItem<String>(
                value: 'bug',
                child: Text(l10n.feedbackCatBug),
              ),
              DropdownMenuItem<String>(
                value: 'feature',
                child: Text(l10n.feedbackCatFeature),
              ),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _category = v);
            },
          ),
          SizedBox(height: spacing.md),
          AppTextField(
            controller: _msgCtrl,
            label: l10n.feedbackMessageLabel,
            maxLines: 5,
          ),
          SizedBox(height: spacing.lg),
          AppButton.primary(
            label: l10n.feedbackSubmitAction,
            isExpanded: true,
            isLoading: _submitting,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}
