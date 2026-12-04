/// 🤖 Generated wholely or partially with Google Antigravity
library;

import 'dart:io';

import 'package:defer_pointer/defer_pointer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart' show QuillEditor;
import 'package:flutter_test/flutter_test.dart';
import 'package:perfect_freehand/perfect_freehand.dart';
import 'package:saber/components/canvas/_canvas_background_painter.dart';
import 'package:saber/components/canvas/_canvas_painter.dart';
import 'package:saber/components/canvas/_stroke.dart';
import 'package:saber/components/canvas/canvas_image.dart';
import 'package:saber/components/canvas/canvas_preview.dart';
import 'package:saber/components/canvas/image/editor_image.dart';
import 'package:saber/components/canvas/inner_canvas.dart';
import 'package:saber/components/canvas/lasso_callout_menu.dart';
import 'package:saber/components/editor/page_grid/page_thumbnail_card.dart';
import 'package:saber/data/editor/canvas_mode_conversion.dart';
import 'package:saber/data/editor/editor_core_info.dart';
import 'package:saber/data/editor/page.dart';
import 'package:saber/data/flavor_config.dart';
import 'package:saber/data/prefs.dart';
import 'package:saber/data/tools/select.dart';
import 'package:saber/i18n/strings.g.dart';
import 'package:sbn/tool_id.dart';

Widget _wrapApp(Widget child, {ThemeData? theme}) {
  return TranslationProvider(
    child: MaterialApp(
      theme: theme,
      home: Scaffold(
        body: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: 0,
          maxWidth: double.infinity,
          minHeight: 0,
          maxHeight: double.infinity,
          child: child,
        ),
      ),
    ),
  );
}

StickyNoteImage _stickyNote({
  required EditorCoreInfo coreInfo,
  required EditorPage page,
  required Rect dstRect,
  required String text,
}) {
  return StickyNoteImage(
    id: coreInfo.nextImageId++,
    assetCache: coreInfo.assetCache,
    color: const Color(0xFFFFF59D),
    text: text,
    pageIndex: 0,
    pageSize: page.size,
    onMoveImage: null,
    onDeleteImage: null,
    onMiscChange: null,
    dstRect: dstRect,
    srcRect: const Rect.fromLTWH(0, 0, 200, 200),
    naturalSize: const Size(200, 200),
  );
}

Stroke _sampleStroke(EditorPage page) {
  return Stroke(
      color: Colors.black,
      pressureEnabled: false,
      options: StrokeOptions(size: 4, isComplete: true),
      pageIndex: 0,
      page: page,
      toolId: ToolId.fountainPen,
    )
    ..addPoint(const Offset(100, 120))
    ..addPoint(const Offset(240, 180));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late bool previousLoadOutImmediately;
  late bool previousAutoInvert;

  setUpAll(() {
    FlavorConfig.setup();
    previousLoadOutImmediately = EditorImage.shouldLoadOutImmediately;
    EditorImage.shouldLoadOutImmediately = true;
    previousAutoInvert = stows.editorAutoInvert.value;
  });

  tearDownAll(() {
    EditorImage.shouldLoadOutImmediately = previousLoadOutImmediately;
    stows.editorAutoInvert.value = previousAutoInvert;
  });

  group('InnerCanvas infinite-canvas clipping & unbounded Quill layout', () {
    testWidgets(
      'infinite canvas does not hard-clip shifted QuillEditor or off-origin StickyNoteImage',
      (tester) async {
        final coreInfo = EditorCoreInfo(filePath: '/infinite_clip_test')
          ..isInfiniteCanvas = true;
        final page = EditorPage(size: const Size(1000, 1400));
        coreInfo.pages = [page];
        addTearDown(coreInfo.dispose);
        page.quill.controller.document.insert(0, 'Infinite Canvas Note');
        page.textContentOffset = const Offset(1200, 1600);
        page.images.add(
          _stickyNote(
            coreInfo: coreInfo,
            page: page,
            dstRect: const Rect.fromLTWH(1300, 1700, 200, 200),
            text: 'Far Sticky Note',
          ),
        );

        await tester.pumpWidget(
          _wrapApp(
            InnerCanvas(
              pageIndex: 0,
              width: 1000,
              height: 1400,
              coreInfo: coreInfo,
              currentStroke: null,
              currentStrokeDetectedShape: null,
              currentSelection: null,
              currentToolIsSelect: false,
              currentScale: 1.0,
            ),
          ),
        );
        await tester.pump();

        final outerStack = tester.widget<Stack>(
          find
              .descendant(
                of: find.byType(InnerCanvas),
                matching: find.byType(Stack),
              )
              .first,
        );
        final deferredStack = tester.widget<Stack>(
          find
              .descendant(
                of: find.byType(DeferredPointerHandler),
                matching: find.byType(Stack),
              )
              .first,
        );
        expect(
          outerStack.clipBehavior,
          equals(Clip.none),
          reason:
              'Infinite canvas outer Stack must use Clip.none so shifted Quill text is never hard-clipped',
        );
        expect(
          deferredStack.clipBehavior,
          equals(Clip.none),
          reason:
              'Infinite canvas DeferredPointerHandler Stack must use Clip.none so off-origin sticky notes are never hard-clipped',
        );

        final quillTopLeft = tester.getTopLeft(find.byType(QuillEditor));
        expect(quillTopLeft.dx, closeTo(1200, 1.0));
        expect(quillTopLeft.dy, closeTo(1600, 1.0));
        expect(
          find.textContaining('Infinite Canvas Note', findRichText: true),
          findsOneWidget,
        );
        expect(find.text('Far Sticky Note'), findsOneWidget);
        final stickyTopLeft = tester.getTopLeft(find.byType(CanvasImage));
        expect(stickyTopLeft.dx, closeTo(1300, 1.0));
        expect(stickyTopLeft.dy, closeTo(1700, 1.0));
      },
    );

    testWidgets(
      'infinite canvas allows QuillEditor to expand past 1400px height while paged mode stays bounded',
      (tester) async {
        final longText = List.generate(80, (i) => 'Line $i text').join('\n');

        final infiniteCoreInfo = EditorCoreInfo(filePath: '/infinite_tall_text')
          ..isInfiniteCanvas = true;
        final infinitePage = EditorPage(size: const Size(1000, 1400));
        infinitePage.quill.controller.document.insert(0, longText);
        infiniteCoreInfo.pages = [infinitePage];

        final pagedCoreInfo = EditorCoreInfo(filePath: '/paged_tall_text')
          ..isInfiniteCanvas = false;
        final pagedPage = EditorPage(size: const Size(1000, 1400));
        pagedPage.quill.controller.document.insert(0, longText);
        pagedCoreInfo.pages = [pagedPage];

        addTearDown(() {
          infiniteCoreInfo.dispose();
          pagedCoreInfo.dispose();
        });

        await tester.pumpWidget(
          _wrapApp(
            InnerCanvas(
              pageIndex: 0,
              width: 1000,
              height: 1400,
              coreInfo: infiniteCoreInfo,
              currentStroke: null,
              currentStrokeDetectedShape: null,
              currentSelection: null,
              currentToolIsSelect: false,
              currentScale: 1.0,
            ),
          ),
        );
        await tester.pump();

        final infiniteEditor = tester.widget<QuillEditor>(
          find.byType(QuillEditor),
        );
        expect(infiniteEditor.config.expands, isFalse);
        expect(infiniteEditor.config.minHeight, equals(1400.0));
        final infiniteHeight = tester.getSize(find.byType(QuillEditor)).height;
        expect(
          infiniteHeight,
          greaterThan(1400.0),
          reason:
              'Infinite canvas QuillEditor must expand beyond initial page height for long text',
        );

        await tester.pumpWidget(
          _wrapApp(
            InnerCanvas(
              pageIndex: 0,
              width: 1000,
              height: 1400,
              coreInfo: pagedCoreInfo,
              currentStroke: null,
              currentStrokeDetectedShape: null,
              currentSelection: null,
              currentToolIsSelect: false,
              currentScale: 1.0,
            ),
          ),
        );
        await tester.pump();

        final pagedEditor = tester.widget<QuillEditor>(
          find.byType(QuillEditor),
        );
        expect(pagedEditor.config.expands, isTrue);
        expect(pagedEditor.config.minHeight, isNull);
        expect(tester.getSize(find.byType(QuillEditor)).height, equals(1400.0));

        final deferredStack = tester.widget<Stack>(
          find
              .descendant(
                of: find.byType(DeferredPointerHandler),
                matching: find.byType(Stack),
              )
              .first,
        );
        expect(deferredStack.clipBehavior, equals(Clip.hardEdge));
      },
    );
  });

  group('InnerCanvas layer-tree decoupling & Z-order invariants', () {
    testWidgets(
      'decouples QuillEditor and backgroundImage from DeferredPointerHandler while preserving Z-order and CanvasPainter foreground blending',
      (tester) async {
        final coreInfo = EditorCoreInfo(filePath: '/zorder_test');
        final page = EditorPage(size: const Size(1000, 1400));
        coreInfo.pages = [page];
        addTearDown(coreInfo.dispose);

        page.quill.controller.document.insert(0, 'Z-Order Text');
        page.backgroundImage = _stickyNote(
          coreInfo: coreInfo,
          page: page,
          dstRect: const Rect.fromLTWH(0, 0, 1000, 1400),
          text: 'Background Image',
        );
        final foregroundNote = _stickyNote(
          coreInfo: coreInfo,
          page: page,
          dstRect: const Rect.fromLTWH(200, 200, 200, 200),
          text: 'Foreground Sticky',
        );
        page.images.add(foregroundNote);

        final selectionPath = Path()
          ..addRect(const Rect.fromLTWH(100, 150, 200, 120));
        final selection = SelectResult(
          pageIndex: 0,
          strokes: const [],
          images: [foregroundNote],
          path: selectionPath,
        );

        await tester.pumpWidget(
          _wrapApp(
            InnerCanvas(
              pageIndex: 0,
              width: 1000,
              height: 1400,
              coreInfo: coreInfo,
              currentStroke: null,
              currentStrokeDetectedShape: null,
              currentSelection: selection,
              isDoneSelecting: true,
              onCutSelection: () {},
              onCopySelection: () {},
              onDeleteSelection: () {},
              currentToolIsSelect: true,
              currentScale: 1.0,
            ),
          ),
        );
        await tester.pump();

        expect(
          find.descendant(
            of: find.byType(DeferredPointerHandler),
            matching: find.byType(QuillEditor),
          ),
          findsNothing,
          reason:
              'QuillEditor must stay outside DeferredPointerHandler so defer_pointer repaints do not dirty text layers',
        );
        expect(
          find.descendant(
            of: find.byType(DeferredPointerHandler),
            matching: find.byWidgetPredicate(
              (widget) => widget is CanvasImage && widget.isBackground,
            ),
          ),
          findsNothing,
          reason: 'Background image does not use DeferPointer handles',
        );
        expect(
          find.descendant(
            of: find.byType(DeferredPointerHandler),
            matching: find.byWidgetPredicate(
              (widget) => widget is CanvasImage && !widget.isBackground,
            ),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byType(DeferredPointerHandler),
            matching: find.byType(LassoCalloutMenu),
          ),
          findsOneWidget,
        );

        final outerCustomPaint = tester.widget<CustomPaint>(
          find
              .descendant(
                of: find.byType(InnerCanvas),
                matching: find.byWidgetPredicate(
                  (widget) =>
                      widget is CustomPaint &&
                      widget.foregroundPainter is CanvasPainter,
                ),
              )
              .first,
        );
        expect(outerCustomPaint.foregroundPainter, isA<CanvasPainter>());

        final outerStack = tester.widget<Stack>(
          find
              .descendant(
                of: find.byType(InnerCanvas),
                matching: find.byType(Stack),
              )
              .first,
        );
        expect(outerStack.children, hasLength(4));

        final backgroundChild = outerStack.children[0];
        final bgImageChild = outerStack.children[1];
        final quillChild = outerStack.children[2];
        final deferredChild = outerStack.children[3];

        expect(
          find.descendant(
            of: find.byWidget(backgroundChild),
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is CustomPaint &&
                  widget.painter is CanvasBackgroundPainter,
            ),
          ),
          findsOneWidget,
        );
        expect(bgImageChild, isA<CanvasImage>());
        expect((bgImageChild as CanvasImage).isBackground, isTrue);
        expect(
          find.descendant(
            of: find.byWidget(quillChild),
            matching: find.byType(QuillEditor),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: find.byWidget(deferredChild),
            matching: find.byType(DeferredPointerHandler),
          ),
          findsOneWidget,
        );
      },
    );
  });

  group('Unfocused QuillEditor stability across modes & stroke repaints', () {
    testWidgets(
      'renders unfocused text across textEditing, light/dark invert, and stroke notifications without rebuilding QuillEditor',
      (tester) async {
        final coreInfo = EditorCoreInfo(filePath: '/unfocused_text_test');
        final page = EditorPage(size: const Size(1000, 1400));
        coreInfo.pages = [page];
        addTearDown(coreInfo.dispose);
        page.quill.controller.document.insert(0, 'Hello iPad Opennote');
        stows.editorAutoInvert.value = true;

        Future<void> pumpMode({
          required bool textEditing,
          required Brightness brightness,
        }) async {
          await tester.pumpWidget(
            _wrapApp(
              InnerCanvas(
                pageIndex: 0,
                redrawPageListenable: page,
                width: 1000,
                height: 1400,
                textEditing: textEditing,
                coreInfo: coreInfo,
                currentStroke: null,
                currentStrokeDetectedShape: null,
                currentSelection: null,
                currentToolIsSelect: false,
                currentScale: 1.0,
              ),
              theme: brightness == Brightness.dark
                  ? ThemeData.dark()
                  : ThemeData.light(),
            ),
          );
          await tester.pump();
          expect(page.quill.focusNode.hasFocus, isFalse);
          expect(
            find.textContaining('Hello iPad Opennote', findRichText: true),
            findsOneWidget,
          );
        }

        await pumpMode(textEditing: false, brightness: Brightness.light);
        await pumpMode(textEditing: true, brightness: Brightness.light);
        await pumpMode(textEditing: false, brightness: Brightness.dark);
        await pumpMode(textEditing: true, brightness: Brightness.dark);

        final editorBeforeStrokes = tester.widget<QuillEditor>(
          find.byType(QuillEditor),
        );
        page.insertStroke(_sampleStroke(page));
        for (var i = 0; i < 5; i++) {
          page.redrawStrokes();
          await tester.pump();
        }
        expect(
          tester.widget<QuillEditor>(find.byType(QuillEditor)),
          same(editorBeforeStrokes),
        );
        expect(page.quill.focusNode.hasFocus, isFalse);
        expect(
          find.textContaining('Hello iPad Opennote', findRichText: true),
          findsOneWidget,
        );
      },
    );
  });

  group('Preview FocusNode isolation & page-merge controller notification', () {
    testWidgets(
      'CanvasPreview and PageThumbnailCard isolate QuillEditor FocusNode from the live editor page',
      (tester) async {
        final coreInfo = EditorCoreInfo(filePath: '/preview_focus_test');
        final page = EditorPage(size: const Size(1000, 1400));
        coreInfo.pages = [page];
        addTearDown(coreInfo.dispose);
        page.quill.controller.document.insert(0, 'Shared Page Text');

        Widget buildTree({required bool showThumbnail}) {
          return TranslationProvider(
            child: MaterialApp(
              home: Scaffold(
                body: Stack(
                  children: [
                    OverflowBox(
                      alignment: Alignment.topLeft,
                      minWidth: 0,
                      maxWidth: double.infinity,
                      minHeight: 0,
                      maxHeight: double.infinity,
                      child: InnerCanvas(
                        key: page.innerCanvasKey,
                        pageIndex: 0,
                        width: 1000,
                        height: 1400,
                        textEditing: true,
                        coreInfo: coreInfo,
                        currentStroke: null,
                        currentStrokeDetectedShape: null,
                        currentSelection: null,
                        currentToolIsSelect: false,
                        currentScale: 1.0,
                      ),
                    ),
                    if (showThumbnail)
                      SizedBox(
                        width: 220,
                        height: 320,
                        child: PageThumbnailCard(
                          coreInfo: coreInfo,
                          pageIndex: 0,
                          page: page,
                          isActive: true,
                          isDragTargetHovered: false,
                          onJumpToPage: () {},
                          onToggleBookmark: () {},
                          onDuplicate: () {},
                          onInsertAfter: () {},
                          onDelete: () {},
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        }

        await tester.pumpWidget(buildTree(showThumbnail: true));
        await tester.pump();

        final previewWidget = tester.widget<CanvasPreview>(
          find.byType(CanvasPreview),
        );
        expect(previewWidget.key, equals(ObjectKey(page)));

        final mainEditor = tester.widget<QuillEditor>(
          find.descendant(
            of: find.byKey(page.innerCanvasKey),
            matching: find.byType(QuillEditor),
          ),
        );
        final previewEditor = tester.widget<QuillEditor>(
          find.descendant(
            of: find.byType(CanvasPreview),
            matching: find.byType(QuillEditor),
          ),
        );

        expect(mainEditor.focusNode, same(page.quill.focusNode));
        expect(previewEditor.focusNode, isNot(same(page.quill.focusNode)));
        expect(previewEditor.focusNode.canRequestFocus, isFalse);
        expect(previewEditor.config.showCursor, isFalse);
        expect(previewEditor.config.enableInteractiveSelection, isFalse);

        // Closing the thumbnail must not detach the main editor's FocusNode.
        await tester.pumpWidget(buildTree(showThumbnail: false));
        await tester.pump();

        expect(page.quill.focusNode.context, isNotNull);
        page.quill.focusNode.requestFocus();
        await tester.pump();
        expect(page.quill.focusNode.hasFocus, isTrue);
        page.quill.focusNode.unfocus();
        await tester.pump();
      },
    );

    test(
      'mergePagesIntoFirst notifies QuillController listeners without enabling focus-steal',
      () {
        final first = EditorPage();
        final second = EditorPage();
        addTearDown(first.dispose);

        first.quill.controller.document.insert(0, 'Page One');
        second.quill.controller.document.insert(0, 'Page Two');

        var notifyCount = 0;
        var ignoredFocusDuringNotify = false;
        first.quill.controller.addListener(() {
          notifyCount++;
          ignoredFocusDuringNotify =
              first.quill.controller.ignoreFocusOnTextChange;
        });

        mergePagesIntoFirst([first, second]);

        expect(notifyCount, greaterThan(0));
        expect(ignoredFocusDuringNotify, isTrue);
        expect(first.quill.controller.ignoreFocusOnTextChange, isFalse);
        expect(
          first.quill.controller.document.toPlainText(),
          equals('Page One\nPage Two\n'),
        );
      },
    );
  });

  group('iOS Info.plist Impeller partial-repaint mitigation', () {
    test(
      'ios/Runner/Info.plist sets FLTDisablePartialRepaint to true with valid plist structure',
      () {
        final file = File('ios/Runner/Info.plist');
        expect(file.existsSync(), isTrue);

        final raw = file.readAsStringSync();
        expect(raw, startsWith('<?xml version="1.0" encoding="UTF-8"?>'));
        expect(raw, contains('<plist version="1.0">'));
        expect(raw, contains('</plist>'));

        final stripped = raw.replaceAll(RegExp(r'<!--[\s\S]*?-->'), '');
        expect(
          stripped,
          matches(RegExp(r'<key>FLTDisablePartialRepaint</key>\s*<true/>')),
          reason:
              'FLTDisablePartialRepaint must be enabled to prevent Impeller Metal partial-repaint stale-drawable blank text on iOS/iPadOS',
        );
        expect(
          stripped,
          matches(RegExp(r'<key>FLTEnableImpeller</key>\s*<true/>')),
        );
        expect(
          RegExp(r'<dict>').allMatches(stripped).length,
          equals(RegExp(r'</dict>').allMatches(stripped).length),
        );
        expect(
          RegExp(r'<array>').allMatches(stripped).length,
          equals(RegExp(r'</array>').allMatches(stripped).length),
        );
      },
    );
  });
}
