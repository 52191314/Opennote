/// 🤖 Generated wholely or partially with Claude Opus 4.6; Google Antigravity
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:logging/logging.dart';
import 'package:perfect_freehand/perfect_freehand.dart';
import 'package:saber/components/canvas/_circle_stroke.dart';
import 'package:saber/components/canvas/_rectangle_stroke.dart';
import 'package:saber/components/canvas/_stroke.dart';
import 'package:saber/components/canvas/_tape_stroke.dart';
import 'package:saber/data/editor/editor_core_info.dart';
import 'package:saber/data/editor/page.dart';
import 'package:saber/data/file_manager/file_manager.dart';
import 'package:saber/data/file_manager/note_paths.dart';
import 'package:saber/data/is_this_a_test.dart';
import 'package:saber/data/prefs/stow_helpers.dart';
import 'package:sbn/canvas_background_pattern.dart';
import 'package:sbn/tool_id.dart';
import 'package:stow_plain/stow_plain.dart';

/// Seeds an interactive, genuinely valid `.sbn2` welcome notebook
/// (`/Welcome to Opennote`) once on a fresh install and provides a one-tap
/// factory for launching the interactive starter guide from empty states.
///
/// The starter page includes:
/// - Warm Apple Pencil welcome header and pressure-sensitive ink cues
/// - An interactive concealed [TapeStroke] (Study Tape) strip ready to tap
/// - A dashed smart-shape sandbox frame ([RectangleStroke] + [CircleStroke])
/// - Calm dot-matrix paper formatted with Opennote's real BSON serializer
abstract final class StarterNotebookSeeder {
  /// Virtual note path (without `.sbn2` extension) for the starter notebook.
  static const starterNotePath = '/Welcome to Opennote';

  /// File path including the canonical `.sbn2` extension.
  static const starterFilePath = '$starterNotePath${NotePaths.extension}';

  static final _log = Logger('StarterNotebookSeeder');

  /// Persisted flag ensuring the starter notebook is seeded at most once on
  /// fresh install and never reappears if the user later deletes it.
  static final starterNotebookSeeded = PlainStow<bool>(
    'starterNotebookSeeded',
    false,
    volatile: StowIsolate.isVolatile,
  );

  static Future<String?>? _inFlightSeed;

  /// Resets the in-memory seeding flag and lock for isolated unit tests.
  @visibleForTesting
  static void resetForTesting() {
    starterNotebookSeeded.value = false;
    _inFlightSeed = null;
  }

  /// Non-blocking first-run seeder invoked when Home initializes.
  ///
  /// Returns the seeded note path (`/Welcome to Opennote`) if a new starter
  /// notebook was written, or `null` if seeding was skipped (already seeded,
  /// library already contains notebooks, or running in a test environment
  /// unless [allowInTests] is `true`).
  static Future<String?> seedIfFirstRun({bool allowInTests = false}) {
    if (!allowInTests && isThisATest) return Future.value(null);
    return _inFlightSeed ??= _runFirstRunSeed().whenComplete(() {
      _inFlightSeed = null;
    });
  }

  static Future<String?> _runFirstRunSeed() async {
    try {
      if (!starterNotebookSeeded.volatile && !starterNotebookSeeded.loaded) {
        await starterNotebookSeeded.waitUntilRead();
      }
      if (starterNotebookSeeded.value) return null;

      final existingNotes = await FileManager.getAllFiles();
      if (existingNotes.isNotEmpty) {
        starterNotebookSeeded.value = true;
        return null;
      }

      final path = await _writeStarterNotebook(
        targetPath: starterNotePath,
        overwriteIfMissingOnly: true,
      );
      starterNotebookSeeded.value = true;
      return path;
    } catch (error, stackTrace) {
      _log.warning('Failed to seed starter notebook', error, stackTrace);
      return null;
    }
  }

  /// Creates (or returns an existing) interactive starter notebook on demand
  /// for one-tap launch from empty states (`Welcome` / `NoFiles`).
  ///
  /// When [directory] is provided (e.g. a Browse subfolder), creates the guide
  /// inside that folder unless the default starter notebook already exists at
  /// [starterNotePath]. Marks [starterNotebookSeeded] as `true` so automatic
  /// first-run seeding does not duplicate it later.
  static Future<String> createStarterNotebookNow({String? directory}) async {
    final normalizedDir = _normalizeDirectory(directory);
    final desiredPath = normalizedDir == null
        ? starterNotePath
        : '$normalizedDir/Welcome to Opennote';

    final existingFile = FileManager.getFile(
      '$desiredPath${NotePaths.extension}',
    );
    if (existingFile.existsSync()) {
      starterNotebookSeeded.value = true;
      return desiredPath;
    }

    final writtenPath = await _writeStarterNotebook(
      targetPath: desiredPath,
      overwriteIfMissingOnly: false,
    );
    starterNotebookSeeded.value = true;
    return writtenPath;
  }

  /// Builds the structured [EditorCoreInfo] for the interactive starter guide.
  ///
  /// Callers that inspect the returned [EditorCoreInfo] directly should invoke
  /// [EditorCoreInfo.dispose] when finished.
  static EditorCoreInfo buildStarterCoreInfo({
    String filePath = starterNotePath,
  }) {
    const pageSize = EditorPage.defaultSize;
    final page = EditorPage(
      size: pageSize,
      paperPattern: CanvasBackgroundPattern.dots,
      paperLineHeight: 40,
      paperLineThickness: 3,
      quill: QuillStruct(
        controller: QuillController(
          document: Document.fromJson(_welcomeQuillDelta()),
          selection: const TextSelection.collapsed(offset: 0),
        ),
        focusNode: FocusNode(debugLabel: 'Starter Guide Quill Focus'),
      ),
    );

    final strokes = <Stroke>[
      // 1. Calligraphic cobalt underline beneath the title.
      _buildWaveStroke(
        page: page,
        color: const Color(0xFF3B5BDB),
        size: 6.5,
        startX: 88,
        endX: 468,
        baseY: 164,
        amplitude: 4.5,
        cycles: 1.5,
        toolId: ToolId.fountainPen,
      ),
      // 2. Soft warm highlighter wash accent behind the Apple Pencil cue.
      _buildStraightStroke(
        page: page,
        color: const Color(0x52F59E0B),
        size: 26,
        from: const Offset(92, 224),
        to: const Offset(536, 224),
        toolId: ToolId.highlighter,
        pressureEnabled: false,
      ),
      // 3. Curved pointer stroke guiding the eye toward the Study Tape strip.
      _buildPointerCurve(page: page, color: const Color(0xFFD97706), size: 4.5),
      // 4. Hidden vector study answer sitting directly underneath the Study Tape.
      ..._buildHiddenAnswerGlyphs(page: page),
      // 5. Interactive Study Tape strip (concealed by default — tap to reveal!).
      TapeStroke(
        color: const Color(0xFFF5B73B),
        pressureEnabled: false,
        options: StrokeOptions(
          size: 20,
          thinning: 0,
          smoothing: 0.5,
          streamline: 0.5,
          simulatePressure: false,
          isComplete: true,
        ),
        pageIndex: 0,
        page: page,
        toolId: ToolId.studyTape,
        rect: const Rect.fromLTWH(108, 434, 468, 82),
        isConcealed: true,
        pattern: TapePattern.stripes,
      ),
      // 6. Clean dashed Smart-Shape Sandbox frame.
      RectangleStroke(
        color: const Color(0xFF3B5BDB),
        fillColor: const Color(0x0A3B5BDB),
        lineStyle: LineStyle.dashed,
        pressureEnabled: false,
        options: StrokeOptions(
          size: 4.0,
          thinning: 0,
          smoothing: 0.5,
          streamline: 0.5,
          simulatePressure: false,
          isComplete: true,
        ),
        pageIndex: 0,
        page: page,
        toolId: ToolId.shapePen,
        rect: const Rect.fromLTWH(96, 650, 808, 320),
      ),
      // 7. Sample snapped geometric circle inside the Smart-Shape Sandbox.
      CircleStroke(
        color: const Color(0xFF2E6F56),
        fillColor: const Color(0x142E6F56),
        pressureEnabled: false,
        options: StrokeOptions(
          size: 4.5,
          thinning: 0,
          smoothing: 0.5,
          streamline: 0.5,
          simulatePressure: false,
          isComplete: true,
        ),
        pageIndex: 0,
        page: page,
        toolId: ToolId.shapePen,
        center: const Offset(228, 810),
        radius: 66,
      ),
      // 8. Pressure-sensitive Apple Pencil ribbon wave at the bottom cue area.
      _buildWaveStroke(
        page: page,
        color: const Color(0xFF1B6B76),
        size: 8.0,
        startX: 104,
        endX: 896,
        baseY: 1188,
        amplitude: 22,
        cycles: 3.0,
        toolId: ToolId.fountainPen,
      ),
    ];

    page.layers.first.strokes.addAll(strokes);

    final coreInfo = EditorCoreInfo.fromJson(
      {
        'v': EditorCoreInfo.sbnVersion,
        'p': CanvasBackgroundPattern.dots.name,
        'l': 40,
        'lt': 3,
        'c': 0,
        'z': const <dynamic>[],
      },
      filePath: filePath,
      onlyFirstPage: false,
    );
    for (final placeholder in coreInfo.pages) {
      placeholder.dispose();
    }
    coreInfo.pages
      ..clear()
      ..add(page);
    return coreInfo;
  }

  /// Serializes the starter notebook into canonical `.sbn2` BSON bytes.
  static Uint8List serializeStarterNotebook({
    String filePath = starterNotePath,
  }) {
    final coreInfo = buildStarterCoreInfo(filePath: filePath);
    try {
      final (bsonBytes, _) = coreInfo.saveToBinary(currentPageIndex: 0);
      return bsonBytes;
    } finally {
      coreInfo.dispose();
    }
  }

  static Future<String> _writeStarterNotebook({
    required String targetPath,
    required bool overwriteIfMissingOnly,
  }) async {
    final filePathWithExt = '$targetPath${NotePaths.extension}';
    if (overwriteIfMissingOnly &&
        FileManager.getFile(filePathWithExt).existsSync()) {
      return targetPath;
    }

    final bsonBytes = serializeStarterNotebook(filePath: targetPath);
    await FileManager.writeFile(
      filePathWithExt,
      bsonBytes,
      awaitWrite: true,
      alsoUpload: false,
    );
    return targetPath;
  }

  static String? _normalizeDirectory(String? directory) {
    if (directory == null) return null;
    final trimmed = directory.trim();
    if (trimmed.isEmpty || trimmed == '/') return null;
    final withLeading = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return withLeading.endsWith('/')
        ? withLeading.substring(0, withLeading.length - 1)
        : withLeading;
  }

  static List<Map<String, dynamic>> _welcomeQuillDelta() => [
    {
      'insert': 'Welcome to Opennote',
      'attributes': {'bold': true, 'size': 'huge'},
    },
    {'insert': '\n'},
    {
      'insert':
          'Your calm, private studio for Apple Pencil handwriting, diagrams, and active recall.\n\n',
      'attributes': {'color': '#4B5563'},
    },
    {
      'insert': '1. Study Tape — Tap to Reveal',
      'attributes': {'bold': true, 'size': 'large'},
    },
    {'insert': '\n'},
    {
      'insert':
          'Tap the amber tape strip below to uncover the hidden note underneath.\n\n\n\n\n',
    },
    {
      'insert': '2. Smart-Shape Sandbox',
      'attributes': {'bold': true, 'size': 'large'},
    },
    {'insert': '\n'},
    {
      'insert':
          'Sketch a rough circle, line, or arrow inside the dashed frame and pause briefly to snap it clean.\n\n\n\n\n\n\n\n\n\n',
    },
    {
      'insert': '3. Made for Apple Pencil',
      'attributes': {'bold': true, 'size': 'large'},
    },
    {'insert': '\n'},
    {
      'insert':
          'Double-tap Apple Pencil to swap tools, or squeeze Apple Pencil Pro for your quick pen menu. Your notes stay private on your device.\n',
    },
  ];

  static Stroke _buildWaveStroke({
    required EditorPage page,
    required Color color,
    required double size,
    required double startX,
    required double endX,
    required double baseY,
    required double amplitude,
    required double cycles,
    required ToolId toolId,
  }) {
    final stroke = Stroke(
      color: color,
      pressureEnabled: true,
      options: StrokeOptions(
        size: size,
        thinning: 0.55,
        smoothing: 0.65,
        streamline: 0.55,
        simulatePressure: false,
        isComplete: true,
      ),
      pageIndex: 0,
      page: page,
      toolId: toolId,
    );

    const steps = 42;
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final x = startX + (endX - startX) * t;
      final y = baseY + math.sin(t * math.pi * 2 * cycles) * amplitude;
      final pressure = 0.25 + 0.65 * math.sin(t * math.pi);
      stroke.addPoint(Offset(x, y), pressure);
    }
    return stroke;
  }

  static Stroke _buildStraightStroke({
    required EditorPage page,
    required Color color,
    required double size,
    required Offset from,
    required Offset to,
    required ToolId toolId,
    required bool pressureEnabled,
  }) {
    final stroke = Stroke(
      color: color,
      pressureEnabled: pressureEnabled,
      options: StrokeOptions(
        size: size,
        thinning: 0,
        smoothing: 0.5,
        streamline: 0.5,
        simulatePressure: false,
        isComplete: true,
      ),
      pageIndex: 0,
      page: page,
      toolId: toolId,
    );

    const steps = 12;
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      stroke.addPoint(Offset.lerp(from, to, t)!, 0.6);
    }
    return stroke;
  }

  static Stroke _buildPointerCurve({
    required EditorPage page,
    required Color color,
    required double size,
  }) {
    final stroke = Stroke(
      color: color,
      pressureEnabled: true,
      options: StrokeOptions(
        size: size,
        thinning: 0.4,
        smoothing: 0.6,
        streamline: 0.5,
        simulatePressure: false,
        isComplete: true,
      ),
      pageIndex: 0,
      page: page,
      toolId: ToolId.fountainPen,
    );

    const points = <Offset>[
      Offset(636, 392),
      Offset(624, 412),
      Offset(610, 434),
      Offset(596, 456),
      Offset(586, 468),
      Offset(599, 456),
      Offset(586, 468),
      Offset(584, 450),
    ];
    for (var i = 0; i < points.length; i++) {
      stroke.addPoint(points[i], 0.45 + 0.25 * (i / points.length));
    }
    return stroke;
  }

  /// Draws crisp vector check + star glyphs concealed beneath the Study Tape
  /// strip so tapping the tape immediately rewards the user visually.
  static List<Stroke> _buildHiddenAnswerGlyphs({required EditorPage page}) {
    Stroke makeInk(List<Offset> pts, Color color) {
      final s = Stroke(
        color: color,
        pressureEnabled: true,
        options: StrokeOptions(
          size: 5.5,
          thinning: 0.35,
          smoothing: 0.55,
          streamline: 0.45,
          simulatePressure: false,
          isComplete: true,
        ),
        pageIndex: 0,
        page: page,
        toolId: ToolId.ballpointPen,
      );
      for (final pt in pts) {
        s.addPoint(pt, 0.65);
      }
      return s;
    }

    return [
      // Crisp vector checkmark on the left side under the tape.
      makeInk(const [
        Offset(146, 476),
        Offset(162, 492),
        Offset(196, 456),
      ], const Color(0xFF15803D)),
      // Stylized handwritten wave representing a concealed study answer.
      _buildWaveStroke(
        page: page,
        color: const Color(0xFF1E293B),
        size: 5.0,
        startX: 224,
        endX: 528,
        baseY: 474,
        amplitude: 8.5,
        cycles: 5.5,
        toolId: ToolId.fountainPen,
      ),
    ];
  }
}
