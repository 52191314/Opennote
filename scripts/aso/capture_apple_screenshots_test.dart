/// Generated with GPT-6 Codex.
///
/// Run with flutter test --no-pub scripts/aso/capture_apple_screenshots_test.dart.
/// Creates RGB PNGs of actual Opennote widgets in build/appstore.
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_screenshot/golden_screenshot.dart';
import 'package:image/image.dart' as img;
import 'package:saber/components/canvas/pencil_shader.dart';
import 'package:saber/components/theming/saber_theme.dart';
import 'package:saber/components/toolbar/opennote_header_bar.dart';
import 'package:saber/data/file_manager/file_manager.dart';
import 'package:saber/data/file_manager/starter_notebook_seeder.dart';
import 'package:saber/data/flavor_config.dart';
import 'package:saber/data/prefs.dart';
import 'package:saber/i18n/strings.g.dart';
import 'package:saber/pages/editor/editor.dart';
import 'package:saber/pages/home/home.dart';

import '../../test/screenshot_goldens_test.dart' show setupDemoFiles;
import '../../test/utils/test_mock_channel_handlers.dart';

const _scenes = {
  '01_handwriting': '/Metric Spaces Week 1',
  '02_library': null,
  '03_geometry': '/Golden ratio',
  '04_study_tape': StarterNotebookSeeder.starterNotePath,
  '05_templates': '/Metric Spaces Week 1',
  '06_diagrams': '/CM Welcome Back',
  '07_dark_mode': '/Metric Spaces Week 1',
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  BackgroundIsolateBinaryMessenger.ensureInitialized(
    ServicesBinding.rootIsolateToken!,
  );
  setupMockPathProvider();
  setupMockPrinting();
  FlavorConfig.setup();
  stows.platform.value = .iOS;
  stows.sentryConsent.value = .granted;

  setUpAll(() async {
    final library = await Directory.systemTemp.createTemp('opennote-capture-');
    addTearDown(() => library.delete(recursive: true));
    await FileManager.init(
      documentsDirectory: library.path,
      shouldWatchRootDirectory: false,
    );
    await PencilShader.init();
    await StarterNotebookSeeder.createStarterNotebookNow();
    await setupDemoFiles();
  });

  for (final (device, width, height) in [
    (GoldenScreenshotDevices.iphone, 1320, 2868),
    (GoldenScreenshotDevices.ipad, 2064, 2752),
  ]) {
    for (final scene in _scenes.entries) {
      testGoldens('${device.name} ${scene.key}', (tester) async {
        final path = scene.value;
        final theme = SaberTheme.createThemeFromSeed(
          const Color(0xFF0073E5),
          scene.key == '07_dark_mode' ? .dark : .light,
          .iOS,
        );
        await tester.pumpWidget(
          ScreenshotApp(
            device: device.device,
            theme: theme,
            home: const SizedBox.shrink(),
          ),
        );
        await tester.loadAssets(alsoLoadTheseFonts: const ['Neucha']);
        final app = ScreenshotApp(
          device: device.device,
          theme: theme,
          home: TranslationProvider(
            child: path == null
                ? const HomePage(subpage: HomePage.recentSubpage, path: '')
                : Editor(path: path),
          ),
        );
        if (path == null) {
          await tester.runAsync(() async {
            await tester.pumpWidget(app);
            final note = device == GoldenScreenshotDevices.ipad
                ? find.byKey(const ValueKey('note-Metric Spaces Week 1'))
                : find.text('Metric Spaces Week 1');
            for (var i = 0; i < 100 && note.evaluate().isEmpty; i++) {
              await Future<void>.delayed(const Duration(milliseconds: 25));
              await tester.pump();
            }
            expect(note, findsWidgets);
          });
        } else {
          await tester.pumpWidget(app);
        }
        await tester.pump();
        if (path != null) {
          final editor = tester.state<EditorState>(find.byType(Editor));
          for (var i = 0; i < 100 && editor.coreInfo.isEmpty; i++) {
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 25)),
            );
            await tester.pump();
          }
          expect(editor.coreInfo.filePath, path);
          expect(editor.coreInfo.isEmpty, isFalse);
          if (scene.key == '05_templates') {
            tester
                .widget<OpennoteHeaderBar>(find.byType(OpennoteHeaderBar))
                .onInsertPage();
            await tester.pump();
          }
        } else {
          expect(find.text('Metric Spaces Week 1'), findsWidgets);
        }
        await tester.loadAssets();
        await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 6));
        await tester.pumpAndSettle();
        await tester.runAsync(() async {
          final frame = await captureImage(
            tester.element(find.byType(MaterialApp)),
          );
          try {
            expect((frame.width, frame.height), (width, height));
            final raw = await frame.toByteData(
              format: ui.ImageByteFormat.rawRgba,
            );
            final rgb = img.Image.fromBytes(
              width: width,
              height: height,
              bytes: raw!.buffer,
              bytesOffset: raw.offsetInBytes,
              numChannels: 4,
            ).convert(numChannels: 3);
            final png = img.encodePng(rgb, level: 4);
            expect(png[25], 2);
            final output = File(
              'build/appstore/${device.name}/${scene.key}.png',
            );
            await output.parent.create(recursive: true);
            await output.writeAsBytes(png);
          } finally {
            frame.dispose();
          }
        });
      });
    }
  }
}
