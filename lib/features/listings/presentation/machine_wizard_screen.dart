import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:farmfleet/core/config/cities.dart';
import 'package:farmfleet/core/data/data_providers.dart';
import 'package:farmfleet/core/l10n/locale_provider.dart';
import 'package:farmfleet/core/services/image_service.dart';
import 'package:farmfleet/core/services/location_service.dart';
import 'package:farmfleet/core/theme/app_tokens.dart';
import 'package:farmfleet/core/utils/app_formatters.dart';
import 'package:farmfleet/core/widgets/widgets.dart';
import 'package:farmfleet/features/ai/data/ai_service.dart';
import 'package:farmfleet/features/auth/domain/app_user.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/features/auth/presentation/widgets/inline_alert_banner.dart';
import 'package:farmfleet/features/listings/data/equipment_repository.dart';
import 'package:farmfleet/features/listings/data/listing_draft_storage.dart';
import 'package:farmfleet/features/listings/domain/equipment.dart';
import 'package:farmfleet/features/listings/domain/equipment_category_helper.dart';
import 'package:farmfleet/features/listings/presentation/owner_machines_controller.dart';
import 'package:farmfleet/features/listings/presentation/widgets/equipment_detail_view.dart';
import 'package:farmfleet/features/listings/presentation/widgets/wizard_photo_grid.dart';
import 'package:farmfleet/features/settings/domain/config_models.dart';
import 'package:farmfleet/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

enum MachineWizardMode {
  create,
  edit,
  duplicate,
}

class MachineWizardArgs {
  const MachineWizardArgs({
    this.mode = MachineWizardMode.create,
    this.equipment,
    this.aiDraft,
  });

  final MachineWizardMode mode;
  final Equipment? equipment;
  final AiListingDraft? aiDraft;
}

class MachineWizardScreen extends ConsumerStatefulWidget {
  const MachineWizardScreen({
    this.mode = MachineWizardMode.create,
    this.editEquipmentId,
    this.initialEquipment,
    this.aiDraft,
    this.plansRoute = '/plans',
    this.fallbackExitRoute = '/owner',
    super.key,
  });

  final MachineWizardMode mode;
  final String? editEquipmentId;
  final Equipment? initialEquipment;
  final AiListingDraft? aiDraft;
  final String plansRoute;
  final String fallbackExitRoute;

  @override
  ConsumerState<MachineWizardScreen> createState() =>
      _MachineWizardScreenState();
}

class _MachineWizardScreenState extends ConsumerState<MachineWizardScreen> {
  static const int _totalSteps = 6;
  static const List<String> _fuelOptions = <String>[
    'diesel',
    'petrol',
    'electric',
    'none',
  ];

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _ratePerDayController = TextEditingController();
  final TextEditingController _ratePerAcreController = TextEditingController();
  final TextEditingController _ratePerHourController = TextEditingController();
  final TextEditingController _operatorFeeController = TextEditingController();
  final TextEditingController _depositController = TextEditingController();
  final TextEditingController _hpController = TextEditingController();
  final TextEditingController _modelYearController = TextEditingController();

  int _currentStep = 0;
  String _selectedCategory = '';
  bool _operatorAvailable = false;
  String? _selectedCityEn;
  double? _lat;
  double? _lng;
  bool _hasCustomGps = false;
  bool _isLocating = false;
  String? _locationBannerMessage;

  final List<WizardPhotoEntry> _photoEntries = <WizardPhotoEntry>[];
  int _photoIdCounter = 0;

  String? _selectedFuel;
  bool _isAvailable = true;
  List<EquipmentDateRange> _blockedRanges = <EquipmentDateRange>[];

  // Edit mode state
  Equipment? _originalEquipment;
  bool _isLoadingEditTarget = false;
  bool _editLoadFailed = false;
  bool _hasLockedRateBooking = false;

  // Draft state
  bool _initializedState = false;
  bool _restoredFromLocalDraft = false;

  // Validation & submission state
  String? _categoryError;
  String? _titleError;
  String? _descriptionError;
  String? _ratePerDayError;
  String? _ratePerAcreError;
  String? _ratePerHourError;
  String? _operatorFeeError;
  String? _depositError;
  String? _cityError;
  String? _photoError;
  String? _hpError;
  String? _modelYearError;
  String? _submitBannerError;
  bool _isSubmittingPublish = false;
  bool _isSubmittingDraft = false;
  bool _isGeneratingDesc = false;

  bool get _isEditMode => widget.mode == MachineWizardMode.edit;
  bool get _isDuplicateMode => widget.mode == MachineWizardMode.duplicate;
  bool get _isCreateMode => widget.mode == MachineWizardMode.create;
  bool get _isBusy => _isSubmittingPublish || _isSubmittingDraft;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeWizardData();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _ratePerDayController.dispose();
    _ratePerAcreController.dispose();
    _ratePerHourController.dispose();
    _operatorFeeController.dispose();
    _depositController.dispose();
    _hpController.dispose();
    _modelYearController.dispose();
    super.dispose();
  }

  Future<void> _initializeWizardData() async {
    if (_initializedState) return;
    _initializedState = true;

    final appUser = ref.read(currentUserDocProvider).value;
    final uid = ref.read(authStateProvider).value?.uid ?? appUser?.uid ?? '';

    if (_isEditMode) {
      if (widget.initialEquipment != null) {
        _applyEquipmentToForm(widget.initialEquipment!, clearPhotos: false);
        _originalEquipment = widget.initialEquipment;
        await _checkLockedRateBooking(uid, widget.initialEquipment!.id);
      } else if (widget.editEquipmentId != null) {
        await _fetchEditTarget(uid, widget.editEquipmentId!);
      }
      return;
    }

    if (_isDuplicateMode && widget.initialEquipment != null) {
      // Requirement 18: prefilled from source with photos cleared and viewCount reset.
      _applyEquipmentToForm(widget.initialEquipment!, clearPhotos: true);
      return;
    }

    // Create mode: apply AI copilot draft if provided.
    final aiDraft = widget.aiDraft;
    if (aiDraft != null) {
      final locale = ref.read(localeProvider);
      if (aiDraft.category.isNotEmpty) {
        _selectedCategory = aiDraft.category;
      }
      if (aiDraft.title.isNotEmpty) {
        _titleController.text = aiDraft.title;
      }
      final desc = aiDraft.descriptionForLocale(locale.languageCode);
      if (desc.isNotEmpty) {
        _descriptionController.text = desc;
      }
      if (aiDraft.ratePerDay != null && aiDraft.ratePerDay! > 0) {
        _ratePerDayController.text = '${aiDraft.ratePerDay}';
      }
      if (aiDraft.hp != null && aiDraft.hp! > 0) {
        _hpController.text = '${aiDraft.hp}';
      }
      if (aiDraft.city.isNotEmpty) {
        final matchedCity = findSupportedCity(aiDraft.city);
        if (matchedCity != null) {
          _selectedCityEn = matchedCity.nameEn;
          _lat = matchedCity.lat;
          _lng = matchedCity.lng;
        }
      }
      setState(() {});
      return;
    }

    // Create mode: check local half-finished draft in shared_preferences.
    final savedDraft = ref.read(listingDraftStorageProvider).load(uid);
    if (savedDraft != null) {
      _applyLocalDraftToForm(savedDraft);
      setState(() {
        _restoredFromLocalDraft = true;
      });
      return;
    }

    // Default city from user profile if available.
    if (appUser != null && appUser.city.trim().isNotEmpty) {
      final matchedCity = findSupportedCity(appUser.city);
      if (matchedCity != null) {
        setState(() {
          _selectedCityEn = matchedCity.nameEn;
          _lat = matchedCity.lat;
          _lng = matchedCity.lng;
        });
      }
    }
  }

  Future<void> _fetchEditTarget(String uid, String equipmentId) async {
    setState(() {
      _isLoadingEditTarget = true;
      _editLoadFailed = false;
    });
    try {
      final fetched = await ref
          .read(equipmentRepositoryProvider)
          .getById(equipmentId);
      if (!mounted) return;
      if (fetched == null) {
        setState(() {
          _isLoadingEditTarget = false;
          _editLoadFailed = true;
        });
        return;
      }
      _originalEquipment = fetched;
      _applyEquipmentToForm(fetched, clearPhotos: false);
      setState(() {
        _isLoadingEditTarget = false;
      });
      await _checkLockedRateBooking(uid, fetched.id);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingEditTarget = false;
        _editLoadFailed = true;
      });
    }
  }

  Future<void> _checkLockedRateBooking(String uid, String equipmentId) async {
    if (uid.isEmpty || equipmentId.isEmpty) return;
    try {
      final locked = await ref
          .read(equipmentRepositoryProvider)
          .hasLockedRateBooking(
            ownerId: uid,
            equipmentId: equipmentId,
          );
      if (mounted && locked) {
        setState(() {
          _hasLockedRateBooking = true;
        });
      }
    } catch (_) {
      // Non-fatal if offline while opening edit mode.
    }
  }

  void _applyEquipmentToForm(Equipment eq, {required bool clearPhotos}) {
    _selectedCategory = eq.category;
    _titleController.text = eq.title;
    _descriptionController.text = eq.description;
    _ratePerDayController.text = eq.ratePerDay > 0 ? '${eq.ratePerDay}' : '';
    _ratePerAcreController.text =
        (eq.ratePerAcre != null && eq.ratePerAcre! > 0)
        ? '${eq.ratePerAcre}'
        : '';
    _ratePerHourController.text =
        (eq.ratePerHour != null && eq.ratePerHour! > 0)
        ? '${eq.ratePerHour}'
        : '';
    _operatorAvailable = eq.operatorAvailable;
    _operatorFeeController.text = eq.operatorAvailable
        ? '${eq.operatorFeePerDay}'
        : '';
    _depositController.text = eq.depositAmount > 0 ? '${eq.depositAmount}' : '';

    final matchedCity = findSupportedCity(eq.city);
    _selectedCityEn =
        matchedCity?.nameEn ?? (eq.city.isNotEmpty ? eq.city : null);
    _lat = eq.lat;
    _lng = eq.lng;
    _hasCustomGps =
        matchedCity == null ||
        (eq.lat - matchedCity.lat).abs() > 0.0005 ||
        (eq.lng - matchedCity.lng).abs() > 0.0005;

    _photoEntries.clear();
    if (!clearPhotos) {
      for (final url in eq.photos) {
        if (url.trim().isNotEmpty) {
          _photoEntries.add(
            WizardPhotoEntry(
              localId: 'existing_${_photoIdCounter++}',
              remoteUrl: url.trim(),
              progress: 1.0,
            ),
          );
        }
      }
    }

    _hpController.text = eq.specs.hp != null ? '${eq.specs.hp}' : '';
    _modelYearController.text = eq.specs.modelYear != null
        ? '${eq.specs.modelYear}'
        : '';
    _selectedFuel = eq.specs.fuel;
    _isAvailable = eq.isAvailable;
    _blockedRanges = List<EquipmentDateRange>.from(eq.blockedRanges);
    setState(() {});
  }

  void _applyLocalDraftToForm(ListingWizardDraft draft) {
    _currentStep = draft.step.clamp(0, _totalSteps - 1);
    _selectedCategory = draft.category;
    _titleController.text = draft.title;
    _descriptionController.text = draft.description;
    _ratePerDayController.text = draft.ratePerDayText;
    _ratePerAcreController.text = draft.ratePerAcreText;
    _ratePerHourController.text = draft.ratePerHourText;
    _operatorAvailable = draft.operatorAvailable;
    _operatorFeeController.text = draft.operatorFeePerDayText;
    _depositController.text = draft.depositAmountText;

    if (draft.city.trim().isNotEmpty) {
      final match = findSupportedCity(draft.city);
      _selectedCityEn = match?.nameEn ?? draft.city;
      _lat = draft.lat ?? match?.lat;
      _lng = draft.lng ?? match?.lng;
    } else {
      _lat = draft.lat;
      _lng = draft.lng;
    }
    _hasCustomGps = draft.hasCustomGps;

    _photoEntries.clear();
    for (final url in draft.uploadedPhotos) {
      _photoEntries.add(
        WizardPhotoEntry(
          localId: 'restored_${_photoIdCounter++}',
          remoteUrl: url,
          progress: 1.0,
        ),
      );
    }

    _hpController.text = draft.hpText;
    _modelYearController.text = draft.modelYearText;
    _selectedFuel = draft.fuel;
    _isAvailable = draft.isAvailable;
    _blockedRanges = List<EquipmentDateRange>.from(draft.blockedRanges);
  }

  ListingWizardDraft _snapshotLocalDraft() {
    final uploadedUrls = _photoEntries
        .where((e) => e.isUploaded)
        .map((e) => e.remoteUrl!)
        .toList(growable: false);
    return ListingWizardDraft(
      step: _currentStep,
      category: _selectedCategory,
      title: _titleController.text,
      description: _descriptionController.text,
      ratePerDayText: _ratePerDayController.text,
      ratePerAcreText: _ratePerAcreController.text,
      ratePerHourText: _ratePerHourController.text,
      operatorAvailable: _operatorAvailable,
      operatorFeePerDayText: _operatorFeeController.text,
      depositAmountText: _depositController.text,
      city: _selectedCityEn ?? '',
      lat: _lat,
      lng: _lng,
      hasCustomGps: _hasCustomGps,
      uploadedPhotos: uploadedUrls,
      hpText: _hpController.text,
      modelYearText: _modelYearController.text,
      fuel: _selectedFuel,
      isAvailable: _isAvailable,
      blockedRanges: _blockedRanges,
    );
  }

  Future<void> _persistLocalDraftIfNeeded() async {
    if (!_isCreateMode) return;
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null || uid.isEmpty) return;
    await ref
        .read(listingDraftStorageProvider)
        .save(uid, _snapshotLocalDraft());
  }

  List<String> get _uploadedPhotoUrls => _photoEntries
      .where((e) => e.isUploaded)
      .map((e) => e.remoteUrl!.trim())
      .where((u) => u.isNotEmpty)
      .toList(growable: false);

  bool get _anyPhotoUploading => _photoEntries.any((e) => e.isUploading);

  void _exitWizard() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(widget.fallbackExitRoute);
    }
  }

  Future<void> _confirmDiscardDraft() async {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: colors.surface,
          title: Text(l10n.discardDraftConfirmTitle),
          content: Text(l10n.discardDraftConfirmMessage),
          actions: <Widget>[
            AppButton.text(
              label: l10n.cancelAction,
              onPressed: () => Navigator.of(dialogContext).pop(false),
            ),
            AppButton.primary(
              label: l10n.discardDraftAction,
              onPressed: () => Navigator.of(dialogContext).pop(true),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      final uid = ref.read(authStateProvider).value?.uid;
      if (uid != null && uid.isNotEmpty) {
        await ref.read(listingDraftStorageProvider).clear(uid);
      }
      if (mounted) {
        _exitWizard();
      }
    }
  }

  bool _validateStep(int step, AppLocalizations l10n, UserPlan effectivePlan) {
    setState(() {
      _submitBannerError = null;
    });

    if (step == 0) {
      final trimmedTitle = _titleController.text.trim();
      final trimmedDesc = _descriptionController.text.trim();
      final catErr = _selectedCategory.trim().isEmpty
          ? l10n.categoryError
          : null;
      final titleErr = (trimmedTitle.length < 2 || trimmedTitle.length > 60)
          ? l10n.machineTitleError
          : null;
      final descErr = trimmedDesc.length > 500
          ? l10n.machineDescriptionError
          : null;

      setState(() {
        _categoryError = catErr;
        _titleError = titleErr;
        _descriptionError = descErr;
      });
      return catErr == null && titleErr == null && descErr == null;
    }

    if (step == 1) {
      final daily = int.tryParse(_ratePerDayController.text.trim());
      final dailyErr = (daily == null || daily < 100 || daily > 500000)
          ? l10n.ratePerDayError
          : null;

      String? acreErr;
      final acreRaw = _ratePerAcreController.text.trim();
      if (acreRaw.isNotEmpty) {
        final acre = int.tryParse(acreRaw);
        if (acre == null || acre < 1 || acre > 500000) {
          acreErr = l10n.optionalRateError;
        }
      }

      String? hourErr;
      final hourRaw = _ratePerHourController.text.trim();
      if (hourRaw.isNotEmpty) {
        final hour = int.tryParse(hourRaw);
        if (hour == null || hour < 1 || hour > 500000) {
          hourErr = l10n.optionalRateError;
        }
      }

      String? opErr;
      if (_operatorAvailable) {
        final opRaw = _operatorFeeController.text.trim();
        final opVal = opRaw.isEmpty ? 0 : int.tryParse(opRaw);
        if (opVal == null || opVal < 0 || opVal > 500000) {
          opErr = l10n.operatorFeeError;
        }
      }

      String? depErr;
      final depRaw = _depositController.text.trim();
      if (depRaw.isNotEmpty) {
        final dep = int.tryParse(depRaw);
        if (dep == null || dep < 0 || dep > 500000) {
          depErr = l10n.operatorFeeError;
        }
      }

      setState(() {
        _ratePerDayError = dailyErr;
        _ratePerAcreError = acreErr;
        _ratePerHourError = hourErr;
        _operatorFeeError = opErr;
        _depositError = depErr;
      });

      return dailyErr == null &&
          acreErr == null &&
          hourErr == null &&
          opErr == null &&
          depErr == null;
    }

    if (step == 2) {
      final cityErr = (_selectedCityEn == null || _selectedCityEn!.isEmpty)
          ? l10n.cityError
          : null;
      if (cityErr == null && (_lat == null || _lng == null)) {
        final cityObj = findSupportedCity(_selectedCityEn!);
        _lat = cityObj?.lat ?? 31.5204;
        _lng = cityObj?.lng ?? 74.3587;
      }
      setState(() {
        _cityError = cityErr;
      });
      return cityErr == null;
    }

    if (step == 3) {
      if (_anyPhotoUploading) {
        return false;
      }
      final maxPhotos = Equipment.photoLimitForPlan(effectivePlan);
      final urls = _uploadedPhotoUrls;
      String? pErr;
      if (_isEditMode &&
          _originalEquipment != null &&
          urls.length > maxPhotos &&
          !listEquals(urls, _originalEquipment!.photos)) {
        pErr = l10n.photoExcessPlanNote(urls.length, maxPhotos);
      }
      setState(() {
        _photoError = pErr;
      });
      return pErr == null;
    }

    if (step == 4) {
      String? hpErr;
      final hpRaw = _hpController.text.trim();
      if (hpRaw.isNotEmpty) {
        final hp = int.tryParse(hpRaw);
        if (hp == null || hp < 1 || hp > 2000) {
          hpErr = l10n.specHpError;
        }
      }

      String? yearErr;
      final maxYear = DateTime.now().year + 1;
      final yearRaw = _modelYearController.text.trim();
      if (yearRaw.isNotEmpty) {
        final year = int.tryParse(yearRaw);
        if (year == null || year < 1960 || year > maxYear) {
          yearErr = l10n.specModelYearError(maxYear);
        }
      }

      setState(() {
        _hpError = hpErr;
        _modelYearError = yearErr;
      });
      return hpErr == null && yearErr == null;
    }

    return true;
  }

  Future<void> _handleNext(AppLocalizations l10n, UserPlan effectivePlan) async {
    FocusScope.of(context).unfocus();
    if (!_validateStep(_currentStep, l10n, effectivePlan)) {
      return;
    }
    if (_currentStep < _totalSteps - 1) {
      setState(() {
        _currentStep += 1;
      });
      await _persistLocalDraftIfNeeded();
    }
  }

  Future<void> _handleBack() async {
    FocusScope.of(context).unfocus();
    if (_currentStep > 0) {
      setState(() {
        _currentStep -= 1;
        _submitBannerError = null;
      });
      await _persistLocalDraftIfNeeded();
      return;
    }
    await _persistLocalDraftIfNeeded();
    if (mounted) {
      _exitWizard();
    }
  }

  Future<void> _handleUseMyLocation() async {
    final l10n = AppLocalizations.of(context);
    final locale = ref.read(localeProvider);
    final selectedCity =
        findSupportedCity(_selectedCityEn ?? '') ?? supportedCities.first;

    setState(() {
      _isLocating = true;
      _locationBannerMessage = null;
      _selectedCityEn ??= selectedCity.nameEn;
      _cityError = null;
    });

    final result = await ref
        .read(locationServiceProvider)
        .resolveCoordinates(fallbackCity: selectedCity);

    if (!mounted) return;
    setState(() {
      _isLocating = false;
      _lat = result.lat;
      _lng = result.lng;
      _hasCustomGps = !result.usedFallback;
      _locationBannerMessage = result.usedFallback
          ? l10n.locationFallbackMessage
          : l10n.gpsCoordinatesActiveNote(
              result.lat.toStringAsFixed(4),
              result.lng.toStringAsFixed(4),
            );
      if (result.usedFallback) {
        _locationBannerMessage =
            '${l10n.locationFallbackMessage} (${selectedCity.localizedName(locale)})';
      }
    });
    await _persistLocalDraftIfNeeded();
  }

  Future<void> _handlePickPhoto(
    AppImageSource source,
    UserPlan effectivePlan,
  ) async {
    final l10n = AppLocalizations.of(context);
    final isOffline = ref.read(isOfflineProvider);
    if (isOffline) {
      setState(() {
        _photoError = l10n.offlinePhotoUploadBlocked;
      });
      return;
    }

    final maxPhotos = Equipment.photoLimitForPlan(effectivePlan);
    if (_photoEntries.length >= maxPhotos) {
      return;
    }

    setState(() {
      _photoError = null;
    });

    File? compressedFile;
    try {
      compressedFile = await ref
          .read(imageServiceProvider)
          .pickAndCompress(source);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _photoError = ImageService.localizeError(e, l10n);
      });
      return;
    }

    if (compressedFile == null || !mounted) {
      return;
    }

    final entryId = 'local_${_photoIdCounter++}';
    setState(() {
      _photoEntries.add(
        WizardPhotoEntry(
          localId: entryId,
          localFile: compressedFile,
          isUploading: true,
          progress: 0.05,
        ),
      );
    });

    await _uploadEntry(entryId, compressedFile);
  }

  Future<void> _uploadEntry(String entryId, File file) async {
    final l10n = AppLocalizations.of(context);
    try {
      final secureUrl = await ref
          .read(imageServiceProvider)
          .uploadToCloudinary(
            file,
            folder: ImageService.equipmentFolder,
            onProgress: (progress) {
              if (!mounted) return;
              final idx = _photoEntries.indexWhere((e) => e.localId == entryId);
              if (idx != -1) {
                setState(() {
                  _photoEntries[idx] = _photoEntries[idx].copyWith(
                    progress: progress,
                  );
                });
              }
            },
          );

      if (!mounted) return;
      final idx = _photoEntries.indexWhere((e) => e.localId == entryId);
      if (idx != -1) {
        setState(() {
          _photoEntries[idx] = _photoEntries[idx].copyWith(
            remoteUrl: secureUrl,
            progress: 1.0,
            isUploading: false,
            clearError: true,
          );
        });
        await _persistLocalDraftIfNeeded();
      }
    } catch (e) {
      if (!mounted) return;
      final localized = ImageService.localizeError(e, l10n);
      final idx = _photoEntries.indexWhere((e) => e.localId == entryId);
      if (idx != -1) {
        setState(() {
          _photoEntries[idx] = _photoEntries[idx].copyWith(
            isUploading: false,
            errorMessage: localized,
          );
        });
      }
    }
  }

  Future<void> _handleRetryPhoto(String entryId) async {
    final l10n = AppLocalizations.of(context);
    if (ref.read(isOfflineProvider)) {
      setState(() {
        _photoError = l10n.offlinePhotoUploadBlocked;
      });
      return;
    }

    final idx = _photoEntries.indexWhere((e) => e.localId == entryId);
    if (idx == -1) return;
    final file = _photoEntries[idx].localFile;
    if (file == null) return;

    setState(() {
      _photoEntries[idx] = _photoEntries[idx].copyWith(
        isUploading: true,
        progress: 0.05,
        clearError: true,
      );
      _photoError = null;
    });

    await _uploadEntry(entryId, file);
  }

  Future<void> _handleRemovePhoto(String entryId) async {
    setState(() {
      _photoEntries.removeWhere((e) => e.localId == entryId);
      _photoError = null;
    });
    await _persistLocalDraftIfNeeded();
  }

  Future<void> _handleReorderPhotos(int oldIndex, int newIndex) async {
    if (oldIndex == newIndex ||
        oldIndex < 0 ||
        oldIndex >= _photoEntries.length ||
        newIndex < 0 ||
        newIndex >= _photoEntries.length) {
      return;
    }
    setState(() {
      final moved = _photoEntries.removeAt(oldIndex);
      _photoEntries.insert(newIndex, moved);
    });
    await _persistLocalDraftIfNeeded();
  }

  Future<void> _handleAddBlockedDateRange() async {
    final colors = context.colors;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: today,
      lastDate: DateTime(today.year + 2, 12, 31),
      builder: (context, child) {
        return Theme(
          data: context.theme.copyWith(
            colorScheme: context.theme.colorScheme.copyWith(
              primary: colors.primary,
              onPrimary: colors.onPrimary,
              surface: colors.surface,
              onSurface: colors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked == null || !mounted) return;
    final start = DateTime(
      picked.start.year,
      picked.start.month,
      picked.start.day,
    );
    final end = DateTime(
      picked.end.year,
      picked.end.month,
      picked.end.day,
    );

    final alreadyExists = _blockedRanges.any(
      (r) => r.start.isAtSameMomentAs(start) && r.end.isAtSameMomentAs(end),
    );
    if (!alreadyExists) {
      setState(() {
        _blockedRanges = <EquipmentDateRange>[
          ..._blockedRanges,
          EquipmentDateRange(start: start, end: end),
        ]..sort((a, b) => a.start.compareTo(b.start));
      });
      await _persistLocalDraftIfNeeded();
    }
  }

  Equipment _buildEquipmentObject({
    required AppUser? appUser,
    required EquipmentStatus desiredStatus,
  }) {
    final uid =
        ref.read(authStateProvider).value?.uid ?? appUser?.uid ?? '';
    final cityObj = findSupportedCity(_selectedCityEn ?? '');
    final resolvedCity =
        cityObj?.nameEn ?? (_selectedCityEn?.trim() ?? '');
    final resolvedLat = _lat ?? cityObj?.lat ?? 31.5204;
    final resolvedLng = _lng ?? cityObj?.lng ?? 74.3587;

    final ratePerDay = int.tryParse(_ratePerDayController.text.trim()) ?? 0;
    final ratePerAcre = int.tryParse(_ratePerAcreController.text.trim());
    final ratePerHour = int.tryParse(_ratePerHourController.text.trim());
    final opFee = _operatorAvailable
        ? (int.tryParse(_operatorFeeController.text.trim()) ?? 0)
        : 0;
    final deposit = int.tryParse(_depositController.text.trim()) ?? 0;

    final hp = int.tryParse(_hpController.text.trim());
    final modelYear = int.tryParse(_modelYearController.text.trim());

    return Equipment(
      id: _isEditMode ? (_originalEquipment?.id ?? '') : '',
      ownerId: uid,
      ownerName: appUser?.name ?? _originalEquipment?.ownerName ?? '',
      title: _titleController.text.trim(),
      category: _selectedCategory.trim(),
      description: _descriptionController.text.trim(),
      ratePerDay: ratePerDay,
      ratePerAcre: (ratePerAcre != null && ratePerAcre > 0)
          ? ratePerAcre
          : null,
      ratePerHour: (ratePerHour != null && ratePerHour > 0)
          ? ratePerHour
          : null,
      operatorAvailable: _operatorAvailable,
      operatorFeePerDay: opFee,
      depositAmount: deposit,
      city: resolvedCity,
      lat: resolvedLat,
      lng: resolvedLng,
      photos: _uploadedPhotoUrls,
      specs: EquipmentSpecs(
        hp: hp,
        modelYear: modelYear,
        fuel: _selectedFuel,
      ),
      isAvailable: _isAvailable,
      status: desiredStatus,
      approved: _originalEquipment?.approved ?? true,
      isFeatured: _originalEquipment?.isFeatured ?? false,
      featuredUntil: _originalEquipment?.featuredUntil,
      viewCount: _isEditMode ? (_originalEquipment?.viewCount ?? 0) : 0,
      blockedRanges: _blockedRanges,
      bookedRanges: _isEditMode
          ? (_originalEquipment?.bookedRanges ?? const <BookedDateRange>[])
          : const <BookedDateRange>[],
    );
  }

  Future<void> _handleSubmit({required bool asDraft}) async {
    final l10n = AppLocalizations.of(context);
    final effectivePlan = ref.read(effectivePlanProvider);
    final appUser = ref.read(currentUserDocProvider).value;
    final isOffline = ref.read(isOfflineProvider);

    for (var s = 0; s < 5; s++) {
      if (!_validateStep(s, l10n, effectivePlan)) {
        setState(() {
          _currentStep = s;
        });
        return;
      }
    }

    // Requirement 10: At least one photo is required to publish.
    if (!asDraft && _uploadedPhotoUrls.isEmpty) {
      setState(() {
        _submitBannerError = l10n.photoRequiredToPublishError;
      });
      return;
    }

    // Requirement 19: Offline allows saving a draft locally, blocks online publish.
    if (isOffline) {
      if (asDraft && !_isEditMode) {
        final uid = ref.read(authStateProvider).value?.uid ?? appUser?.uid ?? '';
        await ref
            .read(listingDraftStorageProvider)
            .save(uid, _snapshotLocalDraft());
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.draftSavedLocallyMessage)),
        );
        _exitWizard();
        return;
      }
      setState(() {
        _submitBannerError = l10n.offline;
      });
      return;
    }

    if (appUser == null) {
      setState(() {
        _submitBannerError = l10n.actionFailedError;
      });
      return;
    }

    setState(() {
      _submitBannerError = null;
      if (asDraft) {
        _isSubmittingDraft = true;
      } else {
        _isSubmittingPublish = true;
      }
    });

    try {
      final repo = ref.read(equipmentRepositoryProvider);

      if (_isEditMode && _originalEquipment != null) {
        final original = _originalEquipment!;
        final wasDraft = original.status == EquipmentStatus.draft;
        final desiredStatus = asDraft
            ? EquipmentStatus.draft
            : (wasDraft ? EquipmentStatus.active : original.status);

        final payload = _buildEquipmentObject(
          appUser: appUser,
          desiredStatus: desiredStatus,
        );

        final saved = await repo.update(
          equipment: payload,
          original: original,
          logPublishAnalytics: !asDraft && wasDraft,
        );

        if (!asDraft && wasDraft) {
          await ref
              .read(authRepositoryProvider)
              .ensureOwnerAccountTypeOnFirstPublish(appUser);
        }

        await ref.read(ownerMachinesProvider.notifier).refresh();
        if (!mounted) return;

        final message = asDraft
            ? l10n.draftSavedSuccessMessage
            : (wasDraft
                  ? (saved.status == EquipmentStatus.pending
                        ? l10n.machinePendingApprovalMessage
                        : l10n.machinePublishedSuccessMessage)
                  : l10n.changesSavedSuccessMessage);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
        _exitWizard();
        return;
      }

      // Create or Duplicate mode:
      final desiredStatus = asDraft
          ? EquipmentStatus.draft
          : EquipmentStatus.active;
      final payload = _buildEquipmentObject(
        appUser: appUser,
        desiredStatus: desiredStatus,
      );

      final created = await repo.create(
        draft: payload,
        owner: appUser,
        logPublishAnalytics: !asDraft,
      );

      if (!asDraft) {
        await ref
            .read(authRepositoryProvider)
            .ensureOwnerAccountTypeOnFirstPublish(appUser);
      }

      if (_isCreateMode) {
        await ref.read(listingDraftStorageProvider).clear(appUser.uid);
      }

      await ref.read(ownerMachinesProvider.notifier).refresh();
      if (!mounted) return;

      final message = asDraft
          ? l10n.draftSavedSuccessMessage
          : (created.status == EquipmentStatus.pending
                ? l10n.machinePendingApprovalMessage
                : l10n.machinePublishedSuccessMessage);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
      _exitWizard();
    } on EquipmentSlotLimitException {
      if (mounted) {
        setState(() {
          _submitBannerError = l10n.planLimitReachedError;
        });
      }
    } on FirebaseException catch (e) {
      if (mounted) {
        setState(() {
          _submitBannerError = e.code == 'permission-denied'
              ? l10n.planLimitReachedError
              : l10n.actionFailedError;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _submitBannerError = l10n.actionFailedError;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmittingPublish = false;
          _isSubmittingDraft = false;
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
    final effectivePlan = ref.watch(effectivePlanProvider);
    final isOffline = ref.watch(isOfflineProvider);
    final appUser = ref.watch(currentUserDocProvider).value;
    final categoriesConfig = ref.watch(categoriesConfigProvider).value;
    final categories = EquipmentCategoryHelper.resolveCategories(
      categoriesConfig,
      l10n,
    );

    final screenTitle = switch (widget.mode) {
      MachineWizardMode.create => l10n.addMachine,
      MachineWizardMode.edit => l10n.editMachineTitle,
      MachineWizardMode.duplicate => l10n.duplicateMachineTitle,
    };

    if (_isLoadingEditTarget) {
      return Scaffold(
        appBar: AppBar(title: Text(screenTitle)),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsetsDirectional.all(spacing.lg),
            child: const SkeletonLoader(itemCount: 2),
          ),
        ),
      );
    }

    if (_editLoadFailed) {
      return Scaffold(
        appBar: AppBar(title: Text(screenTitle)),
        body: SafeArea(
          child: ErrorState(
            message: l10n.errorLoadMachines,
            onRetry: () {
              final uid =
                  ref.read(authStateProvider).value?.uid ?? appUser?.uid ?? '';
              if (widget.editEquipmentId != null) {
                _fetchEditTarget(uid, widget.editEquipmentId!);
              }
            },
          ),
        ),
      );
    }

    final showDiscardAction =
        _isCreateMode && _snapshotLocalDraft().hasMeaningfulContent;

    final (String stepTitle, String stepSubtitle) = switch (_currentStep) {
      0 => (l10n.step1Title, l10n.step1Subtitle),
      1 => (l10n.step2Title, l10n.step2Subtitle),
      2 => (l10n.step3Title, l10n.step3Subtitle),
      3 => (l10n.step4Title, l10n.step4Subtitle),
      4 => (l10n.step5Title, l10n.step5Subtitle),
      _ => (l10n.step6Title, l10n.step6Subtitle),
    };

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_isBusy) {
          _handleBack();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: _isBusy ? null : _handleBack,
            tooltip: l10n.backAction,
          ),
          title: Text(screenTitle),
          actions: <Widget>[
            if (showDiscardAction)
              Padding(
                padding: EdgeInsetsDirectional.only(end: spacing.sm),
                child: AppButton.text(
                  label: l10n.discardDraftAction,
                  onPressed: _isBusy ? null : _confirmDiscardDraft,
                ),
              ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: <Widget>[
              // Stepped progress header
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surface,
                  border: BorderDirectional(
                    bottom: BorderSide(
                      color: colors.border,
                      width: sizes.borderWidth,
                    ),
                  ),
                ),
                child: Align(
                  alignment: AlignmentDirectional.center,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: Padding(
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: spacing.lg,
                        vertical: spacing.md,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  stepTitle,
                                  style: textStyles.headlineSmall,
                                ),
                              ),
                              SizedBox(width: spacing.sm),
                              StatusPill(
                                label: l10n.wizardStepProgress(
                                  _currentStep + 1,
                                  _totalSteps,
                                ),
                                variant: StatusPillVariant.ochre,
                                showDot: false,
                              ),
                            ],
                          ),
                          SizedBox(height: spacing.sm),
                          Row(
                            children: List<Widget>.generate(_totalSteps, (idx) {
                              final isActiveOrDone = idx <= _currentStep;
                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsetsDirectional.only(
                                    end: idx < _totalSteps - 1
                                        ? spacing.xs
                                        : spacing.zero,
                                  ),
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: isActiveOrDone
                                          ? colors.accent
                                          : colors.borderSubtle,
                                      borderRadius: sizes.pillBorderRadius,
                                    ),
                                    child: SizedBox(height: spacing.sm),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Scrollable tablet-safe form body
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsetsDirectional.all(spacing.lg),
                  child: Align(
                    alignment: AlignmentDirectional.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          const OfflineBanner(),
                          if (isOffline) SizedBox(height: spacing.md),

                          if (_restoredFromLocalDraft &&
                              _currentStep == 0) ...<Widget>[
                            InlineAlertBanner(
                              message: l10n.draftRestoredBanner,
                              tone: InlineAlertTone.info,
                            ),
                            SizedBox(height: spacing.md),
                          ],

                          if (_hasLockedRateBooking &&
                              (_currentStep == 1 ||
                                  _currentStep == 5)) ...<Widget>[
                            InlineAlertBanner(
                              message: l10n.editActiveBookingRateLockedNote,
                              tone: InlineAlertTone.info,
                            ),
                            SizedBox(height: spacing.md),
                          ],

                          if (_submitBannerError != null) ...<Widget>[
                            InlineAlertBanner(
                              message: _submitBannerError!,
                              tone: InlineAlertTone.error,
                            ),
                            SizedBox(height: spacing.md),
                          ],

                          Text(
                            stepSubtitle,
                            style: textStyles.bodyMedium?.copyWith(
                              color: colors.textMuted,
                            ),
                          ),
                          SizedBox(height: spacing.lg),

                          _buildCurrentStepContent(
                            context: context,
                            l10n: l10n,
                            locale: locale,
                            effectivePlan: effectivePlan,
                            isOffline: isOffline,
                            appUser: appUser,
                            categories: categories,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Bottom navigation bar for wizard steps
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surface,
                  border: BorderDirectional(
                    top: BorderSide(
                      color: colors.border,
                      width: sizes.borderWidth,
                    ),
                  ),
                ),
                child: Align(
                  alignment: AlignmentDirectional.center,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: Padding(
                      padding: EdgeInsetsDirectional.all(spacing.lg),
                      child: _buildBottomBarActions(l10n, effectivePlan),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBarActions(
    AppLocalizations l10n,
    UserPlan effectivePlan,
  ) {
    final spacing = context.spacing;

    if (_currentStep < _totalSteps - 1) {
      final disableNext =
          _isBusy || (_currentStep == 3 && _anyPhotoUploading);
      return Row(
        children: <Widget>[
          if (_currentStep > 0) ...<Widget>[
            Expanded(
              child: AppButton.secondary(
                label: l10n.backAction,
                onPressed: _isBusy ? null : _handleBack,
              ),
            ),
            SizedBox(width: spacing.md),
          ],
          Expanded(
            flex: 2,
            child: AccentButton(
              label: l10n.nextAction,
              trailingArrow: true,
              onPressed: disableNext
                  ? null
                  : () => _handleNext(l10n, effectivePlan),
            ),
          ),
        ],
      );
    }

    // Step 6 (Preview) actions:
    final isEditingNonDraft =
        _isEditMode &&
        _originalEquipment != null &&
        _originalEquipment!.status != EquipmentStatus.draft;

    if (isEditingNonDraft) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AccentButton(
            label: l10n.saveChangesAction,
            isLoading: _isSubmittingPublish,
            onPressed: _isBusy ? null : () => _handleSubmit(asDraft: false),
          ),
          SizedBox(height: spacing.sm),
          AppButton.secondary(
            label: l10n.backAction,
            isExpanded: true,
            onPressed: _isBusy ? null : _handleBack,
          ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AccentButton(
          label: l10n.publishAction,
          trailingArrow: true,
          isLoading: _isSubmittingPublish,
          onPressed: _isBusy ? null : () => _handleSubmit(asDraft: false),
        ),
        SizedBox(height: spacing.sm),
        Row(
          children: <Widget>[
            Expanded(
              child: AppButton.secondary(
                label: l10n.backAction,
                onPressed: _isBusy ? null : _handleBack,
              ),
            ),
            SizedBox(width: spacing.md),
            Expanded(
              flex: 2,
              child: AppButton.secondary(
                label: l10n.saveAsDraftAction,
                isLoading: _isSubmittingDraft,
                onPressed: _isBusy ? null : () => _handleSubmit(asDraft: true),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCurrentStepContent({
    required BuildContext context,
    required AppLocalizations l10n,
    required Locale locale,
    required UserPlan effectivePlan,
    required bool isOffline,
    required AppUser? appUser,
    required List<CategoryConfigItem> categories,
  }) {
    return switch (_currentStep) {
      0 => _buildStep1Basics(context, l10n, locale, categories),
      1 => _buildStep2Pricing(context, l10n),
      2 => _buildStep3Location(context, l10n, locale),
      3 => WizardPhotoGrid(
        entries: _photoEntries,
        maxPhotos: Equipment.photoLimitForPlan(effectivePlan),
        effectivePlan: effectivePlan,
        isOffline: isOffline,
        validationError: _photoError,
        onPickSource: (source) => _handlePickPhoto(source, effectivePlan),
        onRetryUpload: _handleRetryPhoto,
        onRemove: _handleRemovePhoto,
        onReorder: _handleReorderPhotos,
        onOpenPlans: () => context.push(widget.plansRoute),
      ),
      4 => _buildStep5Details(context, l10n),
      _ => EquipmentDetailView(
        equipment: _buildEquipmentObject(
          appUser: appUser,
          desiredStatus: EquipmentStatus.active,
        ),
        categories: categories,
        ownerPhotoUrl: appUser?.photoUrl,
      ),
    };
  }

  Widget _buildStep1Basics(
    BuildContext context,
    AppLocalizations l10n,
    Locale locale,
    List<CategoryConfigItem> categories,
  ) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          l10n.categoryLabel,
          style: textStyles.titleSmall,
        ),
        SizedBox(height: spacing.sm),
        LayoutBuilder(
          builder: (context, constraints) {
            final cols = constraints.maxWidth >= 500 ? 3 : 2;
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: categories.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols,
                crossAxisSpacing: spacing.sm,
                mainAxisSpacing: spacing.sm,
                mainAxisExtent: 76,
              ),
              itemBuilder: (context, index) {
                final cat = categories[index];
                final isSelected =
                    _selectedCategory.trim().toLowerCase() ==
                    cat.id.trim().toLowerCase();
                final primaryName = locale.languageCode == 'ur'
                    ? cat.nameUr
                    : cat.nameEn;
                final showUrduSub =
                    locale.languageCode != 'ur' &&
                    cat.nameUr.trim().isNotEmpty &&
                    cat.nameUr != cat.nameEn;

                return AppCard(
                  backgroundColor: isSelected
                      ? colors.primaryContainer
                      : colors.surface,
                  borderColor: isSelected
                      ? colors.primary
                      : (_categoryError != null ? colors.error : colors.border),
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: spacing.md,
                    vertical: spacing.sm,
                  ),
                  onTap: () {
                    setState(() {
                      _selectedCategory = cat.id;
                      _categoryError = null;
                    });
                    _persistLocalDraftIfNeeded();
                  },
                  child: Row(
                    children: <Widget>[
                      Icon(
                        EquipmentCategoryHelper.iconForCategory(cat.id),
                        size: sizes.iconLg,
                        color: isSelected
                            ? colors.onPrimaryContainer
                            : colors.textMuted,
                      ),
                      SizedBox(width: spacing.sm),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              primaryName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textStyles.titleSmall?.copyWith(
                                color: isSelected
                                    ? colors.onPrimaryContainer
                                    : colors.textPrimary,
                              ),
                            ),
                            if (showUrduSub)
                              Text(
                                cat.nameUr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textStyles.bodySmall?.copyWith(
                                  color: isSelected
                                      ? colors.onPrimaryContainer
                                      : colors.textMuted,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
        if (_categoryError != null) ...<Widget>[
          SizedBox(height: spacing.xs),
          Row(
            children: <Widget>[
              Icon(
                Icons.error_outline_rounded,
                size: sizes.iconSm,
                color: colors.error,
              ),
              SizedBox(width: spacing.xs),
              Expanded(
                child: Text(
                  _categoryError!,
                  style: textStyles.bodySmall?.copyWith(color: colors.error),
                ),
              ),
            ],
          ),
        ],
        SizedBox(height: spacing.xl),

        AppTextField(
          label: l10n.machineTitleLabel,
          controller: _titleController,
          hintText: l10n.machineTitleHint,
          errorText: _titleError,
          textInputAction: TextInputAction.next,
          onChanged: (_) {
            setState(() {
              _titleError = null;
            });
            _persistLocalDraftIfNeeded();
          },
        ),
        SizedBox(height: spacing.xs),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Text(
            l10n.charCounter(_titleController.text.trim().length, 60),
            style: textStyles.bodySmall?.copyWith(color: colors.textMuted),
          ),
        ),
        SizedBox(height: spacing.lg),

        AppTextField(
          label: l10n.machineDescriptionLabel,
          controller: _descriptionController,
          hintText: l10n.machineDescriptionHint,
          errorText: _descriptionError,
          maxLines: 4,
          onChanged: (_) {
            setState(() {
              _descriptionError = null;
            });
            _persistLocalDraftIfNeeded();
          },
        ),
        SizedBox(height: spacing.xs),
        Row(
          children: <Widget>[
            TextButton.icon(
              onPressed: _isGeneratingDesc ? null : _handleGenerateAiDescription,
              icon: _isGeneratingDesc
                  ? SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: colors.primary,
                      ),
                    )
                  : Icon(
                      Icons.auto_awesome_rounded,
                      size: sizes.iconSm,
                      color: colors.primary,
                    ),
              label: Text(
                _isGeneratingDesc
                    ? l10n.aiGeneratingDescLabel
                    : l10n.aiGenerateDescAction,
              ),
            ),
            const Spacer(),
            Text(
              l10n.charCounter(_descriptionController.text.trim().length, 500),
              style: textStyles.bodySmall?.copyWith(color: colors.textMuted),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _handleGenerateAiDescription() async {
    final l10n = AppLocalizations.of(context);
    final locale = ref.read(localeProvider);
    final title = _titleController.text.trim();
    if (title.isEmpty && _selectedCategory.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.aiGenerateDescNeedDetails)),
      );
      return;
    }
    setState(() => _isGeneratingDesc = true);
    try {
      final isOffline = ref.read(isOfflineProvider);
      final draft = await ref
          .read(aiServiceProvider)
          .generateListingDescription(
            title: title,
            category: _selectedCategory,
            city: _selectedCityEn ?? '',
            ratePerDay: int.tryParse(_ratePerDayController.text.trim()),
            hp: int.tryParse(_hpController.text.trim()),
            modelYear: int.tryParse(_modelYearController.text.trim()),
            isOffline: isOffline,
          );
      if (!mounted) return;
      final generated = draft.descriptionForLocale(locale.languageCode);
      setState(() {
        _descriptionController.text = generated;
        _descriptionError = null;
        _isGeneratingDesc = false;
      });
      await _persistLocalDraftIfNeeded();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.aiGenerateDescApplied)),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isGeneratingDesc = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.actionFailedError)),
      );
    }
  }

  Widget _buildStep2Pricing(BuildContext context, AppLocalizations l10n) {
    final colors = context.colors;
    final spacing = context.spacing;
    final textStyles = context.textStyles;

    final parsedDaily = int.tryParse(_ratePerDayController.text.trim());
    final parsedAcre = int.tryParse(_ratePerAcreController.text.trim());
    final parsedHour = int.tryParse(_ratePerHourController.text.trim());
    final parsedOpFee = _operatorAvailable
        ? (int.tryParse(_operatorFeeController.text.trim()) ?? 0)
        : 0;
    final parsedDeposit = int.tryParse(_depositController.text.trim());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppTextField(
          label: l10n.ratePerDayLabel,
          controller: _ratePerDayController,
          hintText: l10n.ratePerDayHint,
          errorText: _ratePerDayError,
          keyboardType: TextInputType.number,
          textDirection: TextDirection.ltr,
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.digitsOnly,
          ],
          onChanged: (_) {
            setState(() {
              _ratePerDayError = null;
            });
            _persistLocalDraftIfNeeded();
          },
        ),
        SizedBox(height: spacing.lg),

        AppTextField(
          label: l10n.ratePerAcreLabel,
          controller: _ratePerAcreController,
          hintText: l10n.ratePerAcreHint,
          errorText: _ratePerAcreError,
          keyboardType: TextInputType.number,
          textDirection: TextDirection.ltr,
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.digitsOnly,
          ],
          onChanged: (_) {
            setState(() {
              _ratePerAcreError = null;
            });
            _persistLocalDraftIfNeeded();
          },
        ),
        SizedBox(height: spacing.lg),

        AppTextField(
          label: l10n.ratePerHourLabel,
          controller: _ratePerHourController,
          hintText: l10n.ratePerHourHint,
          errorText: _ratePerHourError,
          keyboardType: TextInputType.number,
          textDirection: TextDirection.ltr,
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.digitsOnly,
          ],
          onChanged: (_) {
            setState(() {
              _ratePerHourError = null;
            });
            _persistLocalDraftIfNeeded();
          },
        ),
        SizedBox(height: spacing.lg),

        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          l10n.comesWithOperatorLabel,
                          style: textStyles.titleMedium,
                        ),
                        SizedBox(height: spacing.xs),
                        Text(
                          l10n.comesWithOperatorSubtitle,
                          style: textStyles.bodySmall?.copyWith(
                            color: colors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: spacing.md),
                  SizedBox(
                    height: context.sizes.minTapTarget,
                    child: Switch(
                      value: _operatorAvailable,
                      activeThumbColor: colors.primary,
                      onChanged: (val) {
                        setState(() {
                          _operatorAvailable = val;
                          _operatorFeeError = null;
                        });
                        _persistLocalDraftIfNeeded();
                      },
                    ),
                  ),
                ],
              ),
              if (_operatorAvailable) ...<Widget>[
                SizedBox(height: spacing.md),
                AppTextField(
                  label: l10n.operatorFeePerDayLabel,
                  controller: _operatorFeeController,
                  hintText: l10n.operatorFeePerDayHint,
                  errorText: _operatorFeeError,
                  keyboardType: TextInputType.number,
                  textDirection: TextDirection.ltr,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  onChanged: (_) {
                    setState(() {
                      _operatorFeeError = null;
                    });
                    _persistLocalDraftIfNeeded();
                  },
                ),
              ],
            ],
          ),
        ),
        SizedBox(height: spacing.lg),

        AppTextField(
          label: l10n.depositAmountLabel,
          controller: _depositController,
          hintText: l10n.depositAmountHint,
          errorText: _depositError,
          keyboardType: TextInputType.number,
          textDirection: TextDirection.ltr,
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.digitsOnly,
          ],
          onChanged: (_) {
            setState(() {
              _depositError = null;
            });
            _persistLocalDraftIfNeeded();
          },
        ),
        SizedBox(height: spacing.sm),
        InlineAlertBanner(
          message: l10n.depositAgreementNote,
          tone: InlineAlertTone.info,
        ),

        if ((parsedDaily != null && parsedDaily > 0) ||
            (parsedAcre != null && parsedAcre > 0) ||
            (parsedHour != null && parsedHour > 0) ||
            (_operatorAvailable && parsedOpFee > 0) ||
            (parsedDeposit != null && parsedDeposit > 0)) ...<Widget>[
          SizedBox(height: spacing.xl),
          AppCard(
            backgroundColor: colors.surfaceSubtle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.pricePreviewHeading,
                  style: textStyles.titleSmall,
                ),
                SizedBox(height: spacing.sm),
                if (parsedDaily != null && parsedDaily > 0)
                  PriceText(
                    amount: parsedDaily,
                    unitLabel: l10n.perDay,
                  ),
                if (parsedAcre != null && parsedAcre > 0) ...<Widget>[
                  SizedBox(height: spacing.xs),
                  PriceText(
                    amount: parsedAcre,
                    unitLabel: l10n.perAcre,
                  ),
                ],
                if (parsedHour != null && parsedHour > 0) ...<Widget>[
                  SizedBox(height: spacing.xs),
                  PriceText(
                    amount: parsedHour,
                    unitLabel: l10n.perHour,
                  ),
                ],
                if (_operatorAvailable && parsedOpFee > 0) ...<Widget>[
                  SizedBox(height: spacing.xs),
                  PriceText(
                    amount: parsedOpFee,
                    unitLabel:
                        '(${l10n.comesWithOperatorLabel} ${l10n.perDay})',
                  ),
                ],
                if (parsedDeposit != null && parsedDeposit > 0) ...<Widget>[
                  SizedBox(height: spacing.xs),
                  PriceText(
                    amount: parsedDeposit,
                    unitLabel: '(${l10n.depositAmountLabel})',
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStep3Location(
    BuildContext context,
    AppLocalizations l10n,
    Locale locale,
  ) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    final hasCityError = _cityError != null && _cityError!.trim().isNotEmpty;
    final selectedCityObj = findSupportedCity(_selectedCityEn ?? '');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          l10n.cityLabel,
          style: textStyles.titleSmall,
        ),
        SizedBox(height: spacing.sm),
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: sizes.cardBorderRadius,
            border: Border.all(
              color: hasCityError ? colors.error : colors.border,
              width: sizes.borderWidth,
            ),
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: sizes.primaryButtonHeight),
            child: Padding(
              padding: EdgeInsetsDirectional.symmetric(horizontal: spacing.lg),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedCityObj?.nameEn,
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
                        color: hasCityError ? colors.error : colors.textMuted,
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
                  onChanged: (value) {
                    if (value == null) return;
                    final cityObj = findSupportedCity(value);
                    setState(() {
                      _selectedCityEn = value;
                      _cityError = null;
                      if (cityObj != null && !_hasCustomGps) {
                        _lat = cityObj.lat;
                        _lng = cityObj.lng;
                      }
                    });
                    _persistLocalDraftIfNeeded();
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
                  style: textStyles.bodySmall?.copyWith(color: colors.error),
                ),
              ),
            ],
          ),
        ],
        SizedBox(height: spacing.lg),

        AppButton.secondary(
          label: _isLocating ? l10n.locatingLabel : l10n.useMyLocationAction,
          icon: Icons.my_location_rounded,
          isExpanded: true,
          isLoading: _isLocating,
          onPressed: _isLocating ? null : _handleUseMyLocation,
        ),

        if (_locationBannerMessage != null) ...<Widget>[
          SizedBox(height: spacing.md),
          InlineAlertBanner(
            message: _locationBannerMessage!,
            tone: _hasCustomGps
                ? InlineAlertTone.success
                : InlineAlertTone.info,
          ),
        ] else if (selectedCityObj != null) ...<Widget>[
          SizedBox(height: spacing.md),
          AppCard(
            backgroundColor: colors.surfaceSubtle,
            child: Row(
              children: <Widget>[
                Icon(
                  _hasCustomGps
                      ? Icons.gps_fixed_rounded
                      : Icons.location_city_rounded,
                  size: sizes.iconMd,
                  color: colors.primary,
                ),
                SizedBox(width: spacing.sm),
                Expanded(
                  child: Text(
                    _hasCustomGps && _lat != null && _lng != null
                        ? l10n.gpsCoordinatesActiveNote(
                            _lat!.toStringAsFixed(4),
                            _lng!.toStringAsFixed(4),
                          )
                        : l10n.cityCentroidNote(
                            selectedCityObj.localizedName(locale),
                          ),
                    style: textStyles.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStep5Details(BuildContext context, AppLocalizations l10n) {
    final colors = context.colors;
    final spacing = context.spacing;
    final sizes = context.sizes;
    final textStyles = context.textStyles;

    String fuelLabel(String key) {
      return switch (key) {
        'diesel' => l10n.fuelDiesel,
        'petrol' => l10n.fuelPetrol,
        'electric' => l10n.fuelElectric,
        _ => l10n.fuelNone,
      };
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        AppTextField(
          label: l10n.specHpLabel,
          controller: _hpController,
          hintText: l10n.specHpHint,
          errorText: _hpError,
          keyboardType: TextInputType.number,
          textDirection: TextDirection.ltr,
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.digitsOnly,
          ],
          onChanged: (_) {
            setState(() {
              _hpError = null;
            });
            _persistLocalDraftIfNeeded();
          },
        ),
        SizedBox(height: spacing.lg),

        AppTextField(
          label: l10n.specModelYearLabel,
          controller: _modelYearController,
          hintText: l10n.specModelYearHint,
          errorText: _modelYearError,
          keyboardType: TextInputType.number,
          textDirection: TextDirection.ltr,
          inputFormatters: <TextInputFormatter>[
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(4),
          ],
          onChanged: (_) {
            setState(() {
              _modelYearError = null;
            });
            _persistLocalDraftIfNeeded();
          },
        ),
        SizedBox(height: spacing.lg),

        Text(
          l10n.specFuelLabel,
          style: textStyles.titleSmall,
        ),
        SizedBox(height: spacing.sm),
        Wrap(
          spacing: spacing.sm,
          runSpacing: spacing.sm,
          children: _fuelOptions
              .map((fuelKey) {
                final isSelected = _selectedFuel == fuelKey;
                return AppCard(
                  backgroundColor: isSelected
                      ? colors.primaryContainer
                      : colors.surface,
                  borderColor: isSelected ? colors.primary : colors.border,
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: spacing.lg,
                    vertical: spacing.md,
                  ),
                  onTap: () {
                    setState(() {
                      _selectedFuel = isSelected ? null : fuelKey;
                    });
                    _persistLocalDraftIfNeeded();
                  },
                  child: Text(
                    fuelLabel(fuelKey),
                    style: textStyles.titleSmall?.copyWith(
                      color: isSelected
                          ? colors.onPrimaryContainer
                          : colors.textPrimary,
                    ),
                  ),
                );
              })
              .toList(growable: false),
        ),
        SizedBox(height: spacing.xl),

        AppCard(
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.availableForBookingTitle,
                      style: textStyles.titleMedium,
                    ),
                    SizedBox(height: spacing.xs),
                    Text(
                      l10n.availableForBookingSubtitle,
                      style: textStyles.bodySmall?.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: spacing.md),
              SizedBox(
                height: sizes.minTapTarget,
                child: Switch(
                  value: _isAvailable,
                  activeThumbColor: colors.primary,
                  onChanged: (val) {
                    setState(() {
                      _isAvailable = val;
                    });
                    _persistLocalDraftIfNeeded();
                  },
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: spacing.xl),

        Text(
          l10n.blockedDatesSectionTitle,
          style: textStyles.titleMedium,
        ),
        SizedBox(height: spacing.xs),
        Text(
          l10n.blockedDatesSectionSubtitle,
          style: textStyles.bodySmall?.copyWith(color: colors.textMuted),
        ),
        SizedBox(height: spacing.md),
        AppButton.secondary(
          label: l10n.addBlockedDatesAction,
          icon: Icons.date_range_outlined,
          onPressed: _handleAddBlockedDateRange,
        ),
        SizedBox(height: spacing.md),
        if (_blockedRanges.isEmpty)
          Text(
            l10n.noBlockedDatesText,
            style: textStyles.bodyMedium?.copyWith(color: colors.textMuted),
          )
        else
          Wrap(
            spacing: spacing.sm,
            runSpacing: spacing.sm,
            children: List<Widget>.generate(_blockedRanges.length, (idx) {
              final range = _blockedRanges[idx];
              final label = l10n.dateRangeChipLabel(
                AppFormatters.formatDate(range.start),
                AppFormatters.formatDate(range.end),
              );
              return DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: sizes.cardBorderRadius,
                  border: Border.all(
                    color: colors.border,
                    width: sizes.borderWidth,
                  ),
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: sizes.minTapTarget),
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(start: spacing.md),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.event_busy_outlined,
                          size: sizes.iconSm,
                          color: colors.warning,
                        ),
                        SizedBox(width: spacing.xs),
                        Text(label, style: textStyles.bodyMedium),
                        IconButton(
                          icon: Icon(
                            Icons.close_rounded,
                            size: sizes.iconMd,
                            color: colors.textMuted,
                          ),
                          onPressed: () {
                            setState(() {
                              _blockedRanges = List<EquipmentDateRange>.from(
                                _blockedRanges,
                              )..removeAt(idx);
                            });
                            _persistLocalDraftIfNeeded();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
      ],
    );
  }
}
