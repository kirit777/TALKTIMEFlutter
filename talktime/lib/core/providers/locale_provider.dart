import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talktime/core/constants/storage_keys.dart';
import 'package:talktime/core/localization/app_language.dart';
import 'package:talktime/core/localization/app_localizations.dart';
import 'package:talktime/core/providers/core_providers.dart';
import 'package:talktime/core/services/storage_service.dart';

class LocaleNotifier extends Notifier<AppLanguage> {
  StorageService get _storage => ref.read(storageServiceProvider);

  @override
  AppLanguage build() {
    final String savedCode = _storage.getString(
      StorageKeys.languageCode,
      defaultValue: AppLanguage.english.code,
    );
    return AppLanguage.fromCode(savedCode);
  }

  Future<void> setLanguage(AppLanguage language) async {
    state = language;
    await _storage.setString(StorageKeys.languageCode, language.code);
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, AppLanguage>(
  LocaleNotifier.new,
);

final l10nProvider = Provider<AppLocalizations>((ref) {
  final AppLanguage language = ref.watch(localeProvider);
  return AppLocalizations(language);
});