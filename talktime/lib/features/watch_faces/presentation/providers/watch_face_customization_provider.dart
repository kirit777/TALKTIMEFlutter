import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talktime/core/constants/storage_keys.dart';
import 'package:talktime/core/providers/core_providers.dart';
import 'package:talktime/core/services/storage_service.dart';
import 'package:talktime/features/watch_faces/domain/watch_face_customization.dart';

class WatchFaceCustomizationNotifier extends Notifier<WatchFaceCustomization> {
  StorageService get _storage => ref.read(storageServiceProvider);

  @override
  WatchFaceCustomization build() {
    final String rawFavs = _storage.getString(
      StorageKeys.favoriteWatchFaceIds,
      defaultValue: '["obsidian_gold_chrono","cyber_circuit_hud"]',
    );
    Set<String> parsedFavs = {};
    try {
      final dynamic decoded = jsonDecode(rawFavs);
      if (decoded is List) {
        parsedFavs = decoded.map((e) => e.toString()).toSet();
      }
    } catch (_) {}

    final int accentVal = _storage.getInt(
      StorageKeys.customClockAccentColor,
      defaultValue: 0,
    );
    final int dialVal = _storage.getInt(
      StorageKeys.customClockDialColor,
      defaultValue: 0,
    );
    final String typoRaw = _storage.getString(
      StorageKeys.clockTypographyStyle,
      defaultValue: ClockTypographyStyle.modern.name,
    );

    return WatchFaceCustomization(
      favoriteIds: parsedFavs,
      customAccentColorValue: accentVal == 0 ? null : accentVal,
      customDialColorValue: dialVal == 0 ? null : dialVal,
      typographyStyle: ClockTypographyStyle.fromStorage(typoRaw),
    );
  }

  Future<void> toggleFavorite(String faceId) async {
    final Set<String> updated = Set<String>.from(state.favoriteIds);
    if (updated.contains(faceId)) {
      updated.remove(faceId);
    } else {
      updated.add(faceId);
    }
    state = state.copyWith(favoriteIds: updated);
    await _storage.setString(
      StorageKeys.favoriteWatchFaceIds,
      jsonEncode(updated.toList()),
    );
  }

  Future<void> setCustomAccentColor(Color? color) async {
    if (color == null) {
      state = state.copyWith(clearAccentColor: true);
      await _storage.setInt(StorageKeys.customClockAccentColor, 0);
    } else {
      final int argb = color.toARGB32();
      state = state.copyWith(customAccentColorValue: argb);
      await _storage.setInt(StorageKeys.customClockAccentColor, argb);
    }
  }

  Future<void> setCustomDialColor(Color? color) async {
    if (color == null) {
      state = state.copyWith(clearDialColor: true);
      await _storage.setInt(StorageKeys.customClockDialColor, 0);
    } else {
      final int argb = color.toARGB32();
      state = state.copyWith(customDialColorValue: argb);
      await _storage.setInt(StorageKeys.customClockDialColor, argb);
    }
  }

  Future<void> setTypographyStyle(ClockTypographyStyle style) async {
    state = state.copyWith(typographyStyle: style);
    await _storage.setString(StorageKeys.clockTypographyStyle, style.name);
  }

  Future<void> resetCustomColors() async {
    state = state.copyWith(
      clearAccentColor: true,
      clearDialColor: true,
      typographyStyle: ClockTypographyStyle.modern,
    );
    await _storage.setInt(StorageKeys.customClockAccentColor, 0);
    await _storage.setInt(StorageKeys.customClockDialColor, 0);
    await _storage.setString(
      StorageKeys.clockTypographyStyle,
      ClockTypographyStyle.modern.name,
    );
  }
}

final watchFaceCustomizationProvider =
    NotifierProvider<WatchFaceCustomizationNotifier, WatchFaceCustomization>(
  WatchFaceCustomizationNotifier.new,
);