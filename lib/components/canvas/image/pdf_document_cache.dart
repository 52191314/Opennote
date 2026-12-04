/// 🤖 Modified with Google Antigravity
library;

import 'dart:async';
import 'dart:typed_data';

import 'package:pdfrx/pdfrx.dart';

/// Caches opened [PdfDocument] instances keyed by file path or asset id.
class PdfDocumentCache {
  final Map<String, FutureOr<PdfDocument>> _cache = {};
  var _disposed = false;

  /// Loads a PDF document from [filePath].
  ///
  /// If [pdfBytes] are provided, they are used instead of reading from disk.
  /// Progressive loading is disabled so every page loads its metadata and
  /// dimensions immediately without deadlocking [PdfPage.ensureLoaded].
  FutureOr<PdfDocument> load(String filePath, {Uint8List? pdfBytes}) {
    if (_disposed) {
      throw StateError('PdfDocumentCache has already been disposed');
    }
    return _cache[filePath] ??= _loadCacheMiss(filePath, pdfBytes: pdfBytes);
  }

  Future<PdfDocument> _loadCacheMiss(
    String filePath, {
    Uint8List? pdfBytes,
  }) async {
    try {
      final document = await (pdfBytes == null
          ? PdfDocument.openFile(filePath, useProgressiveLoading: false)
          : PdfDocument.openData(
              pdfBytes,
              useProgressiveLoading: false,
              sourceName: filePath,
            ));
      if (!_disposed) {
        _cache[filePath] = document;
      }
      return document;
    } catch (_) {
      _cache.remove(filePath);
      rethrow;
    }
  }

  /// Disposes all cached [PdfDocument] instances and clears the cache.
  void dispose() {
    _disposed = true;
    final entries = _cache.values.toList();
    _cache.clear();
    for (final entry in entries) {
      if (entry is PdfDocument) {
        unawaited(entry.dispose());
        continue;
      }
      unawaited(
        entry.then((document) => document.dispose(), onError: (_, _) {}),
      );
    }
  }
}
