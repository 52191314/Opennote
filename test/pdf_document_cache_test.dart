/// Modified with GPT-6 Codex.
/// 🤖 Generated wholely or partially with Google Antigravity
library;

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/material.dart' show Builder, MaterialApp, SizedBox;
import 'package:flutter_test/flutter_test.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:saber/components/canvas/_asset_cache.dart';
import 'package:saber/components/canvas/image/editor_image.dart';
import 'package:saber/components/canvas/image/pdf_document_cache.dart';
import 'package:saber/data/file_manager/file_manager.dart';
import 'package:saber/data/flavor_config.dart';
import 'package:saber/data/prefs.dart';
import 'package:saber/i18n/strings.g.dart';
import 'package:saber/pages/editor/editor.dart';

import 'utils/test_mock_channel_handlers.dart';

class _FakeCancellationToken implements PdfPageRenderCancellationToken {
  var _canceled = false;

  @override
  void cancel() {
    _canceled = true;
  }

  @override
  bool get isCanceled => _canceled;
}

class _FakePdfPage extends PdfPage {
  _FakePdfPage({
    required this.document,
    required this.pageNumber,
    required this.width,
    required this.height,
    required this.isLoaded,
  });

  @override
  final PdfDocument document;

  @override
  final int pageNumber;

  @override
  final double width;

  @override
  final double height;

  @override
  PdfPageRotation get rotation => PdfPageRotation.none;

  @override
  final bool isLoaded;

  @override
  PdfPageRenderCancellationToken createCancellationToken() =>
      _FakeCancellationToken();

  @override
  Future<List<PdfLink>> loadLinks({
    bool compact = false,
    bool enableAutoLinkDetection = true,
  }) async => const [];

  @override
  Future<PdfPageRawText?> loadText() async => null;

  @override
  Future<PdfImage?> render({
    int x = 0,
    int y = 0,
    int? width,
    int? height,
    double? fullWidth,
    double? fullHeight,
    int? backgroundColor,
    PdfPageRotation? rotationOverride,
    PdfAnnotationRenderingMode annotationRenderingMode =
        PdfAnnotationRenderingMode.annotationAndForms,
    int flags = PdfPageRenderFlags.none,
    PdfPageRenderCancellationToken? cancellationToken,
  }) async => null;
}

class _FakePdfDocument extends PdfDocument {
  _FakePdfDocument({
    required super.sourceName,
    required int pageCount,
    required bool useProgressiveLoading,
  }) : _events = StreamController<PdfDocumentEvent>.broadcast() {
    _pages = List.unmodifiable(
      List.generate(
        pageCount,
        (index) => _FakePdfPage(
          document: this,
          pageNumber: index + 1,
          width: 600,
          height: 800,
          isLoaded: !useProgressiveLoading || index == 0,
        ),
      ),
    );
  }

  final StreamController<PdfDocumentEvent> _events;
  late List<PdfPage> _pages;
  var disposed = false;
  var loadPagesProgressivelyCalls = 0;

  @override
  PdfPermissions? get permissions => null;

  @override
  bool get isEncrypted => false;

  @override
  Stream<PdfDocumentEvent> get events => _events.stream;

  @override
  List<PdfPage> get pages => _pages;

  @override
  set pages(List<PdfPage> value) {
    _pages = List.unmodifiable(value);
  }

  @override
  Future<void> loadPagesProgressively<T>({
    PdfPageLoadingCallback<T>? onPageLoadProgress,
    T? data,
    Duration loadUnitDuration = const Duration(milliseconds: 250),
  }) async {
    loadPagesProgressivelyCalls++;
    final changes = <int, PdfPageStatusChange>{};
    final updated = <PdfPage>[];
    for (final page in _pages) {
      if (page.isLoaded) {
        updated.add(page);
        continue;
      }
      final loaded = _FakePdfPage(
        document: this,
        pageNumber: page.pageNumber,
        width: page.width,
        height: page.height,
        isLoaded: true,
      );
      updated.add(loaded);
      changes[page.pageNumber] = PdfPageStatusChange.modified(page: loaded);
    }
    _pages = List.unmodifiable(updated);
    if (!disposed && changes.isNotEmpty) {
      _events.add(PdfDocumentPageStatusChangedEvent(this, changes: changes));
    }
  }

  @override
  Future<void> dispose() async {
    if (disposed) return;
    disposed = true;
    await _events.close();
  }

  @override
  Future<bool> assemble() async => false;

  @override
  Future<Uint8List> encodePdf({
    bool incremental = false,
    bool removeSecurity = false,
  }) async => Uint8List(0);

  @override
  bool isIdenticalDocumentHandle(Object? other) => identical(this, other);

  @override
  Future<List<PdfOutlineNode>> loadOutline() async => const [];

  @override
  Future<void> reloadPages({List<int>? pageNumbersToReload}) async {}

  @override
  Future<T> useNativeDocumentHandle<T>(
    FutureOr<T> Function(int nativeDocumentHandle) task,
  ) async => await task(0);
}

class _FakePdfrxEntryFunctions implements PdfrxEntryFunctions {
  _FakePdfrxEntryFunctions({
    this.pageCount = 4,
    this.forceProgressiveDocument = false,
    this.failFirstOpen = false,
    this.openCompleter,
  });

  final int pageCount;
  final bool forceProgressiveDocument;
  bool failFirstOpen;
  final Completer<void>? openCompleter;

  final List<bool> progressiveFlagsPassed = [];
  final List<_FakePdfDocument> openedDocuments = [];
  var openCalls = 0;

  Future<PdfDocument> _open(
    String sourceName, {
    required bool useProgressiveLoading,
  }) async {
    openCalls++;
    progressiveFlagsPassed.add(useProgressiveLoading);
    if (openCompleter != null) {
      await openCompleter!.future;
    }
    if (failFirstOpen) {
      failFirstOpen = false;
      throw StateError('Transient open failure');
    }
    final doc = _FakePdfDocument(
      sourceName: sourceName,
      pageCount: pageCount,
      useProgressiveLoading: forceProgressiveDocument || useProgressiveLoading,
    );
    openedDocuments.add(doc);
    return doc;
  }

  @override
  Future<PdfDocument> openFile(
    String filePath, {
    PdfPasswordProvider? passwordProvider,
    bool firstAttemptByEmptyPassword = true,
    bool useProgressiveLoading = false,
  }) => _open(filePath, useProgressiveLoading: useProgressiveLoading);

  @override
  Future<PdfDocument> openData(
    Uint8List data, {
    PdfPasswordProvider? passwordProvider,
    bool firstAttemptByEmptyPassword = true,
    String? sourceName,
    bool allowDataOwnershipTransfer = false,
    bool useProgressiveLoading = false,
    void Function()? onDispose,
  }) => _open(
    sourceName ?? 'memory.pdf',
    useProgressiveLoading: useProgressiveLoading,
  );

  @override
  Future<PdfDocument> openAsset(
    String name, {
    PdfPasswordProvider? passwordProvider,
    bool firstAttemptByEmptyPassword = true,
    bool useProgressiveLoading = false,
  }) => throw UnimplementedError();

  @override
  Future<PdfDocument> openCustom({
    required FutureOr<int> Function(Uint8List buffer, int position, int size)
    read,
    required int fileSize,
    required String sourceName,
    PdfPasswordProvider? passwordProvider,
    bool firstAttemptByEmptyPassword = true,
    bool useProgressiveLoading = false,
    int? maxSizeToCacheOnMemory,
    void Function()? onDispose,
  }) => throw UnimplementedError();

  @override
  Future<PdfDocument> openUri(
    Uri uri, {
    PdfPasswordProvider? passwordProvider,
    bool firstAttemptByEmptyPassword = true,
    bool useProgressiveLoading = false,
    PdfDownloadProgressCallback? progressCallback,
    bool preferRangeAccess = false,
    Map<String, String>? headers,
    bool withCredentials = false,
    Duration? timeout,
  }) => throw UnimplementedError();

  @override
  Future<void> init() async {}

  @override
  Future<T> suspendPdfiumWorkerDuringAction<T>(
    FutureOr<T> Function() action,
  ) async => await action();

  @override
  Future<R> compute<M, R>(
    FutureOr<R> Function(M message) callback,
    M message,
  ) async => await callback(message);

  @override
  Future<void> stopBackgroundWorker() async {}

  @override
  Future<PdfDocument> createNew({required String sourceName}) =>
      throw UnimplementedError();

  @override
  Future<PdfDocument> createFromJpegData(
    Uint8List jpegData, {
    required double width,
    required double height,
    required String sourceName,
  }) => throw UnimplementedError();

  @override
  Future<void> configureFontEnvironment({
    String? fontCachePath,
    List<String> fontPaths = const [],
  }) async {}

  @override
  Future<void> reloadFonts() async {}

  @override
  Future<void> addFontData({
    required String face,
    required Uint8List data,
    String? resolvedFace,
  }) async {}

  @override
  Future<void> addFontFile({
    required String face,
    required String filePath,
    String? resolvedFace,
  }) async {}

  @override
  Future<void> clearAllFontData() async {}

  @override
  PdfrxBackendType get backendType => PdfrxBackendType.mock;
}

PdfEditorImage _pdfImage({
  required AssetCache assetCache,
  required int id,
  required int pdfPage,
  Uint8List? pdfBytes,
  File? pdfFile,
}) {
  return PdfEditorImage(
    id: id,
    assetCache: assetCache,
    pdfBytes: pdfBytes,
    pdfFile: pdfFile,
    pdfPage: pdfPage,
    pageIndex: pdfPage,
    pageSize: const Size(1000, 1400),
    onMoveImage: null,
    onDeleteImage: null,
    onMiscChange: null,
    naturalSize: const Size(600, 800),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late PdfrxEntryFunctions originalEntryFunctions;
  late bool previousLoadOutImmediately;

  setUp(() {
    originalEntryFunctions = PdfrxEntryFunctions.instance;
    previousLoadOutImmediately = EditorImage.shouldLoadOutImmediately;
    EditorImage.shouldLoadOutImmediately = true;
  });

  tearDown(() {
    PdfrxEntryFunctions.instance = originalEntryFunctions;
    EditorImage.shouldLoadOutImmediately = previousLoadOutImmediately;
  });

  testWidgets('a failed PDF import preserves the notebook and allows retry', (
    tester,
  ) async {
    setupMockPathProvider();
    setupMockPrinting();
    FlavorConfig.setup();
    stows.platform.value = .iOS;
    await tester.runAsync(
      () => FileManager.init(shouldWatchRootDirectory: false),
    );
    PdfrxEntryFunctions.instance = _FakePdfrxEntryFunctions(
      failFirstOpen: true,
      pageCount: 2,
    );
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(home: Editor(path: '/Lecture')),
      ),
    );
    final state = tester.state<EditorState>(find.byType(Editor));
    for (var i = 0; i < 80 && state.coreInfo.filePath != '/Lecture'; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump();
    }
    expect(state.coreInfo.filePath, '/Lecture');
    final original = state.coreInfo.pages.single;
    final result = state.importPdfFromFilePath('lecture.pdf');
    await tester.pumpAndSettle();
    expect(find.text('Could not import PDF'), findsOneWidget);
    expect(state.coreInfo.pages.single, same(original));
    await tester.tap(find.text(t.common.done));
    await tester.pumpAndSettle();
    expect(await result, isFalse);
    expect(await state.importPdfFromFilePath('lecture.pdf'), isTrue);
    expect(state.coreInfo.pages, hasLength(3));
    expect(state.coreInfo.pages.last, same(original));
    state.cancelAutosaveAndMarkSaved();
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'a missing PDF page finishes precaching and explains the failure',
    (tester) async {
      PdfrxEntryFunctions.instance = _FakePdfrxEntryFunctions(
        failFirstOpen: true,
      );
      final cache = AssetCache();
      addTearDown(cache.dispose);
      final image = _pdfImage(
        assetCache: cache,
        id: 8,
        pdfPage: 0,
        pdfFile: File('missing.pdf'),
      );
      addTearDown(image.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => image.buildImageWidget(
              context: context,
              overrideBoxFit: null,
              isBackground: true,
              invert: false,
            ),
          ),
        ),
      );
      final ready = image.precache(tester.element(find.byType(MaterialApp)));
      await image.firstLoad();
      await tester.pump();
      expect(ready, completes);
      expect(find.text(t.home.pdfUnavailable), findsOneWidget);
    },
  );

  group('PdfDocumentCache', () {
    test(
      'disables progressive loading for openFile and openData and caches resolved documents synchronously',
      () async {
        final fake = _FakePdfrxEntryFunctions(pageCount: 5);
        PdfrxEntryFunctions.instance = fake;

        final cache = PdfDocumentCache();
        addTearDown(cache.dispose);

        final fileDoc = await cache.load('/tmp/sample.pdf');
        final dataDoc = await cache.load(
          'inline.pdf',
          pdfBytes: Uint8List.fromList([1, 2, 3]),
        );

        expect(fake.progressiveFlagsPassed, equals([false, false]));
        expect(fileDoc.pages.every((page) => page.isLoaded), isTrue);
        expect(dataDoc.pages.every((page) => page.isLoaded), isTrue);

        // Subsequent hits must return the resolved PdfDocument synchronously.
        final cachedHit = cache.load('/tmp/sample.pdf');
        expect(cachedHit, same(fileDoc));
        expect(fake.openCalls, equals(2));
      },
    );

    test(
      'evicts failed loads so retries succeed and disposes in-flight opens cleanly on cache dispose',
      () async {
        final fake = _FakePdfrxEntryFunctions(failFirstOpen: true);
        PdfrxEntryFunctions.instance = fake;

        final cache = PdfDocumentCache();
        await expectLater(
          () async => await cache.load('/tmp/flaky.pdf'),
          throwsA(isA<StateError>()),
        );

        final recovered = await cache.load('/tmp/flaky.pdf');
        expect(recovered.pages, hasLength(4));
        expect(fake.openCalls, equals(2));
        cache.dispose();
        expect(fake.openedDocuments.single.disposed, isTrue);

        // In-flight load interrupted by dispose must be disposed once it finishes.
        final completer = Completer<void>();
        final delayedFake = _FakePdfrxEntryFunctions(openCompleter: completer);
        PdfrxEntryFunctions.instance = delayedFake;

        final delayedCache = PdfDocumentCache();
        final pending = Future.value(delayedCache.load('/tmp/slow.pdf'));
        delayedCache.dispose();
        completer.complete();
        await pending;
        await Future<void>.delayed(Duration.zero);

        expect(delayedFake.openedDocuments.single.disposed, isTrue);

        expect(
          () => delayedCache.load('/tmp/after_dispose.pdf'),
          throwsStateError,
        );
        expect(delayedFake.openCalls, equals(1));
      },
    );
  });

  group('PdfEditorImage multi-page loading without deadlock', () {
    test(
      'firstLoad and repeated loadIn/loadOut complete for pages 2+ without hanging',
      () async {
        final fake = _FakePdfrxEntryFunctions(pageCount: 4);
        PdfrxEntryFunctions.instance = fake;

        final assetCache = AssetCache();
        addTearDown(assetCache.dispose);

        final images = [
          for (var page = 0; page < 4; page++)
            _pdfImage(
              assetCache: assetCache,
              id: page + 1,
              pdfPage: page,
              pdfBytes: Uint8List.fromList([0x25, 0x50, 0x44, 0x46]),
            ),
        ];
        addTearDown(() {
          for (final image in images) {
            image.dispose();
          }
        });

        for (final image in images) {
          await image.loadIn().timeout(const Duration(seconds: 2));
          expect(image.loadedIn, isTrue);
        }

        // Scroll offscreen and back (2nd loadIn awaits _firstLoadCompleter).
        for (final image in images) {
          await image.loadOut();
          expect(image.loadedIn, isFalse);
          await image.loadIn().timeout(const Duration(seconds: 2));
          expect(image.loadedIn, isTrue);
        }
      },
    );

    test(
      'defensively triggers loadPagesProgressively when handed an unloaded progressive PdfDocument',
      () async {
        final fake = _FakePdfrxEntryFunctions(
          pageCount: 3,
          forceProgressiveDocument: true,
        );
        PdfrxEntryFunctions.instance = fake;

        final assetCache = AssetCache();
        addTearDown(assetCache.dispose);

        final page2 = _pdfImage(
          assetCache: assetCache,
          id: 10,
          pdfPage: 2,
          pdfFile: File('/tmp/progressive.pdf'),
        );
        addTearDown(page2.dispose);

        await page2.firstLoad().timeout(const Duration(seconds: 2));

        final doc = fake.openedDocuments.single;
        expect(doc.loadPagesProgressivelyCalls, equals(1));
        expect(doc.pages[2].isLoaded, isTrue);
      },
    );

    test(
      'handles out-of-bounds page index and disposal during in-flight load gracefully',
      () async {
        final completer = Completer<void>();
        final fake = _FakePdfrxEntryFunctions(
          pageCount: 2,
          openCompleter: completer,
        );
        PdfrxEntryFunctions.instance = fake;

        final assetCache = AssetCache();
        addTearDown(assetCache.dispose);

        final disposedMidLoad = _pdfImage(
          assetCache: assetCache,
          id: 20,
          pdfPage: 1,
          pdfFile: File('/tmp/disposed_mid_load.pdf'),
        );

        final loadFuture = disposedMidLoad.firstLoad();
        disposedMidLoad.dispose();
        completer.complete();
        await loadFuture.timeout(const Duration(seconds: 2));

        final outOfBounds = _pdfImage(
          assetCache: assetCache,
          id: 21,
          pdfPage: 99,
          pdfFile: File('/tmp/disposed_mid_load.pdf'),
        );
        addTearDown(outOfBounds.dispose);
        await outOfBounds.firstLoad().timeout(const Duration(seconds: 2));
      },
    );
  });
}
