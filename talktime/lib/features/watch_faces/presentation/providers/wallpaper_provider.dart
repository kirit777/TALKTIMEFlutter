import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talktime/core/constants/storage_keys.dart';
import 'package:talktime/core/providers/core_providers.dart';
import 'package:talktime/core/services/storage_service.dart';
import 'package:talktime/features/watch_faces/services/clock_wallpaper_service.dart';

final wallpaperRepositoryProvider = Provider<WallpaperRepository>((ref) {
  return const PicsumWallpaperService();
});

class WallpaperState {
  const WallpaperState({
    required this.enabled,
    required this.selectedImageUrl,
    required this.scrimOpacity,
    required this.gallery,
    required this.isLoading,
    required this.page,
  });

  final bool enabled;
  final String selectedImageUrl;
  final double scrimOpacity;
  final List<ClockWallpaperItem> gallery;
  final bool isLoading;
  final int page;

  WallpaperState copyWith({
    bool? enabled,
    String? selectedImageUrl,
    double? scrimOpacity,
    List<ClockWallpaperItem>? gallery,
    bool? isLoading,
    int? page,
  }) {
    return WallpaperState(
      enabled: enabled ?? this.enabled,
      selectedImageUrl: selectedImageUrl ?? this.selectedImageUrl,
      scrimOpacity: scrimOpacity ?? this.scrimOpacity,
      gallery: gallery ?? this.gallery,
      isLoading: isLoading ?? this.isLoading,
      page: page ?? this.page,
    );
  }
}

class WallpaperNotifier extends Notifier<WallpaperState> {
  StorageService get _storage => ref.read(storageServiceProvider);
  WallpaperRepository get _repo => ref.read(wallpaperRepositoryProvider);

  @override
  WallpaperState build() {
    final List<ClockWallpaperItem> presets = _repo.curatedPresets();
    final bool enabled = _storage.getBool(
      StorageKeys.wallpaperEnabled,
      defaultValue: false,
    );
    final String savedUrl = _storage.getString(
      StorageKeys.wallpaperUrl,
      defaultValue: presets.first.fullImageUrl,
    );
    final double savedOpacity = _storage.getDouble(
      StorageKeys.wallpaperScrimOpacity,
      defaultValue: 0.52,
    );

    return WallpaperState(
      enabled: enabled,
      selectedImageUrl:
          savedUrl.isNotEmpty ? savedUrl : presets.first.fullImageUrl,
      scrimOpacity: savedOpacity.clamp(0.2, 0.85),
      gallery: presets,
      isLoading: false,
      page: 1,
    );
  }

  Future<void> setEnabled(bool value) async {
    state = state.copyWith(enabled: value);
    await _storage.setBool(StorageKeys.wallpaperEnabled, value);
  }

  Future<void> selectWallpaper(ClockWallpaperItem item) async {
    state = state.copyWith(
      enabled: true,
      selectedImageUrl: item.fullImageUrl,
    );
    await _storage.setBool(StorageKeys.wallpaperEnabled, true);
    await _storage.setString(StorageKeys.wallpaperUrl, item.fullImageUrl);
  }

  Future<void> setScrimOpacity(double opacity) async {
    final double clamped = opacity.clamp(0.2, 0.85);
    state = state.copyWith(scrimOpacity: clamped);
    await _storage.setDouble(StorageKeys.wallpaperScrimOpacity, clamped);
  }

  Future<void> loadMoreFromInternet() async {
    if (state.isLoading) return;
    final int nextPage = state.page + 1;
    state = state.copyWith(isLoading: true);
    try {
      final List<ClockWallpaperItem> fetched =
          await _repo.fetchFreeWallpapers(page: nextPage);
      if (ref.mounted) {
        state = state.copyWith(
          gallery: fetched,
          page: nextPage,
          isLoading: false,
        );
      }
    } finally {
      if (ref.mounted && state.isLoading) {
        state = state.copyWith(isLoading: false);
      }
    }
  }
}

final wallpaperProvider = NotifierProvider<WallpaperNotifier, WallpaperState>(
  WallpaperNotifier.new,
);