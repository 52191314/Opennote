/// Modified with GPT-6 Codex.
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_screenshot/golden_screenshot.dart';
import 'package:saber/components/home/notebook_shelf.dart';
import 'package:saber/components/home/rename_note_button.dart';
import 'package:saber/components/navbar/horizontal_navbar.dart';
import 'package:saber/components/navbar/vertical_navbar.dart';
import 'package:saber/components/theming/saber_theme.dart';
import 'package:saber/data/file_manager/file_manager.dart';
import 'package:saber/data/flavor_config.dart';
import 'package:saber/data/prefs.dart';
import 'package:saber/i18n/strings.g.dart';
import 'package:saber/pages/editor/editor.dart';
import 'package:saber/pages/home/browse.dart';
import 'package:saber/pages/home/home.dart';

import '../../utils/test_mock_channel_handlers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    FlavorConfig.setup();
    setupMockPathProvider();
    setupMockPrinting();
    stows.sentryConsent.value = .granted;
    stows.platform.value = .iOS;
    await FileManager.init(shouldWatchRootDirectory: false);
  });

  setUp(() {
    BrowsePage.overrideChildren = DirectoryChildren(['Classes'], ['Chemistry']);
    stows.useNotebookShelf.value = true;
  });

  tearDown(() => BrowsePage.overrideChildren = null);

  Widget host(Widget child, {double scale = 1}) => MaterialApp(
    theme: SaberTheme.createThemeFromSeed(Colors.blue, .light, .iOS),
    builder: (context, app) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(scale)),
      child: app!,
    ),
    home: TranslationProvider(child: child),
  );

  testGoldens('library adapts to rotation with larger type and safe areas', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    tester.view.padding = const FakeViewPadding(top: 20);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      host(const HomePage(subpage: 'browse', path: ''), scale: 1.6),
    );
    await tester.loadAssets();
    await tester.pumpAndSettle();
    expect(find.byType(HorizontalNavbar), findsOneWidget);
    tester.view.physicalSize = const Size(844, 390);
    tester.view.padding = const FakeViewPadding(
      left: 44,
      right: 44,
      bottom: 21,
    );
    await tester.pumpAndSettle();
    expect(find.byType(VerticalNavbar), findsOneWidget);
    expect(
      tester.getTopLeft(find.byType(VerticalNavbar)).dx,
      greaterThanOrEqualTo(44),
    );
    expect(tester.takeException(), isNull);
  });

  testGoldens('folder filter and view toggle keep editor preferences intact', (
    tester,
  ) async {
    await tester.pumpWidget(host(const BrowsePage()));
    await tester.loadAssets();
    await tester.pumpAndSettle();
    final studio = stows.opennoteUiMode.value;
    expect(find.byType(NotebookShelf), findsOneWidget);
    await tester.tap(find.text('Folders'));
    await tester.pumpAndSettle();
    expect(find.byType(NotebookShelf), findsNothing);
    expect(find.text('Classes'), findsOneWidget);
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    expect(find.byType(NotebookShelf), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('StudioViewToggle')));
    await tester.pumpAndSettle();
    expect(stows.useNotebookShelf.value, isFalse);
    expect(stows.opennoteUiMode.value, studio);
  });

  testGoldens('iPad sidebar can collapse and expand without clipping', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1024, 768);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(host(const HomePage(subpage: 'browse', path: '')));
    await tester.loadAssets();
    await tester.pumpAndSettle();
    for (final action in ['Collapse sidebar', 'Expand sidebar']) {
      await tester.tap(find.byTooltip(action));
      await tester.pump();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('return key on a stale note leaves the rename error visible', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        Scaffold(
          body: RenameNoteButton(
            existingPath: '/Missing-rename-source',
            unselectNotes: () => fail('Did not rename'),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(RenameNoteButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'Fresh name');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text(t.home.renameNote.failed), findsOneWidget);
  });

  testWidgets(
    'new notebook rejects invalid and duplicate paths before opening the editor',
    (tester) async {
      String? created;
      await tester.pumpWidget(
        host(
          Scaffold(
            body: NotebookShelf(
              directory: '/Classes',
              notes: const ['/Classes/Chemistry'],
              folders: const [],
              onOpenNote: (_) {},
              onOpenFolder: (_) {},
              onCreateNote: (path) => created = path,
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('shelf-new-notebook')));
      await tester.pumpAndSettle();
      Future<void> submit(String name) async {
        await tester.enterText(find.byType(EditableText), name);
        await tester.tap(find.byKey(const ValueKey('shelf-create-confirm')));
        await tester.pumpAndSettle();
      }

      await submit('a/b');
      expect(created, isNull);
      await submit(' Chemistry ');
      expect(created, isNull);
      expect(find.text(t.home.renameNote.noteNameExists), findsOneWidget);
      await submit(' Biology ');
      expect(created, '/Classes/Biology');
    },
  );

  testGoldens(
    'leaving while loading does not dispose the next editor placeholder',
    (tester) async {
      for (var i = 0; i < 2; i++) {
        await tester.pumpWidget(host(Editor(path: '/Chemistry')));
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        expect(tester.takeException(), isNull);
      }
    },
  );
}
