/// Generated with GPT-6 Codex.
/// Renders the iOS layout matrix and saves visual checks under build/apple-layouts.
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_screenshot/golden_screenshot.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdfrx/pdfrx.dart';
import 'package:saber/components/canvas/image/editor_image.dart';
import 'package:saber/components/canvas/pencil_shader.dart';
import 'package:saber/components/monetization/monetization_ui.dart';
import 'package:saber/components/onboarding/opennote_onboarding_flow.dart';
import 'package:saber/components/theming/saber_theme.dart';
import 'package:saber/data/file_manager/file_manager.dart';
import 'package:saber/data/flavor_config.dart';
import 'package:saber/data/monetization/monetization_coordinator.dart';
import 'package:saber/data/prefs.dart';
import 'package:saber/i18n/strings.g.dart';
import 'package:saber/pages/editor/editor.dart';
import 'package:saber/pages/home/browse.dart';
import 'package:saber/pages/home/home.dart';

import '../screenshot_goldens_test.dart' show setupDemoFiles;
import '../utils/test_mock_channel_handlers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  BackgroundIsolateBinaryMessenger.ensureInitialized(
    ServicesBinding.rootIsolateToken!,
  );
  setupMockPathProvider();
  setupMockPrinting();
  FlavorConfig.setup();
  stows.sentryConsent.value = .granted;
  stows.platform.value = .iOS;
  setUpAll(() async {
    final library = await Directory.systemTemp.createTemp('opennote-layouts-');
    addTearDown(() => library.delete(recursive: true));
    await Directory('build/apple-layouts').create(recursive: true);
    await FileManager.init(
      documentsDirectory: library.path,
      shouldWatchRootDirectory: false,
    );
    await pdfrxFlutterInitialize();
    EditorImage.shouldLoadOutImmediately = true;
    await PencilShader.init();
    await setupDemoFiles();
    BrowsePage.overrideChildren = await FileManager.getChildrenOfDirectory('/');
    final document = pw.Document();
    document.addPage(
      pw.Page(
        build: (_) => pw.Center(
          child: pw.Text(
            'Opennote PDF import check',
            style: const pw.TextStyle(fontSize: 26),
          ),
        ),
      ),
    );
    await FileManager.getFile(
      '/Original.pdf',
    ).writeAsBytes(await document.save());
  });
  for (final (width, height, scale) in [
    (1024, 768, 1.0),
    (568, 320, 1.3),
    (600, 500, 1.2),
    (390, 844, 1.0),
    (320, 568, 1.6),
    (844, 390, 1.0),
    (768, 1024, 1.0),
    (375, 812, 2.0),
  ]) {
    for (final page in [
      'recent',
      'browse',
      'settings',
      'tour',
      'upgrade',
      'editor',
      if (width == 390 || width == 768) 'pdf',
    ]) {
      testGoldens('$width $page', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width.toDouble(), height.toDouble());
        addTearDown(tester.view.reset);
        final boundary = GlobalKey();
        final theme = SaberTheme.createThemeFromSeed(
          const Color(0xFF1D4ED8),
          width == 768 || width == 375 ? Brightness.dark : Brightness.light,
          TargetPlatform.iOS,
        );
        final pad = width > height
            ? const EdgeInsets.fromLTRB(44, 0, 44, 21)
            : width == 320
            ? const EdgeInsets.only(top: 20)
            : const EdgeInsets.only(top: 47, bottom: 34);
        final child = switch (page) {
          'tour' => const Scaffold(body: OpennoteOnboardingFlow()),
          'editor' => Editor(path: '/Metric Spaces Week 1'),
          'pdf' => Editor(
            path: '/PDF $width',
            pdfPath: FileManager.getFile('/Original.pdf').path,
          ),
          'upgrade' => Scaffold(
            body: SafeArea(
              child: OpennotePaywallSheet(
                paywallContext: PaywallContext.forTrigger(
                  PaywallTriggerContext.generalUpgrade,
                ),
              ),
            ),
          ),
          _ => HomePage(
            subpage: page,
            path: '',
            proBannerBuilder:
                MonetizationCoordinator.instance.buildHomeProBanner,
          ),
        };
        await tester.pumpWidget(
          RepaintBoundary(
            key: boundary,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: theme,
              builder: (context, app) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  padding: pad,
                  viewPadding: pad,
                  textScaler: TextScaler.linear(scale),
                ),
                child: app!,
              ),
              home: TranslationProvider(child: child),
            ),
          ),
        );
        await tester.pump();
        if (page == 'editor' || page == 'pdf') {
          final state = tester.state<EditorState>(find.byType(Editor));
          final bitmap = find.descendant(
            of: find.byType(PdfPageView),
            matching: find.byType(RawImage),
          );
          bool loaded() => page == 'pdf'
              ? bitmap.evaluate().isNotEmpty
              : state.coreInfo.filePath == '/Metric Spaces Week 1';
          for (var i = 0; i < 100 && !loaded(); i++) {
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 40)),
            );
            await tester.pump(const Duration(milliseconds: 40));
          }
          expect(loaded(), isTrue);
          state.cancelAutosaveAndMarkSaved();
        }
        await tester.loadAssets();
        await tester.pumpAndSettle();
        Future<void> save(String name) async {
          await expectLater(
            tester,
            meetsGuideline(labeledTapTargetGuideline),
            reason: '$width $name',
          );
          await expectLater(
            tester,
            meetsGuideline(iOSTapTargetGuideline),
            reason: '$width $name',
          );
          final output = await tester.runAsync(() async {
            final image =
                await (boundary.currentContext!.findRenderObject()
                        as RenderRepaintBoundary)
                    .toImage();
            try {
              final data = await image.toByteData(
                format: ui.ImageByteFormat.png,
              );
              return File(
                'build/apple-layouts/${width}_$name.png',
              ).writeAsBytes(data!.buffer.asUint8List());
            } finally {
              image.dispose();
            }
          });
          expect(output, isNotNull);
        }

        await save(page);
        if (page == 'tour') {
          for (int i = 1; i <= 3; i++) {
            await tester.tap(find.text(i == 1 ? 'Get Started' : 'Continue'));
            await tester.pumpAndSettle();
            await save('tour$i');
          }
        }
      });
    }
  }
}
