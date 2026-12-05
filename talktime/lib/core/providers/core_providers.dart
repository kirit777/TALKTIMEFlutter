import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talktime/core/services/storage_service.dart';

final storageServiceProvider = Provider<StorageService>((ref) {
  throw UnimplementedError(
    'storageServiceProvider must be overridden in ProviderScope during startup.',
  );
});