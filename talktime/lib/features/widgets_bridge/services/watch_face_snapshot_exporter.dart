import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:talktime/core/theme/app_theme.dart';
import 'package:talktime/features/clock_engine/services/clock_service.dart';
import 'package:talktime/features/watch_faces/domain/watch_face_customization.dart';
import 'package:talktime/features/watch_faces/domain/watch_face_descriptor.dart';
import 'package:talktime/features/watch_faces/widgets/live_watch_face_view.dart';

/// Renders the exact Flutter [LiveWatchFaceView] artwork off-screen to a PNG
/// file so native Android & iOS home screen widgets match the in-app preview.
class WatchFaceSnapshotExporter {
  const WatchFaceSnapshotExporter();

  Future<String?> exportFaceTemplatePng({
    required WatchFaceDescriptor face,
    required WatchFaceCustomization customization,
    required bool use24HourFormat,
    required bool showDate,
    required bool darkTheme,
  }) async {
    try {
      final WidgetsBinding binding = WidgetsBinding.instance;
      if (binding.runtimeType.toString().contains('TestWidgetsFlutterBinding')) {
        return null;
      }

      final Iterable<ui.FlutterView> views = binding.platformDispatcher.views;
      if (views.isEmpty) return null;
      final ui.FlutterView flutterView = views.first;

      const double logicalSize = 300.0;
      const double pixelRatio = 2.0;

      final snapshot = const SystemClockService().buildSnapshot(
        timestamp: DateTime.now(),
        use24HourFormat: use24HourFormat,
        showSeconds: false,
        showDate: showDate,
        watchFaceName: face.name,
      );

      final Widget tree = MediaQuery(
        data: const MediaQueryData(
          size: Size(logicalSize, logicalSize),
          devicePixelRatio: pixelRatio,
        ),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Theme(
            data: AppTheme.build(
              brightness: darkTheme ? Brightness.dark : Brightness.light,
            ),
            child: Center(
              child: LiveWatchFaceView(
                snapshot: snapshot,
                face: face,
                dialDiameter: 288.0,
                showDigitalReadoutUnderAnalog: false,
                isFullScreen: true,
                showHands: false,
                backdropOnly: !face.isAnalog,
                customization: customization,
              ),
            ),
          ),
        ),
      );

      final RenderRepaintBoundary repaintBoundary = RenderRepaintBoundary();
      final RenderView renderView = RenderView(
        view: flutterView,
        child: RenderPositionedBox(
          alignment: Alignment.center,
          child: repaintBoundary,
        ),
        configuration: ViewConfiguration(
          logicalConstraints: BoxConstraints.tight(
            const Size(logicalSize, logicalSize),
          ),
          physicalConstraints: BoxConstraints.tight(
            const Size(logicalSize * pixelRatio, logicalSize * pixelRatio),
          ),
          devicePixelRatio: pixelRatio,
        ),
      );

      final PipelineOwner pipelineOwner = PipelineOwner();
      final BuildOwner buildOwner = BuildOwner(focusManager: FocusManager());

      pipelineOwner.rootNode = renderView;
      renderView.prepareInitialFrame();

      final RenderObjectToWidgetElement<RenderBox> rootElement =
          RenderObjectToWidgetAdapter<RenderBox>(
        container: repaintBoundary,
        child: tree,
      ).attachToRenderTree(buildOwner);

      buildOwner.buildScope(rootElement);
      buildOwner.finalizeTree();

      pipelineOwner.flushLayout();
      pipelineOwner.flushCompositingBits();
      pipelineOwner.flushPaint();

      final ui.Image image =
          await repaintBoundary.toImage(pixelRatio: pixelRatio);
      final ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (byteData == null) return null;

      final Uint8List pngBytes = byteData.buffer.asUint8List();
      final int styleHash = Object.hash(
        face.id,
        customization.customAccentColorValue,
        customization.customDialColorValue,
        customization.typographyStyle,
        darkTheme,
      );
      final File outFile = File(
        '${Directory.systemTemp.path}/talktime_widget_${face.id}_$styleHash.png',
      );
      await outFile.writeAsBytes(pngBytes, flush: true);
      return outFile.path;
    } catch (_) {
      return null;
    }
  }
}