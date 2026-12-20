import 'package:farmfleet/core/config/cities.dart';
import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/core/services/image_service.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  String _selectedCity = supportedCities.first.nameEn;
  String _photoUrl = '';
  bool _initialized = false;
  bool _uploadingAvatar = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadInitial();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadInitial() async {
    final user = ref.read(currentUserDocProvider).value;
    if (user == null) return;
    _nameCtrl.text = user.name;
    _photoUrl = user.photoUrl;
    final matchedCity = findSupportedCity(user.city);
    _selectedCity = matchedCity?.nameEn ?? supportedCities.first.nameEn;

    final contact = await ref
        .read(authRepositoryProvider)
        .getPrivateContact(user.uid);
    if (!mounted) return;
    setState(() {
      _phoneCtrl.text = contact?.phone ?? '';
      _emailCtrl.text = contact?.email ?? '';
      _initialized = true;
    });
  }

  Future<void> _pickAndUploadAvatar() async {
    if (_uploadingAvatar) return;
    final l10n = AppLocalizations.of(context);
    final source = await showModalBottomSheet<AppImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: Text(l10n.photoSourceCamera),
              onTap: () => Navigator.of(ctx).pop(AppImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.photoSourceGallery),
              onTap: () => Navigator.of(ctx).pop(AppImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;

    setState(() => _uploadingAvatar = true);
    try {
      final imageService = ref.read(imageServiceProvider);
      final file = await imageService.pickAndCompress(source);
      if (file == null) return;
      final url = await imageService.uploadToCloudinary(
        file,
        folder: 'farmfleet/avatars',
      );
      if (!mounted) return;
      setState(() => _photoUrl = url);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ImageService.localizeError(e, l10n))),
        );
      }
    } finally {
      if (mounted) setState(() => _uploadingAvatar = false);
    }
  }

  Future<void> _save() async {
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null || _saving) return;
    final l10n = AppLocalizations.of(context);
    final name = _nameCtrl.text.trim();
    if (name.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.profileNameError)),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final repo = ref.read(authRepositoryProvider);
      await repo.updateProfile(
        uid: uid,
        name: name,
        city: _selectedCity,
        photoUrl: _photoUrl,
      );
      await repo.updatePrivateContact(
        uid: uid,
        phone: _phoneCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.profileUpdatedMessage)),
      );
      Navigator.of(context).pop();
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider);
    final spacing = context.spacing;
    final sizes = context.sizes;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsEditProfile)),
      body: !_initialized
          ? Padding(
              padding: EdgeInsetsDirectional.all(spacing.lg),
              child: const SkeletonLoader(itemCount: 2),
            )
          : ListView(
              padding: EdgeInsetsDirectional.all(spacing.lg),
              children: <Widget>[
                Center(
                  child: Column(
                    children: <Widget>[
                      AppAvatar(
                        name: _nameCtrl.text,
                        imageUrl: _photoUrl,
                        size: sizes.avatarLg,
                      ),
                      SizedBox(height: spacing.sm),
                      AppButton.secondary(
                        label: l10n.changePhotoAction,
                        icon: Icons.camera_alt_outlined,
                        isLoading: _uploadingAvatar,
                        onPressed: _pickAndUploadAvatar,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: spacing.xl),
                AppTextField(
                  controller: _nameCtrl,
                  label: l10n.fullNameLabel,
                ),
                SizedBox(height: spacing.md),
                DropdownButtonFormField<String>(
                  initialValue: _selectedCity,
                  decoration: InputDecoration(labelText: l10n.cityLabel),
                  items: supportedCities
                      .map(
                        (c) => DropdownMenuItem<String>(
                          value: c.nameEn,
                          child: Text(c.localizedName(locale)),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedCity = v);
                  },
                ),
                SizedBox(height: spacing.md),
                AppTextField(
                  controller: _phoneCtrl,
                  label: l10n.phoneLabel,
                  keyboardType: TextInputType.phone,
                ),
                SizedBox(height: spacing.md),
                AppTextField(
                  controller: _emailCtrl,
                  label: l10n.emailLabel,
                  keyboardType: TextInputType.emailAddress,
                ),
                SizedBox(height: spacing.xl),
                AppButton.primary(
                  label: l10n.save,
                  isExpanded: true,
                  isLoading: _saving,
                  onPressed: _save,
                ),
              ],
            ),
    );
  }
}
