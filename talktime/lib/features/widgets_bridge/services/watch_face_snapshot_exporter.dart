import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:talktime/features/clock_engine/domain/clock_snapshot.dart';
import 'package:talktime/features/clock_engine/services/clock_service.dart';
import 'package:talktime/features/home/presentation/providers/home_dashboard_provider.dart';
import 'package:talktime/features/watch_faces/domain/watch_face_customization.dart';
import 'package:talktime/features/watch_faces/domain/watch_face_descriptor.dart';
import 'package:talktime/features/watch_faces/presentation/providers/watch_face_customization_provider.dart';
import 'package:talktime/features/watch_faces/widgets/live_watch_face_view.dart';
import 'package:talktime/features/widgets_bridge/presentation/providers/widget_provider.dart';

class ExportedWidgetBitmaps {
  const ExportedWidgetBitmaps({
    required this.exactFacePngPath,
    required this.backdropTemplatePngPath,
  });

  final String exactFacePngPath;
  final String backdropTemplatePngPath;
}

final GlobalKey _exactFaceBoundaryKey = GlobalKey(
  debugLabel: 'widget_exact_face_boundary',
);
final GlobalKey _backdropFaceBoundaryKey = GlobalKey(
  debugLabel: 'widget_backdrop_face_boundary',
);

/// Invisible capture layer mounted inside [TalkTimeApp] so any watch face
/// change can be rasterized safely via [RenderRepaintBoundary.toImage]
/// without creating a conflicting [RenderView].
class WidgetSnapshotCaptureHost extends ConsumerWidget {
  const WidgetSnapshotCaptureHost({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final HomeDashboardState dashboard = ref.watch(homeDashboardProvider);
    final WatchFaceCustomization customization =
        ref.watch(watchFaceCustomizationProvider);
    final bool showDate = ref.watch(
      widgetConfigProvider.select((s) => s.showDate),
    );
    final int minuteBucket = ref.watch(
      liveClockProvider.select((dt) => dt.hour * 60 + dt.minute),
    );

    final DateTime now = DateTime.now();
    final DateTime alignedTimestamp = DateTime(
      now.year,
      now.month,
      now.day,
      minuteBucket ~/ 60,
      minuteBucket % 60,
    );

    final ClockSnapshot snapshot = const SystemClockService().buildSnapshot(
      timestamp: alignedTimestamp,
      use24HourFormat: dashboard.use24HourFormat,
      showSeconds: false,
      showDate: showDate,
      watchFaceName: dashboard.activeWatchFace.name,
    );

    return IgnorePointer(
      child: Opacity(
        opacity: 0.004,
        child: SizedBox(
          width: 240,
          height: 240,
          child: Stack(
            fit: StackFit.expand,
            children: [
              RepaintBoundary(
                key: _backdropFaceBoundaryKey,
                child: Center(
                  child: LiveWatchFaceView(
                    snapshot: snapshot,
                    face: dashboard.activeWatchFace,
                    dialDiameter: 228.0,
                    showDigitalReadoutUnderAnalog: false,
                    isFullScreen: false,
                    showHands: false,
                    backdropOnly: !dashboard.activeWatchFace.isAnalog,
                    customization: customization,
                  ),
                ),
              ),
              RepaintBoundary(
                key: _exactFaceBoundaryKey,
                child: Center(
                  child: LiveWatchFaceView(
                    snapshot: snapshot,
                    face: dashboard.activeWatchFace,
                    dialDiameter: 228.0,
                    showDigitalReadoutUnderAnalog: false,
                    isFullScreen: false,
                    showHands: true,
                    backdropOnly: false,
                    customization: customization,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Captures the mounted [LiveWatchFaceView] boundaries to compact 240x240 PNG
/// files so Android & iOS widgets stay under RemoteViews memory limits.
class WatchFaceSnapshotExporter {
  const WatchFaceSnapshotExporter();

  Future<ExportedWidgetBitmaps?> exportWidgetFaceBitmaps({
    required WatchFaceDescriptor face,
    required WatchFaceCustomization customization,
    required bool use24HourFormat,
    required bool showDate,
    required bool darkTheme,
    required DateTime timestamp,
  }) async {
    try {
      final WidgetsBinding binding = WidgetsBinding.instance;
      if (binding.runtimeType.toString().contains('TestWidgetsFlutterBinding')) {
        return null;
      }

      // Wait until the current frame finishes painting so debugNeedsPaint is false
      await binding.endOfFrame;

      final int minuteBucket = timestamp.year * 100000000 +
          timestamp.month * 1000000 +
          timestamp.day * 10000 +
          timestamp.hour * 60 +
          timestamp.minute;
      final int styleHash = Object.hash(
        face.id,
        customization.customAccentColorValue,
        customization.customDialColorValue,
        customization.typographyStyle,
        use24HourFormat,
        darkTheme,
      );

      final String exactPath =
          '${Directory.systemTemp.path}/talktime_exact_${face.id}_${styleHash}_$minuteBucket.png';
      final String backdropPath =
          '${Directory.systemTemp.path}/talktime_backdrop_${face.id}_$styleHash.png';

      final bool exactOk = await _captureBoundaryToFile(
        boundaryKey: _exactFaceBoundaryKey,
        outPath: exactPath,
      );

      final File backdropFile = File(backdropPath);
      bool backdropOk =
          backdropFile.existsSync() && backdropFile.lengthSync() > 0;
      if (!backdropOk) {
        backdropOk = await _captureBoundaryToFile(
          boundaryKey: _backdropFaceBoundaryKey,
          outPath: backdropPath,
        );
      }

      if (!exactOk && !backdropOk) return null;
      return ExportedWidgetBitmaps(
        exactFacePngPath: exactOk ? exactPath : '',
        backdropTemplatePngPath: backdropOk ? backdropPath : '',
      );
    } catch (_) {
      return null;
    }
  }

  Future<bool> _captureBoundaryToFile({
    required GlobalKey boundaryKey,
    required String outPath,
  }) async {
    try {
      final BuildContext? ctx = boundaryKey.currentContext;
      if (ctx == null) return false;
      final RenderObject? renderObject = ctx.findRenderObject();
      if (renderObject is! RenderRepaintBoundary) return false;
      if (renderObject.debugNeedsPaint || !renderObject.hasSize) return false;

      final ui.Image image = await renderObject.toImage(pixelRatio: 1.0);
      final ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (byteData == null) return false;

      final Uint8List pngBytes = byteData.buffer.asUint8List();
      final File outFile = File(outPath);
      await outFile.writeAsBytes(pngBytes, flush: true);
      return true;
    } catch (_) {
      return false;
    }
  }
}