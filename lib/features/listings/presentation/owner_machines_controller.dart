import 'dart:async';

import 'package:farmfleet/core/data/data_providers.dart';
import 'package:farmfleet/core/utils/paged.dart';
import 'package:farmfleet/features/auth/presentation/auth_providers.dart';
import 'package:farmfleet/features/listings/domain/equipment.dart';
import 'package:farmfleet/features/settings/domain/config_models.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Reads `config/categories` once per session (falling back cleanly on error/offline).
final categoriesConfigProvider = FutureProvider<CategoriesConfig?>((ref) async {
  try {
    return await ref.watch(configRepositoryProvider).getCategoriesConfig();
  } catch (_) {
    return null;
  }
});

@immutable
class OwnerMachinesState {
  const OwnerMachinesState({
    this.page = const Paged<Equipment>.empty(),
    this.totalSlotsUsed = 0,
    this.isLoadingInitial = true,
    this.isLoadingMore = false,
    this.hasError = false,
    this.busyIds = const <String>{},
  });

  final Paged<Equipment> page;
  final int totalSlotsUsed;
  final bool isLoadingInitial;
  final bool isLoadingMore;
  final bool hasError;
  final Set<String> busyIds;

  List<Equipment> get items => page.items;
  bool get hasMore => page.hasMore;

  OwnerMachinesState copyWith({
    Paged<Equipment>? page,
    int? totalSlotsUsed,
    bool? isLoadingInitial,
    bool? isLoadingMore,
    bool? hasError,
    Set<String>? busyIds,
  }) {
    return OwnerMachinesState(
      page: page ?? this.page,
      totalSlotsUsed: totalSlotsUsed ?? this.totalSlotsUsed,
      isLoadingInitial: isLoadingInitial ?? this.isLoadingInitial,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasError: hasError ?? this.hasError,
      busyIds: busyIds ?? this.busyIds,
    );
  }
}

final ownerMachinesProvider =
    NotifierProvider<OwnerMachinesNotifier, OwnerMachinesState>(
      OwnerMachinesNotifier.new,
    );

class OwnerMachinesNotifier extends Notifier<OwnerMachinesState> {
  String? _loadedUid;

  @override
  OwnerMachinesState build() {
    final uid = ref.watch(
      authStateProvider.select((asyncUser) => asyncUser.value?.uid),
    );
    if (uid == null || uid.isEmpty) {
      _loadedUid = null;
      return const OwnerMachinesState(isLoadingInitial: false);
    }

    if (_loadedUid != uid) {
      _loadedUid = uid;
      Future<void>.microtask(() => _fetchFirstPage(uid));
    }
    return const OwnerMachinesState(isLoadingInitial: true);
  }

  Future<void> refresh() async {
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null || uid.isEmpty) {
      return;
    }
    await _fetchFirstPage(uid);
  }

  Future<void> _fetchFirstPage(String uid) async {
    state = state.copyWith(
      isLoadingInitial: state.items.isEmpty,
      hasError: false,
    );

    try {
      final repo = ref.read(equipmentRepositoryProvider);
      final firstPage = await repo.ownerListings(
        ownerId: uid,
        onlyActive: false,
      );
      final totalUsed = firstPage.hasMore
          ? await repo.countOwnerSlotsUsed(uid)
          : firstPage.items.length;

      if (_loadedUid != uid) {
        return;
      }
      state = state.copyWith(
        page: firstPage,
        totalSlotsUsed: totalUsed,
        isLoadingInitial: false,
        isLoadingMore: false,
        hasError: false,
      );
    } catch (_) {
      if (_loadedUid != uid) {
        return;
      }
      state = state.copyWith(
        isLoadingInitial: false,
        isLoadingMore: false,
        hasError: true,
      );
    }
  }

  Future<void> loadMore() async {
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null ||
        uid.isEmpty ||
        !state.hasMore ||
        state.isLoadingMore ||
        state.isLoadingInitial) {
      return;
    }

    state = state.copyWith(isLoadingMore: true);
    try {
      final nextPage = await ref
          .read(equipmentRepositoryProvider)
          .ownerListings(
            ownerId: uid,
            onlyActive: false,
            previousPage: state.page,
          );
      if (_loadedUid != uid) {
        return;
      }
      final updatedCount = nextPage.items.length > state.totalSlotsUsed
          ? nextPage.items.length
          : state.totalSlotsUsed;
      state = state.copyWith(
        page: nextPage,
        totalSlotsUsed: updatedCount,
        isLoadingMore: false,
      );
    } catch (_) {
      if (_loadedUid != uid) {
        return;
      }
      state = state.copyWith(isLoadingMore: false);
      rethrow;
    }
  }

  void _setBusy(String id, bool busy) {
    final next = Set<String>.from(state.busyIds);
    if (busy) {
      next.add(id);
    } else {
      next.remove(id);
    }
    state = state.copyWith(busyIds: next);
  }

  void _replaceItemLocally(Equipment updated) {
    final nextItems = state.items
        .map((item) => item.id == updated.id ? updated : item)
        .toList(growable: false);
    state = state.copyWith(
      page: Paged<Equipment>(
        items: nextItems,
        lastPageItems: state.page.lastPageItems,
        lastDoc: state.page.lastDoc,
        hasMore: state.page.hasMore,
      ),
    );
  }

  Future<void> setAvailability(Equipment equipment, bool isAvailable) async {
    if (state.busyIds.contains(equipment.id)) {
      return;
    }
    final previous = equipment;
    _replaceItemLocally(equipment.copyWith(isAvailable: isAvailable));
    _setBusy(equipment.id, true);
    try {
      await ref
          .read(equipmentRepositoryProvider)
          .setAvailability(
            equipmentId: equipment.id,
            isAvailable: isAvailable,
          );
    } catch (_) {
      _replaceItemLocally(previous);
      rethrow;
    } finally {
      _setBusy(equipment.id, false);
    }
  }

  Future<EquipmentStatus> togglePauseResume(Equipment equipment) async {
    if (state.busyIds.contains(equipment.id)) {
      return equipment.status;
    }
    _setBusy(equipment.id, true);
    try {
      final nextStatus = await ref
          .read(equipmentRepositoryProvider)
          .togglePauseResume(equipment);
      _replaceItemLocally(equipment.copyWith(status: nextStatus));
      return nextStatus;
    } finally {
      _setBusy(equipment.id, false);
    }
  }

  Future<void> archive(Equipment equipment) async {
    if (state.busyIds.contains(equipment.id)) {
      return;
    }
    _setBusy(equipment.id, true);
    try {
      await ref.read(equipmentRepositoryProvider).archive(equipment.id);
      _replaceItemLocally(
        equipment.copyWith(status: EquipmentStatus.archived),
      );
    } finally {
      _setBusy(equipment.id, false);
    }
  }

  Future<void> deleteMachine(Equipment equipment) async {
    final uid = ref.read(authStateProvider).value?.uid ?? equipment.ownerId;
    if (state.busyIds.contains(equipment.id)) {
      return;
    }
    _setBusy(equipment.id, true);
    try {
      await ref
          .read(equipmentRepositoryProvider)
          .safeDelete(
            ownerId: uid,
            equipmentId: equipment.id,
          );
      final remaining = state.items
          .where((item) => item.id != equipment.id)
          .toList(growable: false);
      final nextTotal = state.totalSlotsUsed > 0
          ? state.totalSlotsUsed - 1
          : remaining.length;
      state = state.copyWith(
        page: Paged<Equipment>(
          items: remaining,
          lastPageItems: state.page.lastPageItems,
          lastDoc: state.page.lastDoc,
          hasMore: state.page.hasMore,
        ),
        totalSlotsUsed: nextTotal,
      );
    } finally {
      _setBusy(equipment.id, false);
    }
  }
}
