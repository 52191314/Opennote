/// Modified with GPT-6 Codex.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html;
import 'package:url_launcher/url_launcher.dart';

/// Offline copies of the same documents published on the project site.
enum LegalDocument {
  terms('Terms of Use', 'docs/terms.html'),
  privacy('Privacy Policy', 'docs/privacy-policy.html');

  const LegalDocument(this.title, this.asset);

  /// Navigation title for the document.
  final String title;

  /// HTML file packaged in the application bundle.
  final String asset;

  /// Opens the document above the current sheet, preserving its state.
  Future<void> show(BuildContext context) =>
      Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute<void>(builder: (_) => _DocumentPage(document: this)),
      );
}

class _DocumentPage extends StatefulWidget {
  const _DocumentPage({required this.document});
  final LegalDocument document;

  @override
  State<_DocumentPage> createState() => _DocumentPageState();
}

class _DocumentPageState extends State<_DocumentPage> {
  late final _source = _load();

  Future<List<dom.Element>> _load() async {
    final source = html.parse(
      await rootBundle.loadString(widget.document.asset),
    );
    return source.querySelectorAll(
      'header p, .meta-badge, section h2, section h3, section > p, section .callout, section li, section tr',
    );
  }

  String _text(dom.Element element) =>
      element.text.replaceAll(RegExp(r'\s+'), ' ').trim();

  Future<void> _open(String href) async {
    if (href.startsWith('./')) {
      final target = href.startsWith('./terms.html')
          ? LegalDocument.terms
          : LegalDocument.privacy;
      await target.show(context);
      return;
    }
    final uri = Uri.parse(href);
    if (!const {'https', 'mailto'}.contains(uri.scheme)) return;
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } on PlatformException {
      // Keep the address available when Mail or a browser is unavailable.
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(href),
        action: SnackBarAction(
          label: MaterialLocalizations.of(context).copyButtonLabel,
          onPressed: () => Clipboard.setData(ClipboardData(text: href)),
        ),
      ),
    );
  }

  Widget _block(dom.Element element) {
    final styles = Theme.of(context).textTheme;
    final heading = element.localName == 'h2' || element.localName == 'h3';
    final text = switch (element.localName) {
      'tr' => element.children.map(_text).join('\n'),
      'li' => '\u2022 ${_text(element)}',
      _ => _text(element),
    };
    return Padding(
      padding: EdgeInsets.only(top: heading ? 22 : 10, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: heading,
            child: Text(
              text,
              style: switch (element.localName) {
                'h2' => styles.titleLarge,
                'h3' => styles.titleMedium,
                _ => styles.bodyLarge?.copyWith(height: 1.45),
              },
            ),
          ),
          for (final link in element.querySelectorAll('a[href]'))
            TextButton(
              onPressed: () => _open(link.attributes['href']!),
              child: Text(_text(link)),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.document.title)),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: FutureBuilder(
            future: _source,
            builder: (context, snapshot) {
              if (snapshot.hasError)
                return const Text('This document could not be opened.');
              final blocks = snapshot.data;
              if (blocks == null)
                return const CircularProgressIndicator.adaptive();
              return SelectionArea(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                  itemCount: blocks.length,
                  itemBuilder: (_, i) => _block(blocks[i]),
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
}
