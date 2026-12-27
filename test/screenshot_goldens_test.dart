/// Modified with GPT-6 Codex.
/// 🤖 Generated wholely or partially with Google Antigravity
library;

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_screenshot/golden_screenshot.dart';
import 'package:saber/components/canvas/pencil_shader.dart';
import 'package:saber/components/home/syncing_button.dart';
import 'package:saber/components/settings/nextcloud_profile.dart';
import 'package:saber/components/theming/saber_theme.dart';
import 'package:saber/data/file_manager/file_manager.dart';
import 'package:saber/data/flavor_config.dart';
import 'package:saber/data/locales.dart';
import 'package:saber/data/prefs.dart';
import 'package:saber/data/sentry/sentry_init.dart';
import 'package:saber/i18n/strings.g.dart';
import 'package:saber/pages/editor/editor.dart';
import 'package:saber/pages/home/home.dart';
import 'package:saber/pages/user/login.dart';

import 'utils/test_mock_channel_handlers.dart';
import 'utils/test_user.dart';

Future<void> setupDemoFiles() async {
  const demoFiles = <String>[
    // These files will be at the top of recent files
    '/Annotate images and diagrams.sbn2',
    '/Golden ratio.sbn2',
    '/Import PDFs.sbn2',
    '/Metric Spaces Week 1.sbn2',
    '/You can type notes too!.sbn2',
  ];
  final fillerFiles = <String>[];
  await Future.wait(
    Directory('test/demo_notes/').listSync().whereType<File>().map((
      file,
    ) async {
      /// The file name starting with a slash
      final fileName = file.path.substring(file.path.lastIndexOf('/'));
      if (fileName.endsWith('.sbn2') || fileName.endsWith('.sbn')) {
        if (!demoFiles.contains(fileName)) fillerFiles.add(fileName);
      }
      final bytes = await file.readAsBytes();
      final dstFile = FileManager.getFile(fileName);
      await dstFile.create(recursive: true);
      return dstFile.writeAsBytes(bytes);
    }),
  );
  stows.recentFiles.value = [...demoFiles, ...fillerFiles..sort()];
}

void main() {
  group('Screenshots:', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    BackgroundIsolateBinaryMessenger.ensureInitialized(
      ServicesBinding.rootIsolateToken!,
    );

    setupMockPathProvider();
    setupMockPrinting();
    disableSentryForTesting();

    FlavorConfig.setup();
    SyncingButton.debugForceButtonActive = true;

    stows.lastStorageQuota.value = TestUser.getQuota();
    stows.username.value = 'Alex';
    stows.sentryConsent.value = .granted;

    setUpAll(() async {
      final demoLibrary = await Directory.systemTemp.createTemp(
        'opennote-screenshots-',
      );
      addTearDown(() => demoLibrary.delete(recursive: true));
      await Future.wait([
        FileManager.init(
          documentsDirectory: demoLibrary.path,
          shouldWatchRootDirectory: false,
        ),
        PencilShader.init(),
      ]);
      await setupDemoFiles();
    });

    const seedColor = Color(0xFF0073E5);
    final materialTheme = SaberTheme.createThemeFromSeed(
      seedColor,
      .light,
      .android,
    );
    final cupertinoTheme = SaberTheme.createThemeFromSeed(
      seedColor,
      .light,
      .iOS,
    );

    _screenshot(
      materialTheme: materialTheme,
      cupertinoTheme: cupertinoTheme,
      goldenFileName: '1_home',
      child: const HomePage(subpage: HomePage.recentSubpage, path: ''),
    );
    _screenshot(
      materialTheme: materialTheme,
      cupertinoTheme: cupertinoTheme,
      goldenFileName: '2_editor',
      child: Editor(path: '/Metric Spaces Week 1'),
    );
    _screenshot(
      materialTheme: materialTheme,
      cupertinoTheme: cupertinoTheme,
      goldenFileName: '3_login',
      child: const NcLoginPage(forceAppBarLeading: true),
    );
    _screenshot(
      materialTheme: materialTheme,
      cupertinoTheme: cupertinoTheme,
      goldenFileName: '4_settings',
      child: const HomePage(subpage: HomePage.settingsSubpage, path: ''),
    );
  });
}

void _screenshot({
  ScreenshotFrameColors? frameColors,
  required ThemeData materialTheme,
  required ThemeData cupertinoTheme,
  required String goldenFileName,
  required Widget child,
}) {
  /// These locales aren't supported by my InterNotoSansHybrid font:
  /// https://github.com/adil192/inter-noto-hybrid
  const localesWithNoFonts = {'ja', 'zh-Hans-CN', 'zh-Hant-TW'};

  /// These locales are supported by InterNotoSansHybrid but not
  /// Apple fonts.
  const localesWithOnlyMaterialFonts = {'ar', 'fa', 'he', 'th'};

  const allScreenshots = bool.fromEnvironment('ALL_SCREENSHOTS');
  final localeDeviceMatrix = allScreenshots
      ? {
          // for english, do all mobile devices
          for (final goldenDevice in [
            GoldenScreenshotDevices.androidPhone,
            GoldenScreenshotDevices.androidTablet,
            GoldenScreenshotDevices.iphone,
            GoldenScreenshotDevices.ipad,
          ])
            ('en', goldenDevice),
          // for other locales (except those with font issues)
          // create screenshots for android only
          for (final locale in localeNames.keys)
            if (!localesWithNoFonts.contains(locale)) ...[
              (locale, GoldenScreenshotDevices.androidTablet),
              (locale, GoldenScreenshotDevices.androidPhone),
            ],
        }
      : {
          // limited screenshots are used to speed up tests
          ('en', GoldenScreenshotDevices.iphone),
          ('en', GoldenScreenshotDevices.androidPhone),
        };

  group(goldenFileName, () {
    for (final (localeCode, goldenDevice) in localeDeviceMatrix) {
      testGoldens('for ${goldenDevice.name} in $localeCode', (tester) async {
        final device = goldenDevice.device;
        stows.platform.value = device.platform;
        await tester.runAsync(() => LocaleSettings.setLocaleRaw(localeCode));

        if (goldenFileName == '4_settings') {
          NextcloudProfile.forceLoginStep = .done;
          addTearDown(() => NextcloudProfile.forceLoginStep = null);
        }

        var theme = switch (device.platform) {
          .iOS || .macOS => cupertinoTheme,
          _ => materialTheme,
        };
        if (localesWithOnlyMaterialFonts.contains(localeCode)) {
          theme = theme.copyWith(textTheme: materialTheme.textTheme);
        }

        final widget = ScreenshotApp.withConditionalTitlebar(
          theme: theme,
          device: device,
          frameColors: frameColors,
          title: 'Opennote',
          home: TranslationProvider(child: child),
        );
        if (goldenDevice == GoldenScreenshotDevices.ipad && child is HomePage) {
          await tester.runAsync(() async {
            await tester.pumpWidget(widget);
            final sidebarNote = find.byKey(
              const ValueKey('note-Metric Spaces Week 1'),
            );
            for (var i = 0; i < 50; i++) {
              await Future<void>.delayed(const Duration(milliseconds: 20));
              await tester.pump();
              if (sidebarNote.evaluate().isNotEmpty) break;
            }
            expect(sidebarNote, findsOneWidget);
          });
        } else {
          await tester.pumpWidget(widget);
        }
        await tester.pump();

        for (final editorState in tester.stateList<EditorState>(
          find.byType(Editor),
        )) {
          // Wait for the editor to load
          for (var i = 0; editorState.coreInfo.isEmpty && i < 100; i++) {
            await tester.runAsync(
              () => Future.delayed(const Duration(milliseconds: 100)),
            );
          }
          expect(
            editorState.coreInfo.isEmpty,
            isFalse,
            reason: 'The demo notebook must load before capture.',
          );
          await tester.pump();
        }

        await tester.pump(const Duration(seconds: 6));
        await tester.loadAssets();
        await tester.pumpAndSettle();

        await tester.expectScreenshot(
          device,
          goldenFileName,
          langCode: switch (localeCode) {
            'en' => 'en-US',
            _ => localeCode,
          },
        );
      });
    }
  });
}
