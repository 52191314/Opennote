/// 🤖 Generated wholely or partially with Google Antigravity
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saber/components/toolbar/editor_toolbar_actions.dart';
import 'package:saber/components/toolbar/floating_pen_menu.dart';
import 'package:saber/components/toolbar/opennote/contextual_sub_bar.dart';
import 'package:saber/components/toolbar/opennote/primary_tool_dock.dart';
import 'package:saber/components/toolbar/opennote_toolbar.dart';
import 'package:saber/components/toolbar/pen_tray_bar.dart';
import 'package:saber/components/toolbar/toolbar_button.dart';
import 'package:saber/data/flavor_config.dart';
import 'package:saber/data/prefs.dart';
import 'package:saber/data/tools/_tool.dart';
import 'package:saber/data/tools/arrow.dart';
import 'package:saber/data/tools/dimension.dart';
import 'package:saber/data/tools/eraser.dart';
import 'package:saber/data/tools/highlighter.dart';
import 'package:saber/data/tools/laser_pointer.dart';
import 'package:saber/data/tools/pen.dart';
import 'package:saber/data/tools/pen_tray.dart';
import 'package:saber/data/tools/pencil.dart';
import 'package:saber/data/tools/ruler.dart';
import 'package:saber/data/tools/select.dart';
import 'package:saber/data/tools/study_tape.dart';
import 'package:saber/i18n/strings.g.dart';
import 'package:saber/pages/editor/widgets/editor_surface_layout.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    FlavorConfig.setup();
    LocaleSettings.setLocale(AppLocale.en);
  });

  setUp(() {
    stows.editorToolbarAlignment.value = AxisDirection.down;
    stows.penTray.value = PenTray.encodedDefaults;
    stows.penTrayIndex.value = 0;
    stows.floatingPenMenuEdge.value = 'right';
    stows.eraserSize.value = 30.0;
    stows.eraserEraseHighlighterOnly.value = false;
    stows.eraserMode.value = 'precision';
    stows.lassoSelectHandwriting.value = true;
    stows.lassoSelectImages.value = true;
    stows.lassoSelectText.value = true;
    stows.lassoSelectTape.value = true;
  });

  tearDown(() {
    stows.editorToolbarAlignment.value = AxisDirection.down;
  });

  EditorToolbarActions buildActions({
    required Tool currentTool,
    ValueChanged<Tool>? onSetTool,
    ValueChanged<Color>? onSetColor,
    bool textEditing = false,
    VoidCallback? pickShape,
    VoidCallback? onConcealAllTape,
    VoidCallback? onRevealAllTape,
  }) {
    return EditorToolbarActions(
      readOnly: false,
      setTool: onSetTool ?? (_) {},
      currentTool: currentTool,
      setColor: onSetColor ?? (_) {},
      quillFocus: ValueNotifier(null),
      textEditing: textEditing,
      toggleTextEditing: () {},
      pickPhoto: () {},
      pickShape: pickShape ?? () {},
      paste: () {},
      copySelection: () {},
      pasteSelection: () {},
      duplicateSelection: () {},
      deleteSelection: () {},
      onRevealAllTape: onRevealAllTape ?? () {},
      onConcealAllTape: onConcealAllTape ?? () {},
    );
  }

  group('OpennoteToolbar vertical Left/Right docking', () {
    final viewports = [
      ('Android phone portrait 360x800', const Size(360, 800)),
      ('Android phone landscape 800x360', const Size(800, 360)),
      ('Android tablet portrait 768x1024', const Size(768, 1024)),
      ('Android tablet landscape 1024x768', const Size(1024, 768)),
    ];

    for (final alignment in [AxisDirection.left, AxisDirection.right]) {
      for (final viewport in viewports) {
        testWidgets(
          'renders all tool modes with zero overflow on ${alignment.name} dock (${viewport.$1})',
          (tester) async {
            tester.view.physicalSize = viewport.$2;
            tester.view.devicePixelRatio = 1.0;
            addTearDown(tester.view.resetPhysicalSize);
            addTearDown(tester.view.resetDevicePixelRatio);

            stows.editorToolbarAlignment.value = alignment;

            final modes = <(String, Tool, bool)>[
              ('Pen', Pen.currentPen, false),
              ('Pencil', Pencil.currentPencil, false),
              ('Highlighter', Highlighter.currentHighlighter, false),
              ('Eraser', Eraser(size: 30), false),
              ('Select', Select.currentSelect, false),
              ('Ruler', Ruler(), false),
              ('Arrow', ArrowTool(), false),
              ('Dimension', DimensionTool(), false),
              ('StudyTape', StudyTapeTool.currentStudyTape, false),
              ('LaserPointer', LaserPointer.currentLaserPointer, false),
              ('TextEditing', Tool.textEditing, true),
            ];

            for (final (label, tool, textEditing) in modes) {
              await tester.pumpWidget(
                MaterialApp(
                  home: Scaffold(
                    body: EditorSurfaceLayout(
                      toolbarAlignment: stows.editorToolbarAlignment,
                      opennoteUiMode: true,
                      showToolbarInFullscreen: true,
                      editingSurface: const SizedBox.expand(
                        key: ValueKey('canvas-surface'),
                      ),
                      toolbarContent: OpennoteToolbar(
                        actions: buildActions(
                          currentTool: tool,
                          textEditing: textEditing,
                        ),
                        onClearPage: () {},
                        onToggleZoomWindow: () {},
                      ),
                      readonlyBanner: const SizedBox.shrink(),
                    ),
                  ),
                ),
              );
              await tester.pump();

              expect(
                tester.takeException(),
                isNull,
                reason:
                    'Overflow or layout error for $label on ${alignment.name} (${viewport.$1})',
              );

              final canvasRect = tester.getRect(
                find.byKey(const ValueKey('canvas-surface')),
              );
              final dockRect = tester.getRect(
                find.byType(OpennotePrimaryToolDock),
              );
              final subBarRect = tester.getRect(
                find.byType(OpennoteContextualSubBar),
              );

              // Canvas must keep generous remaining width (not crushed).
              expect(
                canvasRect.width,
                greaterThan(viewport.$2.width * 0.55),
                reason:
                    'Canvas width crushed for $label on ${alignment.name} (${viewport.$1})',
              );

              // Both tiers must be compact vertical rails.
              expect(dockRect.width, lessThanOrEqualTo(72));
              expect(subBarRect.width, lessThanOrEqualTo(72));

              // Ordering: outer edge holds primary dock, canvas-facing side holds sub-bar.
              if (alignment == AxisDirection.left) {
                expect(dockRect.left, lessThan(subBarRect.left));
                expect(
                  subBarRect.right,
                  lessThanOrEqualTo(canvasRect.left + 1),
                );
              } else {
                expect(
                  canvasRect.right,
                  lessThanOrEqualTo(subBarRect.left + 1),
                );
                expect(subBarRect.right, lessThanOrEqualTo(dockRect.left + 1));
              }
            }
          },
        );
      }
    }

    testWidgets(
      'uses vertical ScrollViews, >= 40x40 dock targets, and preserves tool singletons',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        stows.editorToolbarAlignment.value = AxisDirection.left;
        final originalPen = Pen.currentPen;
        final originalSelect = Select.currentSelect;
        final originalTape = StudyTapeTool.currentStudyTape;
        Tool activeTool = originalPen;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: StatefulBuilder(
                builder: (context, setState) => EditorSurfaceLayout(
                  toolbarAlignment: stows.editorToolbarAlignment,
                  opennoteUiMode: true,
                  showToolbarInFullscreen: true,
                  editingSurface: const SizedBox.expand(),
                  toolbarContent: OpennoteToolbar(
                    actions: buildActions(
                      currentTool: activeTool,
                      onSetTool: (tool) => setState(() => activeTool = tool),
                      onSetColor: (color) => setState(() {
                        if (activeTool is Pen) {
                          (activeTool as Pen).color = color;
                        }
                      }),
                    ),
                    onClearPage: () {},
                    onToggleZoomWindow: () {},
                  ),
                  readonlyBanner: const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        // Both tiers scroll vertically.
        final dockScroll = tester.widget<SingleChildScrollView>(
          find.descendant(
            of: find.byType(OpennotePrimaryToolDock),
            matching: find.byType(SingleChildScrollView),
          ),
        );
        final subBarScroll = tester.widget<SingleChildScrollView>(
          find.descendant(
            of: find.byType(OpennoteContextualSubBar),
            matching: find.byType(SingleChildScrollView),
          ),
        );
        expect(dockScroll.scrollDirection, Axis.vertical);
        expect(subBarScroll.scrollDirection, Axis.vertical);

        // Primary dock buttons have >= 40x40 hit targets.
        final penButton = find.byWidgetPredicate(
          (w) => w is ToolbarIconButton && w.tooltip == Pen.currentPen.name,
        );
        final penBtnSize = tester.getSize(penButton);
        expect(penBtnSize.width, greaterThanOrEqualTo(40));
        expect(penBtnSize.height, greaterThanOrEqualTo(40));

        // Vertical PenTray + QuickPalette preserve Pen.currentPen singleton.
        await tester.tap(find.byKey(const ValueKey('pen-tray-2')));
        await tester.pump();
        expect(identical(Pen.currentPen, originalPen), isTrue);
        expect(identical(activeTool, originalPen), isTrue);
        expect(PenTray.selectedIndex, 2);

        await tester.ensureVisible(find.byKey(const ValueKey('quick_color_1')));
        await tester.tap(find.byKey(const ValueKey('quick_color_1')));
        await tester.pumpAndSettle();
        expect(identical(Pen.currentPen, originalPen), isTrue);

        await tester.ensureVisible(find.byKey(const ValueKey('quick_size_2')));
        await tester.tap(find.byKey(const ValueKey('quick_size_2')));
        await tester.pumpAndSettle();
        expect(identical(Pen.currentPen, originalPen), isTrue);

        // Switching to Lasso preserves Select.currentSelect singleton.
        await tester.tap(find.byTooltip(t.editor.toolbar.select));
        await tester.pump();
        expect(identical(activeTool, originalSelect), isTrue);

        // Switching to Study Tape preserves StudyTapeTool.currentStudyTape singleton.
        await tester.ensureVisible(find.byTooltip(t.editor.tape.tooltip));
        await tester.tap(find.byTooltip(t.editor.tape.tooltip));
        await tester.pump();
        expect(identical(activeTool, originalTape), isTrue);
      },
    );

    testWidgets(
      'vertical contextual sub-bar handles eraser, lasso, drafting, and study tape actions',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        stows.editorToolbarAlignment.value = AxisDirection.left;
        var clearPageCalled = false;
        var pickShapeCalled = false;
        var concealCalled = false;
        var revealCalled = false;
        Tool activeTool = Eraser(size: 30);

        Future<void> pumpWithTool(Tool tool) async {
          activeTool = tool;
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: StatefulBuilder(
                  builder: (context, setState) => OpennoteToolbar(
                    actions: buildActions(
                      currentTool: activeTool,
                      onSetTool: (next) => setState(() => activeTool = next),
                      pickShape: () => pickShapeCalled = true,
                      onConcealAllTape: () => concealCalled = true,
                      onRevealAllTape: () => revealCalled = true,
                    ),
                    onClearPage: () => clearPageCalled = true,
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
        }

        // Eraser vertical sub-bar
        await pumpWithTool(Eraser(size: 30));
        await tester.tap(find.byTooltip(t.editor.tools.broad));
        await tester.pump();
        expect(stows.eraserSize.value, 60.0);

        await tester.tap(find.byTooltip(t.editor.eraser.highlighterOnlyShort));
        await tester.pump();
        expect(stows.eraserEraseHighlighterOnly.value, isTrue);

        await tester.tap(find.byTooltip(t.editor.eraser.entireStroke));
        await tester.pump();
        expect(stows.eraserMode.value, 'object');

        await tester.tap(find.byTooltip(t.editor.eraser.clearPage));
        await tester.pumpAndSettle();
        await tester.tap(find.text(t.editor.actions.clear));
        await tester.pumpAndSettle();
        expect(clearPageCalled, isTrue);

        // Lasso vertical sub-bar
        await pumpWithTool(Select.currentSelect);
        await tester.tap(find.byTooltip(t.editor.lasso.handwriting));
        await tester.pump();
        expect(stows.lassoSelectHandwriting.value, isFalse);

        // Drafting vertical sub-bar
        await pumpWithTool(Ruler());
        await tester.tap(find.byTooltip(t.editor.drafting.shapeLibrary));
        await tester.pump();
        expect(pickShapeCalled, isTrue);

        await tester.tap(find.byTooltip(t.editor.drafting.arrow));
        await tester.pump();
        expect(activeTool, isA<ArrowTool>());

        // Study Tape vertical sub-bar
        await pumpWithTool(StudyTapeTool.currentStudyTape);
        await tester.tap(find.byTooltip(t.editor.tape.concealAll));
        await tester.pump();
        expect(concealCalled, isTrue);

        await tester.tap(find.byTooltip(t.editor.tape.revealAll));
        await tester.pump();
        expect(revealCalled, isTrue);
      },
    );

    testWidgets(
      'dock position toggle cycles cleanly from left -> right -> down -> up',
      (tester) async {
        tester.view.physicalSize = const Size(800, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        stows.editorToolbarAlignment.value = AxisDirection.left;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: EditorSurfaceLayout(
                toolbarAlignment: stows.editorToolbarAlignment,
                opennoteUiMode: true,
                showToolbarInFullscreen: true,
                editingSurface: const SizedBox.expand(),
                toolbarContent: OpennoteToolbar(
                  actions: buildActions(currentTool: Pen.currentPen),
                ),
                readonlyBanner: const SizedBox.shrink(),
              ),
            ),
          ),
        );
        await tester.pump();

        final toggleFinder = find.byKey(
          const ValueKey('opennote_dock_position_toggle'),
        );

        await tester.ensureVisible(toggleFinder);
        await tester.tap(toggleFinder);
        await tester.pump();
        expect(stows.editorToolbarAlignment.value, AxisDirection.right);

        await tester.ensureVisible(toggleFinder);
        await tester.tap(toggleFinder);
        await tester.pump();
        expect(stows.editorToolbarAlignment.value, AxisDirection.down);

        await tester.ensureVisible(toggleFinder);
        await tester.tap(toggleFinder);
        await tester.pump();
        expect(stows.editorToolbarAlignment.value, AxisDirection.up);
      },
    );
  });

  group('FloatingPenMenu & PenTrayBar vertical edge parking', () {
    for (final edge in [PenMenuEdge.left, PenMenuEdge.right]) {
      testWidgets(
        'renders PenTrayBar vertically on ${edge.name} edge with SafeArea & Android systemGestureInsets',
        (tester) async {
          const viewport = Size(412, 844);
          tester.view.physicalSize = viewport;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          stows.floatingPenMenuEdge.value = edge.name;
          final pen = Pen.currentPen;
          var changedCount = 0;

          const safePadding = EdgeInsets.only(
            left: 16,
            top: 24,
            right: 16,
            bottom: 20,
          );
          const gestureInsets = EdgeInsets.only(
            left: 36,
            top: 24,
            right: 36,
            bottom: 32,
          );

          await tester.pumpWidget(
            MaterialApp(
              home: MediaQuery(
                data: const MediaQueryData(
                  size: viewport,
                  padding: safePadding,
                  systemGestureInsets: gestureInsets,
                ),
                child: Scaffold(
                  body: WritingPenMenu(
                    tool: pen,
                    onChanged: () => changedCount++,
                  ),
                ),
              ),
            ),
          );
          await tester.pump();
          expect(tester.takeException(), isNull);

          // PenTrayBar must be vertical.
          final tray = tester.widget<PenTrayBar>(find.byType(PenTrayBar));
          expect(tray.axis, Axis.vertical);

          final menuRect = tester.getRect(
            find.byKey(const ValueKey('pen-menu')),
          );
          expect(menuRect.height, greaterThan(menuRect.width));

          // Slots are stacked vertically (same X, increasing Y).
          final slot0 = tester.getCenter(
            find.byKey(const ValueKey('pen-tray-0')),
          );
          final slot1 = tester.getCenter(
            find.byKey(const ValueKey('pen-tray-1')),
          );
          expect((slot0.dx - slot1.dx).abs(), lessThan(1.0));
          expect(slot1.dy, greaterThan(slot0.dy));

          // Clears SafeArea and Android systemGestureInsets.
          if (edge == PenMenuEdge.left) {
            expect(
              menuRect.left,
              greaterThanOrEqualTo(gestureInsets.left + 12),
            );
          } else {
            expect(
              menuRect.right,
              lessThanOrEqualTo(viewport.width - gestureInsets.right - 12),
            );
          }
          expect(menuRect.top, greaterThanOrEqualTo(gestureInsets.top + 12));
          expect(
            menuRect.bottom,
            lessThanOrEqualTo(viewport.height - gestureInsets.bottom - 12),
          );

          // Tapping a pen slot mutates Pen.currentPen in-place.
          final before = pen;
          await tester.tap(find.byKey(const ValueKey('pen-tray-4')));
          await tester.pump();
          expect(changedCount, 1);
          expect(identical(before, Pen.currentPen), isTrue);
          expect(pen.color.toARGB32(), PenTray.presets[4].color);
          expect(pen.options.size, PenTray.presets[4].size);
        },
      );
    }

    testWidgets(
      'clamps vertical height within short Android landscape bounds without overflow',
      (tester) async {
        const viewport = Size(640, 320);
        tester.view.physicalSize = viewport;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        stows.floatingPenMenuEdge.value = 'left';

        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: const MediaQueryData(
                size: viewport,
                padding: EdgeInsets.only(left: 20, top: 12, bottom: 16),
                systemGestureInsets: EdgeInsets.only(
                  left: 32,
                  top: 12,
                  bottom: 24,
                ),
              ),
              child: Scaffold(
                body: WritingPenMenu(tool: Pen.currentPen, onChanged: () {}),
              ),
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);

        final menuRect = tester.getRect(find.byKey(const ValueKey('pen-menu')));
        expect(menuRect.left, greaterThanOrEqualTo(44));
        expect(menuRect.top, greaterThanOrEqualTo(24));
        expect(menuRect.bottom, lessThanOrEqualTo(viewport.height - 36));
      },
    );

    testWidgets(
      'absorbs pointer events on menu surface without leaking taps to underlying canvas',
      (tester) async {
        stows.floatingPenMenuEdge.value = 'left';
        var canvasPointerDowns = 0;
        var canvasTaps = 0;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Stack(
                children: [
                  Positioned.fill(
                    child: Listener(
                      behavior: HitTestBehavior.opaque,
                      onPointerDown: (_) => canvasPointerDowns++,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => canvasTaps++,
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: WritingPenMenu(
                      tool: Pen.currentPen,
                      onChanged: () {},
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pump();

        // Tap inside the menu's padding edge (not on a button).
        final menuRect = tester.getRect(find.byKey(const ValueKey('pen-menu')));
        await tester.tapAt(menuRect.topLeft + const Offset(3, 3));
        await tester.pump();
        expect(canvasPointerDowns, 0);
        expect(canvasTaps, 0);

        // Tap on a pen slot button inside the menu.
        await tester.tap(find.byKey(const ValueKey('pen-tray-2')));
        await tester.pump();
        expect(canvasPointerDowns, 0);
        expect(canvasTaps, 0);

        // Tap outside the menu on the canvas reaches the canvas normally.
        await tester.tapAt(Offset(menuRect.right + 100, menuRect.center.dy));
        await tester.pump();
        expect(canvasPointerDowns, 1);
        expect(canvasTaps, 1);
      },
    );
  });
}
