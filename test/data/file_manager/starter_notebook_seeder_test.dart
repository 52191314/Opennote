/// Modified with GPT-6 Codex.
/// 🤖 Generated wholely or partially with Claude Opus 4.6; Google Antigravity
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saber/components/canvas/_canvas_painter.dart';
import 'package:saber/components/canvas/_circle_stroke.dart';
import 'package:saber/components/canvas/_rectangle_stroke.dart';
import 'package:saber/components/canvas/_stroke.dart';
import 'package:saber/components/canvas/_tape_stroke.dart';
import 'package:saber/components/home/no_files.dart';
import 'package:saber/components/home/welcome.dart';
import 'package:saber/data/editor/editor_core_info.dart';
import 'package:saber/data/file_manager/file_manager.dart';
import 'package:saber/data/file_manager/note_paths.dart';
import 'package:saber/data/file_manager/starter_notebook_seeder.dart';
import 'package:saber/data/flavor_config.dart';
import 'package:saber/data/prefs.dart';
import 'package:saber/data/sync/icloud_sync_service.dart';
import 'package:saber/i18n/strings.g.dart';
import 'package:saber/pages/home/home.dart';
import 'package:sbn/canvas_background_pattern.dart';

import '../../utils/test_mock_channel_handlers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDocsDir;

  setUpAll(() async {
    FlavorConfig.setup();
    setupMockPathProvider();
    LocaleSettings.setLocale(AppLocale.en);
    stows.sentryConsent.value = .granted;
  });

  setUp(() async {
    tempDocsDir = await Directory.systemTemp.createTemp('opennote_starter_');
    await FileManager.init(
      documentsDirectory: tempDocsDir.path,
      shouldWatchRootDirectory: false,
    );
    stows.recentFiles.value = [];
    StarterNotebookSeeder.resetForTesting();
    ICloudSyncService.resetInstanceForTesting();
  });

  tearDown(() async {
    ICloudSyncService.resetInstanceForTesting();
    StarterNotebookSeeder.resetForTesting();
    if (tempDocsDir.existsSync()) {
      await tempDocsDir.delete(recursive: true);
    }
  });

  group('StarterNotebookSeeder', () {
    test(
      'seeds a genuinely valid .sbn2 starter notebook with Study Tape and smart-shape sandbox',
      () async {
        final seededPath = await StarterNotebookSeeder.seedIfFirstRun(
          allowInTests: true,
        );

        expect(seededPath, StarterNotebookSeeder.starterNotePath);
        expect(StarterNotebookSeeder.starterNotebookSeeded.value, isTrue);

        final file = FileManager.getFile(StarterNotebookSeeder.starterFilePath);
        expect(file.existsSync(), isTrue);
        expect(file.lengthSync(), greaterThan(100));

        final loaded = await EditorCoreInfo.loadFromFilePath(
          StarterNotebookSeeder.starterNotePath,
        );
        addTearDown(loaded.dispose);

        expect(loaded.readOnly, isFalse);
        expect(loaded.isInfiniteCanvas, isFalse);
        expect(loaded.backgroundPattern, CanvasBackgroundPattern.dots);
        expect(loaded.pages, hasLength(2));
        expect(loaded.pages[1].isEmpty, isTrue);

        final page = loaded.pages.first;
        final plainText = page.quill.controller.document.toPlainText();
        expect(plainText, contains('Welcome to Opennote'));
        expect(plainText, contains('Study Tape'));
        expect(plainText, contains('Smart-Shape Sandbox'));

        final strokes = page.strokes;
        expect(strokes, isNotEmpty);

        final tapeStrokes = strokes.whereType<TapeStroke>().toList();
        expect(tapeStrokes, hasLength(1));
        expect(tapeStrokes.single.isConcealed, isTrue);
        expect(tapeStrokes.single.pattern, TapePattern.stripes);

        final tape = tapeStrokes.single;
        expect(
          strokes.last,
          same(tape),
          reason: 'Tape must stay over ink after loading',
        );
        final ink = strokes.firstWhere((s) => s.toolId == .ballpointPen);
        page.insertStroke(ink.copy());
        expect(
          page.strokes.last,
          same(tape),
          reason: 'New ink belongs under tape',
        );

        Future<List<int>> paintStrip(List<Stroke> visible) async {
          final recorder = ui.PictureRecorder();
          final rect = tape.rect;
          final canvas = Canvas(recorder)..translate(-rect.left, -rect.top);
          CanvasPainter(
            page: page,
            pageIndex: 0,
            totalPages: 1,
            strokes: visible,
            laserStrokes: const [],
            currentStroke: null,
            currentSelection: null,
            primaryColor: Colors.blue,
            currentScale: 1,
            showPageIndicator: false,
            defaultTextStyle: const TextStyle(),
          ).paint(canvas, page.size);
          final picture = recorder.endRecording();
          final image = await picture.toImage(
            rect.width.toInt(),
            rect.height.toInt(),
          );
          picture.dispose();
          final bytes = await image.toByteData();
          image.dispose();
          return bytes!.buffer.asUint8List();
        }

        final covered = await paintStrip([tape]);
        expect(listEquals(covered, await paintStrip(page.strokes)), isTrue);
        tape.toggleConceal();
        expect(
          listEquals(await paintStrip([tape]), await paintStrip(page.strokes)),
          isFalse,
        );
        tape.toggleConceal();

        final rectStrokes = strokes.whereType<RectangleStroke>().toList();
        expect(rectStrokes, hasLength(1));
        expect(rectStrokes.single.lineStyle, LineStyle.dashed);

        final circleStrokes = strokes.whereType<CircleStroke>().toList();
        expect(circleStrokes, hasLength(1));

        final freehandStrokes = strokes
            .where(
              (s) =>
                  s is! TapeStroke &&
                  s is! RectangleStroke &&
                  s is! CircleStroke,
            )
            .toList();
        expect(freehandStrokes.length, greaterThanOrEqualTo(4));
      },
    );

    test(
      'does not re-seed after the starter notebook is deleted by the user',
      () async {
        final first = await StarterNotebookSeeder.seedIfFirstRun(
          allowInTests: true,
        );
        expect(first, StarterNotebookSeeder.starterNotePath);

        final file = FileManager.getFile(StarterNotebookSeeder.starterFilePath);
        expect(file.existsSync(), isTrue);
        await file.delete();
        expect(file.existsSync(), isFalse);

        final second = await StarterNotebookSeeder.seedIfFirstRun(
          allowInTests: true,
        );
        expect(second, isNull);
        expect(file.existsSync(), isFalse);
      },
    );

    test(
      'skips seeding when the library already has existing notebooks',
      () async {
        await FileManager.writeFile(
          '/Existing Note${NotePaths.extension}',
          StarterNotebookSeeder.serializeStarterNotebook(
            filePath: '/Existing Note',
          ),
          awaitWrite: true,
          alsoUpload: false,
        );

        final seeded = await StarterNotebookSeeder.seedIfFirstRun(
          allowInTests: true,
        );
        expect(seeded, isNull);
        expect(StarterNotebookSeeder.starterNotebookSeeded.value, isTrue);
        expect(
          FileManager.getFile(
            StarterNotebookSeeder.starterFilePath,
          ).existsSync(),
          isFalse,
        );
      },
    );

    test(
      'seedIfFirstRun safely no-ops during widget tests by default',
      () async {
        final seeded = await StarterNotebookSeeder.seedIfFirstRun();
        expect(seeded, isNull);
        expect(StarterNotebookSeeder.starterNotebookSeeded.value, isFalse);
      },
    );

    test(
      'createStarterNotebookNow creates on demand even after prior deletion and supports subfolders',
      () async {
        StarterNotebookSeeder.starterNotebookSeeded.value = true;

        final rootPath = await StarterNotebookSeeder.createStarterNotebookNow();
        expect(rootPath, StarterNotebookSeeder.starterNotePath);
        expect(
          FileManager.getFile(
            StarterNotebookSeeder.starterFilePath,
          ).existsSync(),
          isTrue,
        );

        final folderPath = await StarterNotebookSeeder.createStarterNotebookNow(
          directory: '/Study',
        );
        expect(folderPath, '/Study/Welcome to Opennote');
        expect(
          FileManager.getFile(
            '/Study/Welcome to Opennote${NotePaths.extension}',
          ).existsSync(),
          isTrue,
        );
      },
    );
  });

  group('Empty states and Home iCloud status pill', () {
    Widget wrapWithApp(
      Widget child, {
      TargetPlatform platform = TargetPlatform.iOS,
    }) {
      return TranslationProvider(
        child: MaterialApp(
          theme: ThemeData.light(
            useMaterial3: true,
          ).copyWith(platform: platform),
          home: Scaffold(body: child),
        ),
      );
    }

    testWidgets(
      'Welcome renders Try Interactive Starter Guide button and fires callback',
      (tester) async {
        var starterTapped = false;

        await tester.pumpWidget(
          wrapWithApp(
            SingleChildScrollView(
              child: Welcome(onOpenStarterGuide: () => starterTapped = true),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final cta = find.byKey(const ValueKey('welcome-starter-guide-cta'));
        expect(cta, findsOneWidget);
        expect(find.text('Try Interactive Starter Guide'), findsOneWidget);

        await tester.tap(cta);
        await tester.pump();
        expect(starterTapped, isTrue);
      },
    );

    testWidgets(
      'NoFiles renders Try Interactive Starter Guide button and creates guide in directory',
      (tester) async {
        await tester.pumpWidget(
          wrapWithApp(
            const SingleChildScrollView(
              child: NoFiles(currentPath: '/Physics'),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final cta = find.byKey(const ValueKey('no-files-starter-guide-cta'));
        expect(cta, findsOneWidget);

        await tester.runAsync(() async {
          await tester.tap(cta);
          await Future<void>.delayed(const Duration(milliseconds: 80));
        });
        await tester.pump();

        expect(
          FileManager.getFile(
            '/Physics/Welcome to Opennote${NotePaths.extension}',
          ).existsSync(),
          isTrue,
        );
      },
    );

    testWidgets(
      'HomePage displays subtle >=44pt iCloud Sync status pill on iOS when enabled',
      (tester) async {
        const mockChannel = MethodChannel('com.opennote.app/icloud_sync_test');
        var syncNowCalls = 0;

        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(mockChannel, (call) async {
              switch (call.method) {
                case 'isAvailable':
                  return <String, Object?>{
                    'available': true,
                    'containerPath': tempDocsDir.path,
                    'accountStatus': 'available',
                  };
                case 'syncNow':
                  syncNowCalls++;
                  return <String, Object?>{
                    'ok': true,
                    'uploadedCount': 1,
                    'downloadedCount': 0,
                    'conflictCount': 0,
                    'syncedAt': DateTime.now().toUtc().toIso8601String(),
                  };
                default:
                  return null;
              }
            });
        addTearDown(() {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(mockChannel, null);
        });

        final service = ICloudSyncService(
          channel: mockChannel,
          isApplePlatform: true,
        );
        ICloudSyncService.setInstanceForTesting(service);
        await service.setEnabled(true, syncImmediately: true);

        await tester.pumpWidget(
          TranslationProvider(
            child: MaterialApp(
              theme: ThemeData.light(
                useMaterial3: true,
              ).copyWith(platform: TargetPlatform.iOS),
              home: const HomePage(subpage: HomePage.recentSubpage, path: ''),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final pillFinder = find.byKey(
          const ValueKey('icloud-home-status-pill'),
        );
        expect(pillFinder, findsOneWidget);
        expect(find.textContaining('iCloud Synced'), findsOneWidget);
        expect(tester.getSize(pillFinder).height, greaterThanOrEqualTo(44));

        await tester.tap(pillFinder);
        await tester.pumpAndSettle();
        expect(syncNowCalls, greaterThanOrEqualTo(2));
      },
    );

    testWidgets('HomePage hides iCloud status pill on Android', (tester) async {
      const mockChannel = MethodChannel(
        'com.opennote.app/icloud_sync_test_android',
      );
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(mockChannel, (call) async {
            if (call.method == 'isAvailable') {
              return <String, Object?>{
                'available': true,
                'containerPath': tempDocsDir.path,
                'accountStatus': 'available',
              };
            }
            return null;
          });
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(mockChannel, null);
      });

      final service = ICloudSyncService(
        channel: mockChannel,
        isApplePlatform: true,
      );
      ICloudSyncService.setInstanceForTesting(service);
      await service.setEnabled(true);

      await tester.pumpWidget(
        TranslationProvider(
          child: MaterialApp(
            theme: ThemeData.light(
              useMaterial3: true,
            ).copyWith(platform: TargetPlatform.android),
            home: const HomePage(subpage: HomePage.recentSubpage, path: ''),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('icloud-home-status-pill')),
        findsNothing,
      );
    });
  });
}
