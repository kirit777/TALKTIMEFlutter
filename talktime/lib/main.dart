import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talktime/app.dart';
import 'package:talktime/core/providers/core_providers.dart';
import 'package:talktime/core/services/storage_service.dart';
import 'package:timezone/data/latest.dart' as tz;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  tz.initializeTimeZones();
  final LocalStorageService storageService =
      await LocalStorageService.initialize();

  runApp(
    ProviderScope(
      overrides: [
        storageServiceProvider.overrideWithValue(storageService),
      ],
      child: const TalkTimeApp(),
    ),
  );
}