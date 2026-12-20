import 'dart:typed_data';

import 'package:farmfleet/core/config/cities.dart';
import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/core/services/image_service.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/features/auth/presentation/widgets/inline_alert_banner.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({
    required this.renterHomeRoute,
    super.key,
  });

  final String renterHomeRoute;

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final TextEditingController _nameController = TextEditingController();

  String? _selectedCityEn;
  Uint8List? _pickedPhotoBytes;
  bool _initializedFromUser = false;
  bool _isSaving = false;

  String? _nameError;
  String? _cityError;
  String? _bannerError;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _syncInitialUserValues() {
    if (_initializedFromUser) return;
    final appUser = ref.read(currentUserDocProvider).value;
    if (appUser == null) return;

    _initializedFromUser = true;
    if (_nameController.text.trim().isEmpty && appUser.name.trim().isNotEmpty) {
      _nameController.text = appUser.name.trim();
    }
    if (_selectedCityEn == null && appUser.city.trim().isNotEmpty) {
      final match = findSupportedCity(appUser.city);
      if (match != null) {
        _selectedCityEn = match.nameEn;
      }
    }
  }

  Future<void> _pickPhoto() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _bannerError = null;
    });
    try {
      final file = await ref
          .read(imageServiceProvider)
          .pickAndCompress(AppImageSource.gallery);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (mounted) {
        setState(() {
          _pickedPhotoBytes = bytes;
        });
      }
    } on ImageServiceException catch (e) {
      if (mounted) {
        setState(() {
          _bannerError = e.localize(l10n);
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _bannerError = l10n.photoPickError;
        });
      }
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final l10n = AppLocalizations.of(context);
    final trimmedName = _nameController.text.trim();
    final selectedCity = _selectedCityEn;

    final nameErr = trimmedName.isEmpty ? l10n.fullNameError : null;
    final cityErr = (selectedCity == null || selectedCity.isEmpty)
        ? l10n.cityError
        : null;

    setState(() {
      _nameError = nameErr;
      _cityError = cityErr;
      _bannerError = null;
    });

    if (nameErr != null || cityErr != null) {
      return;
    }

    final firebaseUser = ref.read(authStateProvider).value;
    final appUser = ref.read(currentUserDocProvider).value;
    final uid = firebaseUser?.uid ?? appUser?.uid;
    if (uid == null) {
      setState(() {
        _bannerError = l10n.profileSaveError;
      });
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await ref
          .read(authRepositoryProvider)
          .updateProfileSetup(
            uid: uid,
            name: trimmedName,
            city: selectedCity!,
          );
      if (mounted) {
        context.go(widget.renterHomeRoute);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _bannerError = l10n.profileSaveError;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;
    final l10n = AppLocalizations.of(context);
    final locale = ref.watch(localeProvider);
    final userDocAsync = ref.watch(currentUserDocProvider);

    _syncInitialUserValues();

    final hasCityError = _cityError != null && _cityError!.trim().isNotEmpty;
    final previewDiameter = sizes.avatarLg + spacing.lg;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profileSetupTitle),
        actions: <Widget>[
          Padding(
            padding: EdgeInsetsDirectional.only(end: spacing.sm),
            child: AppButton.text(
              label: l10n.logoutAction,
              icon: Icons.logout_rounded,
              onPressed: _isSaving
                  ? null
                  : () {
                      ref.read(authRepositoryProvider).signOut();
                    },
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsetsDirectional.all(spacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const OfflineBanner(),
              SizedBox(height: spacing.sm),
              Text(
                l10n.profileSetupSubtitle,
                style: textStyles.bodyMedium?.copyWith(
                  color: colors.textMuted,
                ),
              ),
              SizedBox(height: spacing.xl),
              if (_bannerError != null) ...<Widget>[
                InlineAlertBanner(
                  message: _bannerError!,
                  tone: InlineAlertTone.error,
                ),
                SizedBox(height: spacing.lg),
              ],
              AppCard(
                padding: EdgeInsetsDirectional.all(spacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        if (_pickedPhotoBytes != null)
                          DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: colors.border,
                                width: sizes.borderWidth,
                              ),
                            ),
                            child: SizedBox(
                              width: previewDiameter,
                              height: previewDiameter,
                              child: ClipOval(
                                child: Image.memory(
                                  _pickedPhotoBytes!,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          )
                        else
                          AppAvatar(
                            name: _nameController.text,
                            imageUrl: userDocAsync.value?.photoUrl,
                            size: previewDiameter,
                          ),
                        SizedBox(width: spacing.lg),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                l10n.profilePhotoOptional,
                                style: textStyles.titleSmall,
                              ),
                              SizedBox(height: spacing.sm),
                              AppButton.secondary(
                                label: _pickedPhotoBytes != null
                                    ? l10n.changePhotoAction
                                    : l10n.addPhotoAction,
                                icon: Icons.photo_camera_outlined,
                                onPressed: _isSaving ? null : _pickPhoto,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (_pickedPhotoBytes != null) ...<Widget>[
                      SizedBox(height: spacing.md),
                      Text(
                        l10n.photoUploadLaterNote,
                        style: textStyles.bodySmall?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(height: spacing.xl),
              AppTextField(
                label: l10n.fullNameLabel,
                controller: _nameController,
                hintText: l10n.fullNameHint,
                errorText: _nameError,
                prefixIcon: Icons.person_outline_rounded,
                textInputAction: TextInputAction.next,
                enabled: !_isSaving,
                onChanged: (_) {
                  setState(() {
                    _nameError = null;
                  });
                },
              ),
              SizedBox(height: spacing.lg),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  l10n.cityLabel,
                  style: textStyles.titleSmall?.copyWith(
                    color: _isSaving ? colors.textMuted : colors.textPrimary,
                  ),
                ),
              ),
              SizedBox(height: spacing.sm),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: _isSaving ? colors.disabledBackground : colors.surface,
                  borderRadius: sizes.cardBorderRadius,
                  border: Border.all(
                    color: hasCityError ? colors.error : colors.border,
                    width: sizes.borderWidth,
                  ),
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: sizes.primaryButtonHeight,
                  ),
                  child: Padding(
                    padding: EdgeInsetsDirectional.symmetric(
                      horizontal: spacing.lg,
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedCityEn,
                        isExpanded: true,
                        dropdownColor: colors.surface,
                        borderRadius: sizes.cardBorderRadius,
                        icon: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: sizes.iconLg,
                          color: colors.textMuted,
                        ),
                        hint: Row(
                          children: <Widget>[
                            Icon(
                              Icons.location_on_outlined,
                              size: sizes.iconMd,
                              color: hasCityError
                                  ? colors.error
                                  : colors.textMuted,
                            ),
                            SizedBox(width: spacing.md),
                            Expanded(
                              child: Text(
                                l10n.cityHint,
                                overflow: TextOverflow.ellipsis,
                                style: textStyles.bodyMedium?.copyWith(
                                  color: colors.textMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                        onChanged: _isSaving
                            ? null
                            : (value) {
                                setState(() {
                                  _selectedCityEn = value;
                                  _cityError = null;
                                });
                              },
                        items: supportedCities
                            .map((city) {
                              return DropdownMenuItem<String>(
                                value: city.nameEn,
                                child: Text(
                                  city.localizedName(locale),
                                  style: textStyles.bodyMedium,
                                ),
                              );
                            })
                            .toList(growable: false),
                      ),
                    ),
                  ),
                ),
              ),
              if (hasCityError) ...<Widget>[
                SizedBox(height: spacing.xs),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Icon(
                      Icons.error_outline_rounded,
                      size: sizes.iconSm,
                      color: colors.error,
                    ),
                    SizedBox(width: spacing.xs),
                    Expanded(
                      child: Text(
                        _cityError!,
                        style: textStyles.bodySmall?.copyWith(
                          color: colors.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              SizedBox(height: spacing.xxl),
              AppButton.primary(
                label: l10n.continueAction,
                isExpanded: true,
                isLoading: _isSaving,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
