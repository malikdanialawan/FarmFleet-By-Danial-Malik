import 'package:farmfleet/core/data/data_providers.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/admin/presentation/admin_guard.dart';
import 'package:farmfleet/features/settings/domain/config_models.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AdminConfigScreen extends ConsumerStatefulWidget {
  const AdminConfigScreen({super.key});

  @override
  ConsumerState<AdminConfigScreen> createState() => _AdminConfigScreenState();
}

class _AdminConfigScreenState extends ConsumerState<AdminConfigScreen> {
  bool _loading = true;
  bool _saving = false;
  Object? _error;

  // App config
  bool _approvalMode = false;
  final TextEditingController _minVersionCtrl = TextEditingController();
  final TextEditingController _latestVersionCtrl = TextEditingController();

  // Payment config
  final TextEditingController _jcNumberCtrl = TextEditingController();
  final TextEditingController _jcTitleCtrl = TextEditingController();
  final TextEditingController _epNumberCtrl = TextEditingController();
  final TextEditingController _epTitleCtrl = TextEditingController();
  final TextEditingController _bankNameCtrl = TextEditingController();
  final TextEditingController _bankAccountCtrl = TextEditingController();
  final TextEditingController _invoiceFooterCtrl = TextEditingController();

  // Categories & Seasons
  List<CategoryConfigItem> _categories = <CategoryConfigItem>[];
  List<SeasonConfig> _seasons = <SeasonConfig>[];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _minVersionCtrl.dispose();
    _latestVersionCtrl.dispose();
    _jcNumberCtrl.dispose();
    _jcTitleCtrl.dispose();
    _epNumberCtrl.dispose();
    _epTitleCtrl.dispose();
    _bankNameCtrl.dispose();
    _bankAccountCtrl.dispose();
    _invoiceFooterCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final repo = ref.read(configRepositoryProvider);
      final results = await Future.wait<Object>(<Future<Object>>[
        repo.getAppConfig(),
        repo.getPaymentConfig(),
        repo.getCategoriesConfig(),
        repo.getSeasonsConfig(),
      ]);
      if (!mounted) return;
      final app = results[0] as AppConfigDoc;
      final payment = results[1] as PaymentConfig;
      final cats = results[2] as CategoriesConfig;
      final seasons = results[3] as SeasonsConfig;

      setState(() {
        _approvalMode = app.approvalMode;
        _minVersionCtrl.text = app.minVersion;
        _latestVersionCtrl.text = app.latestVersion;

        _jcNumberCtrl.text = '${payment.jazzcash['accountNumber'] ?? ''}';
        _jcTitleCtrl.text = '${payment.jazzcash['accountTitle'] ?? ''}';
        _epNumberCtrl.text = '${payment.easypaisa['accountNumber'] ?? ''}';
        _epTitleCtrl.text = '${payment.easypaisa['accountTitle'] ?? ''}';
        _bankNameCtrl.text = '${payment.bank['bankName'] ?? ''}';
        _bankAccountCtrl.text = '${payment.bank['accountNumber'] ?? ''}';
        _invoiceFooterCtrl.text = payment.invoiceFooter;

        _categories = List<CategoryConfigItem>.from(cats.items);
        _seasons = List<SeasonConfig>.from(seasons.seasons);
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

  Future<void> _saveAll() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _saving = true);
    try {
      final repo = ref.read(configRepositoryProvider);
      await Future.wait<void>(<Future<void>>[
        repo.setAppConfig(
          AppConfigDoc(
            approvalMode: _approvalMode,
            minVersion: _minVersionCtrl.text.trim().isEmpty
                ? '1.0.0'
                : _minVersionCtrl.text.trim(),
            latestVersion: _latestVersionCtrl.text.trim().isEmpty
                ? '1.0.0'
                : _latestVersionCtrl.text.trim(),
          ),
        ),
        repo.setPaymentConfig(
          PaymentConfig(
            jazzcash: <String, dynamic>{
              'accountNumber': _jcNumberCtrl.text.trim(),
              'accountTitle': _jcTitleCtrl.text.trim(),
            },
            easypaisa: <String, dynamic>{
              'accountNumber': _epNumberCtrl.text.trim(),
              'accountTitle': _epTitleCtrl.text.trim(),
            },
            bank: <String, dynamic>{
              'bankName': _bankNameCtrl.text.trim(),
              'accountNumber': _bankAccountCtrl.text.trim(),
            },
            invoiceFooter: _invoiceFooterCtrl.text.trim(),
          ),
        ),
        repo.setCategoriesConfig(CategoriesConfig(items: _categories)),
        repo.setSeasonsConfig(SeasonsConfig(seasons: _seasons)),
      ]);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.adminSavedMessage)),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.actionFailedError)),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _addCategoryDialog() async {
    final l10n = AppLocalizations.of(context);
    final idCtrl = TextEditingController();
    final enCtrl = TextEditingController();
    final urCtrl = TextEditingController();
    final added = await showDialog<CategoryConfigItem>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.adminAddCategoryAction),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AppTextField(controller: idCtrl, label: 'ID'),
            SizedBox(height: context.spacing.sm),
            AppTextField(controller: enCtrl, label: 'English'),
            SizedBox(height: context.spacing.sm),
            AppTextField(controller: urCtrl, label: 'Urdu'),
          ],
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              final id = idCtrl.text.trim();
              if (id.isEmpty) return;
              Navigator.of(ctx).pop(
                CategoryConfigItem(
                  id: id,
                  nameEn: enCtrl.text.trim().isEmpty ? id : enCtrl.text.trim(),
                  nameUr: urCtrl.text.trim().isEmpty ? id : urCtrl.text.trim(),
                ),
              );
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    idCtrl.dispose();
    enCtrl.dispose();
    urCtrl.dispose();
    if (added != null) {
      setState(() => _categories.add(added));
    }
  }

  Future<void> _addSeasonDialog() async {
    final l10n = AppLocalizations.of(context);
    final nameCtrl = TextEditingController();
    final startCtrl = TextEditingController(text: '1');
    final endCtrl = TextEditingController(text: '3');
    final catsCtrl = TextEditingController();
    final added = await showDialog<SeasonConfig>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.adminAddSeasonAction),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AppTextField(controller: nameCtrl, label: 'Name'),
              SizedBox(height: context.spacing.sm),
              AppTextField(
                controller: startCtrl,
                label: 'Start month (1-12)',
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: context.spacing.sm),
              AppTextField(
                controller: endCtrl,
                label: 'End month (1-12)',
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: context.spacing.sm),
              AppTextField(
                controller: catsCtrl,
                label: 'Categories (comma separated)',
              ),
            ],
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () {
              final name = nameCtrl.text.trim();
              if (name.isEmpty) return;
              final start = (int.tryParse(startCtrl.text.trim()) ?? 1).clamp(
                1,
                12,
              );
              final end = (int.tryParse(endCtrl.text.trim()) ?? 12).clamp(
                1,
                12,
              );
              final cats = catsCtrl.text
                  .split(',')
                  .map((e) => e.trim())
                  .where((e) => e.isNotEmpty)
                  .toList(growable: false);
              Navigator.of(ctx).pop(
                SeasonConfig(
                  name: name,
                  startMonth: start,
                  endMonth: end,
                  categories: cats,
                ),
              );
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    nameCtrl.dispose();
    startCtrl.dispose();
    endCtrl.dispose();
    catsCtrl.dispose();
    if (added != null) {
      setState(() => _seasons.add(added));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final spacing = context.spacing;

    return AdminGuard(
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.adminConfig)),
        body: _loading
            ? Padding(
                padding: EdgeInsetsDirectional.all(spacing.lg),
                child: const SkeletonLoader(itemCount: 3),
              )
            : _error != null
            ? ErrorState(message: l10n.actionFailedError, onRetry: _load)
            : ListView(
                padding: EdgeInsetsDirectional.all(spacing.lg),
                children: <Widget>[
                  SectionHeader(title: l10n.adminConfigAppSection),
                  SizedBox(height: spacing.sm),
                  AppCard(
                    child: Column(
                      children: <Widget>[
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.adminApprovalModeLabel),
                          value: _approvalMode,
                          onChanged: (v) => setState(() => _approvalMode = v),
                        ),
                        SizedBox(height: spacing.sm),
                        AppTextField(
                          controller: _minVersionCtrl,
                          label: l10n.adminMinVersionLabel,
                        ),
                        SizedBox(height: spacing.sm),
                        AppTextField(
                          controller: _latestVersionCtrl,
                          label: l10n.adminLatestVersionLabel,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: spacing.lg),
                  SectionHeader(title: l10n.adminConfigPaymentSection),
                  SizedBox(height: spacing.sm),
                  AppCard(
                    child: Column(
                      children: <Widget>[
                        AppTextField(
                          controller: _jcNumberCtrl,
                          label: 'JazzCash Account',
                        ),
                        SizedBox(height: spacing.sm),
                        AppTextField(
                          controller: _jcTitleCtrl,
                          label: 'JazzCash Title',
                        ),
                        SizedBox(height: spacing.sm),
                        AppTextField(
                          controller: _epNumberCtrl,
                          label: 'Easypaisa Account',
                        ),
                        SizedBox(height: spacing.sm),
                        AppTextField(
                          controller: _epTitleCtrl,
                          label: 'Easypaisa Title',
                        ),
                        SizedBox(height: spacing.sm),
                        AppTextField(
                          controller: _bankNameCtrl,
                          label: 'Bank Name',
                        ),
                        SizedBox(height: spacing.sm),
                        AppTextField(
                          controller: _bankAccountCtrl,
                          label: 'Bank Account / IBAN',
                        ),
                        SizedBox(height: spacing.sm),
                        AppTextField(
                          controller: _invoiceFooterCtrl,
                          label: l10n.adminInvoiceFooterLabel,
                          maxLines: 2,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: spacing.lg),
                  SectionHeader(
                    title: l10n.adminConfigCategoriesSection,
                    actionLabel: l10n.adminAddCategoryAction,
                    onAction: _addCategoryDialog,
                  ),
                  SizedBox(height: spacing.sm),
                  AppCard(
                    child: Column(
                      children: <Widget>[
                        if (_categories.isEmpty)
                          Text(l10n.adminNoResults)
                        else
                          for (var i = 0; i < _categories.length; i++)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                '${_categories[i].nameEn} / ${_categories[i].nameUr}',
                              ),
                              subtitle: Text(_categories[i].id),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline_rounded),
                                onPressed: () =>
                                    setState(() => _categories.removeAt(i)),
                              ),
                            ),
                      ],
                    ),
                  ),
                  SizedBox(height: spacing.lg),
                  SectionHeader(
                    title: l10n.adminConfigSeasonsSection,
                    actionLabel: l10n.adminAddSeasonAction,
                    onAction: _addSeasonDialog,
                  ),
                  SizedBox(height: spacing.sm),
                  AppCard(
                    child: Column(
                      children: <Widget>[
                        if (_seasons.isEmpty)
                          Text(l10n.adminNoResults)
                        else
                          for (var i = 0; i < _seasons.length; i++)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(_seasons[i].name),
                              subtitle: Text(
                                'M${_seasons[i].startMonth}-M${_seasons[i].endMonth} · ${_seasons[i].categories.join(', ')}',
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline_rounded),
                                onPressed: () =>
                                    setState(() => _seasons.removeAt(i)),
                              ),
                            ),
                      ],
                    ),
                  ),
                  SizedBox(height: spacing.xl),
                  AppButton.primary(
                    label: l10n.save,
                    isExpanded: true,
                    isLoading: _saving,
                    onPressed: _saveAll,
                  ),
                ],
              ),
      ),
    );
  }
}
