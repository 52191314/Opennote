/// Modified with GPT-6 Codex.
/// 🤖 Generated wholely or partially with Google Antigravity
library;

import 'dart:ui' show SemanticsAction;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:perfect_freehand/perfect_freehand.dart';
import 'package:saber/components/canvas/_stroke.dart';
import 'package:saber/components/canvas/hud/canvas_gesture_lock_btn.dart';
import 'package:saber/components/canvas/hud/canvas_hud.dart';
import 'package:saber/components/canvas/hud/canvas_zoom_indicator.dart';
import 'package:saber/components/canvas/hud/floating_layers_overlay.dart';
import 'package:saber/components/canvas/hud/protractor_overlay.dart';
import 'package:saber/components/theming/dynamic_material_app.dart';
import 'package:saber/data/editor/page.dart';
import 'package:saber/data/flavor_config.dart';
import 'package:saber/data/prefs.dart';
import 'package:saber/i18n/strings.g.dart';
import 'package:sbn/has_size.dart';
import 'package:sbn/tool_id.dart';

void main() {
  setUpAll(() {
    FlavorConfig.setup();
  });

  setUp(() {
    stows.lastTool.value = ToolId.fountainPen;
    stows.snapToGrid.value = false;
    stows.snapToAngle.value = false;
    stows.snapAngleStep.value = 15;
    stows.editorFingerDrawing.value = true;
    stows.opennoteUiMode.value = true;
    stows.editorToolbarAlignment.value = AxisDirection.down;
    stows.showFloatingLayersHud.value = true;
    DynamicMaterialApp.setFullscreen(false, updateSystem: false);
  });

  tearDown(() {
    DynamicMaterialApp.setFullscreen(false, updateSystem: false);
  });

  Stroke createStroke() {
    final stroke = Stroke(
      color: Colors.blue,
      pressureEnabled: false,
      options: StrokeOptions(size: 4),
      pageIndex: 0,
      page: const HasSize(Size(800, 1000)),
      toolId: ToolId.ballpointPen,
    );
    stroke.addPoint(const Offset(10, 10), 0.5);
    stroke.addPoint(const Offset(50, 50), 0.5);
    return stroke;
  }

  group('CanvasHud rail interactions, icons, and accessibility', () {
    testWidgets(
      'starts collapsed with tappable >=40x40 edge handle and expands to all 7 buttons',
      (tester) async {
        final controller = TransformationController();
        addTearDown(controller.dispose);

        var zoomLock = false;
        var singleFingerPanLock = false;
        var axisAlignedPanLock = false;
        var showProtractor = false;

        await tester.pumpWidget(
          TranslationProvider(
            child: MaterialApp(
              home: Scaffold(
                body: StatefulBuilder(
                  builder: (context, setState) => CanvasHud(
                    transformationController: controller,
                    zoomLock: zoomLock,
                    setZoomLock: (v) => setState(() => zoomLock = v),
                    resetZoom: zoomLock ? null : () {},
                    singleFingerPanLock: singleFingerPanLock,
                    setSingleFingerPanLock: (v) =>
                        setState(() => singleFingerPanLock = v),
                    axisAlignedPanLock: axisAlignedPanLock,
                    setAxisAlignedPanLock: (v) =>
                        setState(() => axisAlignedPanLock = v),
                    showProtractor: showProtractor,
                    setShowProtractor: (v) =>
                        setState(() => showProtractor = v),
                  ),
                ),
              ),
            ),
          ),
        );

        final handleFinder = find.byKey(
          const ValueKey('canvas_hud_expand_handle'),
        );
        expect(handleFinder, findsOneWidget);
        final handleSize = tester.getSize(handleFinder);
        expect(handleSize.width, greaterThanOrEqualTo(40));
        expect(handleSize.height, greaterThanOrEqualTo(40));

        final semanticsOwner =
            tester.binding.renderViews.first.owner!.semanticsOwner!;
        semanticsOwner.performAction(
          tester.getSemantics(handleFinder).id,
          SemanticsAction.tap,
        );
        await tester.pump();

        expect(
          find.byKey(const ValueKey('canvas_hud_rail_container')),
          findsOneWidget,
        );
        final buttons = find.byType(CanvasGestureLockBtn);
        expect(buttons, findsNWidgets(7));
        for (var i = 0; i < 7; i++) {
          final size = tester.getSize(buttons.at(i));
          expect(size.width, greaterThanOrEqualTo(40));
          expect(size.height, greaterThanOrEqualTo(40));
        }

        // Button 1: Zoom Lock
        final lock = tester.getSemantics(find.byTooltip(t.editor.hud.lockZoom));
        semanticsOwner.performAction(lock.id, SemanticsAction.tap);
        await tester.pump();
        expect(zoomLock, isTrue);
        expect(find.text('Zoom locked'), findsOneWidget);

        // Button 2: Single-Finger Pan Lock (distinct icon & stylus-mode toast)
        expect(find.byIcon(Icons.pan_tool_alt_outlined), findsOneWidget);
        await tester.tap(find.byTooltip(t.editor.hud.lockSingleFingerPan));
        await tester.pump();
        expect(singleFingerPanLock, isTrue);
        expect(find.byIcon(Icons.do_not_touch_outlined), findsOneWidget);
        expect(find.text('1-finger pan locked (stylus mode)'), findsOneWidget);

        // Button 3: Axis-Aligned Pan Lock (distinct icon)
        expect(find.byIcon(Icons.open_with_rounded), findsOneWidget);
        await tester.tap(find.byTooltip(t.editor.hud.lockAxisAlignedPan));
        await tester.pump();
        expect(axisAlignedPanLock, isTrue);
        expect(find.byIcon(Icons.border_inner_rounded), findsOneWidget);
        expect(find.text('Axis pan locked'), findsOneWidget);

        // Button 4: Protractor (custom protractor icon, NOT Icons.straighten)
        expect(find.byIcon(Icons.straighten), findsNothing);
        expect(
          find.byKey(const ValueKey('protractor_icon_false')),
          findsOneWidget,
        );
        await tester.tap(find.byTooltip(t.editor.canvasHud.showProtractor));
        await tester.pump();
        expect(showProtractor, isTrue);
        expect(
          find.byKey(const ValueKey('protractor_icon_true')),
          findsOneWidget,
        );
        expect(find.text('Protractor ON'), findsOneWidget);

        // Button 5: Snap to Grid
        await tester.tap(find.byTooltip(t.editor.canvasHud.enableSnapToGrid));
        await tester.pump();
        expect(stows.snapToGrid.value, isTrue);
        expect(find.text('Grid snap ON'), findsOneWidget);

        // Button 6: Snap to Angle
        await tester.tap(find.byTooltip(t.editor.canvasHud.enableSnapToAngle));
        await tester.pump();
        expect(stows.snapToAngle.value, isTrue);
        expect(find.text('Angle snap: 15°'), findsOneWidget);

        // Collapse rail with chevron button
        await tester.tap(find.byKey(const ValueKey('canvas_hud_collapse_btn')));
        await tester.pump();
        expect(handleFinder, findsOneWidget);
      },
    );

    testWidgets(
      'tapping top-right bookmark does not re-open a manually collapsed left rail',
      (tester) async {
        final controller = TransformationController();
        addTearDown(controller.dispose);
        var bookmarked = false;

        await tester.pumpWidget(
          TranslationProvider(
            child: MaterialApp(
              home: Scaffold(
                body: StatefulBuilder(
                  builder: (context, setState) => CanvasHud(
                    transformationController: controller,
                    zoomLock: true,
                    setZoomLock: (_) {},
                    resetZoom: null,
                    singleFingerPanLock: false,
                    setSingleFingerPanLock: (_) {},
                    axisAlignedPanLock: false,
                    setAxisAlignedPanLock: (_) {},
                    bookmarked: bookmarked,
                    onToggleBookmarked: () =>
                        setState(() => bookmarked = !bookmarked),
                  ),
                ),
              ),
            ),
          ),
        );

        // Collapse left rail explicitly while zoomLock keeps top-right HUD visible.
        await tester.tap(find.byKey(const ValueKey('canvas_hud_collapse_btn')));
        await tester.pump();
        expect(
          find.byKey(const ValueKey('canvas_hud_expand_handle')),
          findsOneWidget,
        );

        // Tap top-right bookmark button — bookmark toggles, left rail stays collapsed.
        await tester.tap(find.byTooltip(t.editor.bookmark.add));
        await tester.pump();
        expect(bookmarked, isTrue);
        expect(
          find.byKey(const ValueKey('canvas_hud_expand_handle')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('canvas_hud_rail_container')),
          findsNothing,
        );
      },
    );

    testWidgets(
      'tapping Angle Step when snapToAngle is OFF auto-enables snapToAngle and cycles steps',
      (tester) async {
        final controller = TransformationController();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          TranslationProvider(
            child: MaterialApp(
              home: Scaffold(
                body: CanvasHud(
                  transformationController: controller,
                  zoomLock: false,
                  setZoomLock: (_) {},
                  resetZoom: () {},
                  singleFingerPanLock: false,
                  setSingleFingerPanLock: (_) {},
                  axisAlignedPanLock: false,
                  setAxisAlignedPanLock: (_) {},
                  setShowProtractor: (_) {},
                  isDrafting: true,
                ),
              ),
            ),
          ),
        );

        expect(stows.snapToAngle.value, isFalse);
        expect(stows.snapAngleStep.value, equals(15));
        expect(find.text('15°'), findsOneWidget);

        // Tap 1: 15 -> 30 and auto-enables snapToAngle
        await tester.tap(find.text('15°'));
        await tester.pump();
        expect(stows.snapToAngle.value, isTrue);
        expect(stows.snapAngleStep.value, equals(30));
        expect(find.text('30°'), findsOneWidget);

        // Tap 2: 30 -> 45
        await tester.tap(find.text('30°'));
        await tester.pump();
        expect(stows.snapAngleStep.value, equals(45));
        expect(find.text('45°'), findsOneWidget);

        // Tap 3: 45 -> ISO (-30)
        await tester.tap(find.text('45°'));
        await tester.pump();
        expect(stows.snapAngleStep.value, equals(Stows.snapAngleStepIso30));
        expect(find.text(t.editor.canvasHud.iso), findsOneWidget);

        // Tap 4: ISO -> 15
        await tester.tap(find.text(t.editor.canvasHud.iso));
        await tester.pump();
        expect(stows.snapAngleStep.value, equals(15));
        expect(find.text('15°'), findsOneWidget);
      },
    );

    testWidgets(
      'resets auto-hide timer on button interaction and stays visible while lock is active',
      (tester) async {
        final controller = TransformationController();
        addTearDown(controller.dispose);
        var zoomLock = false;

        await tester.pumpWidget(
          TranslationProvider(
            child: MaterialApp(
              home: Scaffold(
                body: StatefulBuilder(
                  builder: (context, setState) => CanvasHud(
                    transformationController: controller,
                    zoomLock: zoomLock,
                    setZoomLock: (v) => setState(() => zoomLock = v),
                    resetZoom: zoomLock ? null : () {},
                    singleFingerPanLock: false,
                    setSingleFingerPanLock: (_) {},
                    axisAlignedPanLock: false,
                    setAxisAlignedPanLock: (_) {},
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(
          find.byKey(const ValueKey('canvas_hud_expand_handle')),
        );
        await tester.pump();
        expect(
          find.byKey(const ValueKey('canvas_hud_rail_container')),
          findsOneWidget,
        );

        // Advance 4 seconds, then interact with a button — timer must reset!
        await tester.pump(const Duration(seconds: 4));
        await tester.tap(find.byTooltip(t.editor.hud.lockZoom));
        await tester.pump();
        expect(zoomLock, isTrue);

        // Even after 10 seconds, rail stays visible because zoomLock is active.
        await tester.pump(const Duration(seconds: 10));
        expect(
          find.byKey(const ValueKey('canvas_hud_rail_container')),
          findsOneWidget,
        );

        // Unlock zoom, wait 3s -> still open; wait 3s more -> auto-collapses.
        await tester.tap(find.byTooltip(t.editor.hud.unlockZoom));
        await tester.pump();
        await tester.pump(const Duration(seconds: 3));
        expect(
          find.byKey(const ValueKey('canvas_hud_rail_container')),
          findsOneWidget,
        );

        await tester.pump(const Duration(seconds: 3));
        expect(
          find.byKey(const ValueKey('canvas_hud_expand_handle')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'absorbs pointer events inside rail backdrop/gaps and never leaks to canvas underneath',
      (tester) async {
        final controller = TransformationController();
        addTearDown(controller.dispose);
        var canvasPointerDowns = 0;

        await tester.pumpWidget(
          TranslationProvider(
            child: MaterialApp(
              home: Scaffold(
                body: Stack(
                  children: [
                    Positioned.fill(
                      child: Listener(
                        behavior: HitTestBehavior.opaque,
                        onPointerDown: (_) => canvasPointerDowns++,
                        child: const ColoredBox(color: Colors.white),
                      ),
                    ),
                    CanvasHud(
                      transformationController: controller,
                      zoomLock: false,
                      setZoomLock: (_) {},
                      resetZoom: () {},
                      singleFingerPanLock: false,
                      setSingleFingerPanLock: (_) {},
                      axisAlignedPanLock: false,
                      setAxisAlignedPanLock: (_) {},
                      setShowProtractor: (_) {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        // Tapping collapsed edge handle must NOT leak to canvas.
        await tester.tap(
          find.byKey(const ValueKey('canvas_hud_expand_handle')),
        );
        await tester.pump();
        expect(canvasPointerDowns, equals(0));

        // Tapping the top-left padding pixel and the gap between buttons inside
        // the rail pill must NOT leak to canvas.
        final railRect = tester.getRect(
          find.byKey(const ValueKey('canvas_hud_rail_container')),
        );
        await tester.tapAt(railRect.topLeft + const Offset(2, 2));
        await tester.pump();
        expect(canvasPointerDowns, equals(0));

        final btn1Rect = tester.getRect(find.byTooltip(t.editor.hud.lockZoom));
        final btn2Rect = tester.getRect(
          find.byTooltip(t.editor.hud.lockSingleFingerPan),
        );
        final gapCenter = Offset(
          btn1Rect.center.dx,
          (btn1Rect.bottom + btn2Rect.top) / 2,
        );
        await tester.tapAt(gapCenter);
        await tester.pump();
        expect(canvasPointerDowns, equals(0));

        // Tapping the open canvas outside the rail DOES reach the canvas.
        await tester.tapAt(const Offset(500, 300));
        await tester.pump();
        expect(canvasPointerDowns, equals(1));
      },
    );

    testWidgets(
      'respects Android systemGestureInsets, safe padding, fullscreen, and top toolbar offset',
      (tester) async {
        final controller = TransformationController();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          TranslationProvider(
            child: MaterialApp(
              home: MediaQuery(
                data: const MediaQueryData(
                  size: Size(412, 915),
                  padding: EdgeInsets.only(top: 24, bottom: 20),
                  systemGestureInsets: EdgeInsets.only(left: 28, right: 28),
                ),
                child: Scaffold(
                  body: CanvasHud(
                    transformationController: controller,
                    zoomLock: true,
                    setZoomLock: (_) {},
                    resetZoom: null,
                    singleFingerPanLock: false,
                    setSingleFingerPanLock: (_) {},
                    axisAlignedPanLock: false,
                    setAxisAlignedPanLock: (_) {},
                  ),
                ),
              ),
            ),
          ),
        );

        final railRectNormal = tester.getRect(
          find.byKey(const ValueKey('canvas_hud_rail_container')),
        );
        // Clears Android left back-swipe edge (clamped to 24.0 when systemGestureInsets.left == 28).
        expect(railRectNormal.left, greaterThanOrEqualTo(24.0));
        // Below floating Opennote header: 24 + 54 + 8 = 86.
        expect(railRectNormal.top, closeTo(86.0, 0.5));

        // Entering fullscreen removes the floating header clearance.
        DynamicMaterialApp.setFullscreen(true, updateSystem: false);
        await tester.pump();
        final railRectFullscreen = tester.getRect(
          find.byKey(const ValueKey('canvas_hud_rail_container')),
        );
        expect(railRectFullscreen.top, closeTo(32.0, 0.5));

        // Exiting fullscreen with top-docked toolbar also omits duplicate header clearance.
        DynamicMaterialApp.setFullscreen(false, updateSystem: false);
        stows.editorToolbarAlignment.value = AxisDirection.up;
        await tester.pump();
        final railRectTopToolbar = tester.getRect(
          find.byKey(const ValueKey('canvas_hud_rail_container')),
        );
        expect(railRectTopToolbar.top, closeTo(32.0, 0.5));
      },
    );

    testWidgets(
      'scrolls cleanly without overflow in short Android landscape viewport',
      (tester) async {
        final controller = TransformationController();
        addTearDown(controller.dispose);
        tester.view.physicalSize = const Size(780, 260);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          TranslationProvider(
            child: MaterialApp(
              home: Scaffold(
                body: CanvasHud(
                  transformationController: controller,
                  zoomLock: true,
                  setZoomLock: (_) {},
                  resetZoom: null,
                  singleFingerPanLock: false,
                  setSingleFingerPanLock: (_) {},
                  axisAlignedPanLock: false,
                  setAxisAlignedPanLock: (_) {},
                  setShowProtractor: (_) {},
                ),
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);

        final railRect = tester.getRect(
          find.byKey(const ValueKey('canvas_hud_rail_container')),
        );
        // Must not clip below the 260px viewport or overlap bottom layers pill.
        expect(railRect.bottom, lessThanOrEqualTo(260 - 72));

        // Scroll inside rail to reach button 7 (Angle Step).
        await tester.drag(
          find.byType(SingleChildScrollView),
          const Offset(0, -250),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('15°'));
        await tester.pump();
        expect(stows.snapToAngle.value, isTrue);
        expect(stows.snapAngleStep.value, equals(30));
      },
    );
  });

  group('CanvasZoomIndicator lock state', () {
    testWidgets('shows lock icon and disables tap when resetZoom is null', (
      tester,
    ) async {
      var resetCount = 0;

      await tester.pumpWidget(
        TranslationProvider(
          child: MaterialApp(
            home: Scaffold(
              body: Column(
                children: [
                  CanvasZoomIndicator(
                    scale: 1.5,
                    resetZoom: () => resetCount++,
                  ),
                  const CanvasZoomIndicator(scale: 2.0, resetZoom: null),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('1.5x'), findsOneWidget);
      expect(find.text('2.0x'), findsOneWidget);
      expect(find.byIcon(Icons.lock_outline), findsOneWidget);

      await tester.tap(find.text('1.5x'));
      await tester.pump();
      expect(resetCount, equals(1));

      await tester.tap(find.text('2.0x'));
      await tester.pump();
      expect(resetCount, equals(1));
    });
  });

  group('ProtractorOverlay hit-through, clamped drag, rotation, and close', () {
    testWidgets(
      'passes touches through outer arc to canvas while drag, rotate, and close work',
      (tester) async {
        var canvasTouches = 0;
        var closed = false;

        await tester.pumpWidget(
          TranslationProvider(
            child: MaterialApp(
              home: Scaffold(
                body: Stack(
                  children: [
                    Positioned.fill(
                      child: Listener(
                        behavior: HitTestBehavior.opaque,
                        onPointerDown: (_) => canvasTouches++,
                        child: const ColoredBox(color: Colors.white),
                      ),
                    ),
                    ProtractorOverlay(onClose: () => closed = true),
                  ],
                ),
              ),
            ),
          ),
        );

        final overlayRect = tester.getRect(find.byType(ProtractorOverlay));

        // Touch on the outer top arc passes through to the canvas!
        await tester.tapAt(Offset(overlayRect.center.dx, overlayRect.top + 36));
        await tester.pump();
        expect(canvasTouches, equals(1));

        // Touch on the bottom straightedge baseline passes through to the canvas!
        await tester.tapAt(
          Offset(overlayRect.center.dx, overlayRect.bottom - 28),
        );
        await tester.pump();
        expect(canvasTouches, equals(2));

        // Dragging the center handle moves the protractor and clamps to viewport.
        final beforeDrag = tester.getTopLeft(
          find.byKey(const ValueKey('protractor_drag_handle')),
        );
        await tester.drag(
          find.byKey(const ValueKey('protractor_drag_handle')),
          const Offset(40, 25),
        );
        await tester.pump();
        final afterDrag = tester.getTopLeft(
          find.byKey(const ValueKey('protractor_drag_handle')),
        );
        expect(afterDrag.dx, greaterThan(beforeDrag.dx));
        expect(afterDrag.dy, greaterThan(beforeDrag.dy));

        // Extreme drag off-screen must clamp so drag handle stays visible inside viewport.
        await tester.drag(
          find.byKey(const ValueKey('protractor_drag_handle')),
          const Offset(-5000, -5000),
        );
        await tester.pump();
        final clampedRect = tester.getRect(
          find.byKey(const ValueKey('protractor_drag_handle')),
        );
        expect(clampedRect.left, greaterThanOrEqualTo(0));
        expect(clampedRect.top, greaterThanOrEqualTo(0));

        // Rotate clockwise & counter-clockwise updates live degree readout.
        expect(find.text('0°'), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('protractor_rotate_cw')));
        await tester.pump();
        expect(find.text('15°'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('protractor_rotate_ccw')));
        await tester.pump();
        expect(find.text('0°'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('protractor_rotate_ccw')));
        await tester.pump();
        expect(find.text('345°'), findsOneWidget);

        // Tapping angle readout resets rotation back to 0°.
        await tester.tap(
          find.byKey(const ValueKey('protractor_angle_readout')),
        );
        await tester.pump();
        expect(find.text('0°'), findsOneWidget);

        // Close button triggers onClose callback.
        await tester.tap(find.byKey(const ValueKey('protractor_close_btn')));
        await tester.pump();
        expect(closed, isTrue);
      },
    );
  });

  group(
    'FloatingLayersOverlay readOnly, unique names, delete confirmation, and pointer absorption',
    () {
      testWidgets(
        'hides and disables mutating controls when readOnly is true',
        (tester) async {
          final page = EditorPage(size: const Size(800, 1000));
          page.layers[0].name = 'Layer 1';
          page.layers.add(Layer(name: 'Layer 2'));
          var changedCount = 0;

          await tester.pumpWidget(
            TranslationProvider(
              child: MaterialApp(
                home: Scaffold(
                  body: Stack(
                    children: [
                      FloatingLayersOverlay(
                        page: page,
                        readOnly: true,
                        onChanged: () => changedCount++,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );

          await tester.tap(find.text('Layer 1'));
          await tester.pumpAndSettle();

          expect(find.text('Layers (2)'), findsOneWidget);
          expect(find.byTooltip(t.editor.layers.add), findsNothing);
          expect(find.byTooltip(t.editor.layers.lock), findsNothing);
          expect(find.byTooltip(t.editor.layers.delete), findsNothing);

          // Tapping Layer 2 row must not switch active layer in readOnly mode.
          await tester.tap(find.text('Layer 2'));
          await tester.pump();
          expect(page.activeLayerIndex, equals(0));
          expect(changedCount, equals(0));
        },
      );

      testWidgets(
        'generates unique layer names after deleting middle layer and confirms deleting non-empty layer',
        (tester) async {
          final page = EditorPage(size: const Size(800, 1000));
          page.layers[0].name = 'Layer 1';
          page.layers.add(Layer(name: 'Layer 2'));
          page.layers.add(Layer(name: 'Layer 3', strokes: [createStroke()]));
          var canvasTouches = 0;

          await tester.pumpWidget(
            TranslationProvider(
              child: MaterialApp(
                home: Scaffold(
                  body: Stack(
                    children: [
                      Positioned.fill(
                        child: Listener(
                          behavior: HitTestBehavior.opaque,
                          onPointerDown: (_) => canvasTouches++,
                          child: const ColoredBox(color: Colors.white),
                        ),
                      ),
                      FloatingLayersOverlay(page: page, onChanged: () {}),
                    ],
                  ),
                ),
              ),
            ),
          );

          // Expand layers panel (should not leak touch to canvas).
          await tester.tap(find.text('Layer 1'));
          await tester.pumpAndSettle();
          expect(canvasTouches, equals(0));

          // Delete empty middle layer (Layer 2) — deletes immediately without dialog.
          final deleteButtons = find.byTooltip(t.editor.layers.delete);
          await tester.tap(deleteButtons.at(1));
          await tester.pumpAndSettle();
          expect(
            page.layers.map((l) => l.name),
            equals(['Layer 1', 'Layer 3']),
          );

          // Adding a new layer must NOT create a duplicate 'Layer 3'; it creates 'Layer 4'.
          await tester.tap(find.byTooltip(t.editor.layers.add));
          await tester.pumpAndSettle();
          expect(
            page.layers.map((l) => l.name),
            equals(['Layer 1', 'Layer 3', 'Layer 4']),
          );

          // Deleting non-empty 'Layer 3' must show confirmation dialog.
          await tester.tap(find.byTooltip(t.editor.layers.delete).at(1));
          await tester.pumpAndSettle();
          expect(find.byType(AlertDialog), findsOneWidget);

          // Cancel preserves Layer 3.
          await tester.tap(find.text(t.common.cancel));
          await tester.pumpAndSettle();
          expect(page.layers.length, equals(3));

          // Confirm Delete removes Layer 3.
          await tester.tap(find.byTooltip(t.editor.layers.delete).at(1));
          await tester.pumpAndSettle();
          await tester.tap(find.text(t.editor.actions.delete));
          await tester.pumpAndSettle();
          expect(
            page.layers.map((l) => l.name),
            equals(['Layer 1', 'Layer 4']),
          );
          expect(canvasTouches, equals(0));
        },
      );
    },
  );
}
