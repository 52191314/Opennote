/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saber/components/settings/icloud_sync_card.dart';
import 'package:saber/components/settings/nextcloud_profile.dart';
import 'package:saber/data/file_manager/file_manager.dart';
import 'package:saber/data/flavor_config.dart';
import 'package:saber/data/input/apple_pencil_service.dart';
import 'package:saber/data/prefs.dart';
import 'package:saber/data/sync/icloud_sync_service.dart';
import 'package:saber/i18n/strings.g.dart';
import 'package:saber/pages/home/settings.dart';
import 'package:stow_plain/stow_plain.dart';

import '../../utils/test_mock_channel_handlers.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    setupMockPathProvider();
    FlavorConfig.setup();
    FileManager.documentsDirectory = '/test_documents';
    stows.sentryConsent.value = .granted;
  });

  tearDown(() {
    NextcloudProfile.forceLoginStep = null;
    ICloudSyncService.resetInstanceForTesting();
    ApplePencilService.hoverEnabledStow.value = true;
    ApplePencilService.autoPencilModeStow.value = true;
  });

  Widget wrapWithApp(
    Widget child, {
    TargetPlatform platform = TargetPlatform.iOS,
    ThemeMode themeMode = ThemeMode.light,
    Size size = const Size(390, 844),
  }) {
    return TranslationProvider(
      child: MaterialApp(
        theme: ThemeData.light(useMaterial3: true).copyWith(platform: platform),
        darkTheme: ThemeData.dark(
          useMaterial3: true,
        ).copyWith(platform: platform),
        themeMode: themeMode,
        home: MediaQuery(
          data: MediaQueryData(size: size),
          child: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    );
  }

  group('ICloudSyncCard', () {
    testWidgets('displays signed-out guidance and privacy reassurance', (
      tester,
    ) async {
      const channel = MethodChannel('test/icloud_signed_out');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        if (call.method == 'isAvailable') {
          return {'available': false, 'accountStatus': 'signed_out'};
        }
        return null;
      });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        ),
      );

      final stow = PlainStow<bool>('test_icloud_signed_out', false);
      final service = ICloudSyncService(
        channel: channel,
        enabledStow: stow,
        isApplePlatform: true,
        localRootPathProvider: () => '/test_documents',
      );
      await service.checkAvailability();

      await tester.pumpWidget(wrapWithApp(ICloudSyncCard(service: service)));
      await tester.pumpAndSettle();

      expect(find.text('Sign in to iCloud in Apple Settings'), findsWidgets);
      expect(find.text(ICloudSyncCard.privacyReassurance), findsOneWidget);
      expect(
        tester.getSize(find.byKey(const ValueKey('icloud-sync-toggle'))).height,
        greaterThanOrEqualTo(44),
      );
      expect(
        tester
            .getSize(find.byKey(const ValueKey('icloud-sync-now-button')))
            .height,
        greaterThanOrEqualTo(44),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('toggle enables sync and Sync Now shows Syncing -> Synced', (
      tester,
    ) async {
      const channel = MethodChannel('test/icloud_sync_flow');
      final syncCompleter = Completer<Map<String, Object?>>();
      var syncCallCount = 0;

      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        switch (call.method) {
          case 'isAvailable':
            return {
              'available': true,
              'accountStatus': 'available',
              'containerPath': '/icloud/Documents',
            };
          case 'listRemoteFiles':
            return [
              {
                'relativePath': 'Math.sbn2',
                'modifiedAt': '2026-12-17T10:00:00Z',
                'sizeBytes': 1024,
                'downloadStatus': 'current',
              },
            ];
          case 'syncNow':
            syncCallCount++;
            if (syncCallCount == 1) {
              return {
                'ok': true,
                'uploadedCount': 1,
                'downloadedCount': 0,
                'conflictCount': 0,
                'syncedAt': '2026-12-17T10:01:00Z',
              };
            }
            return syncCompleter.future;
        }
        return null;
      });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        ),
      );

      final stow = PlainStow<bool>('test_icloud_flow', false);
      final service = ICloudSyncService(
        channel: channel,
        enabledStow: stow,
        isApplePlatform: true,
        localRootPathProvider: () => '/test_documents',
      );
      await service.checkAvailability();

      await tester.pumpWidget(
        wrapWithApp(
          ICloudSyncCard(service: service),
          themeMode: ThemeMode.dark,
          size: const Size(360, 640),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Off'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('icloud-sync-toggle')));
      await tester.pumpAndSettle();

      expect(service.isEnabled, isTrue);
      expect(find.text('Synced'), findsOneWidget);

      // Second manual Sync Now shows Syncing... while in flight.
      await tester.tap(find.byKey(const ValueKey('icloud-sync-now-button')));
      await tester.pump();

      expect(find.text('Syncing...'), findsOneWidget);

      syncCompleter.complete({
        'ok': true,
        'uploadedCount': 2,
        'downloadedCount': 1,
        'conflictCount': 0,
        'syncedAt': '2026-12-17T10:05:00Z',
      });
      await tester.pumpAndSettle();

      expect(find.text('Synced'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('SettingsPage Wave 2 iOS integrations', () {
    testWidgets(
      'renders ICloudSyncCard and Apple Pencil Pro/Hover settings on iOS',
      (tester) async {
        NextcloudProfile.forceLoginStep = .nc;
        final service = ICloudSyncService(
          enabledStow: PlainStow<bool>('test_settings_icloud', false),
          isApplePlatform: true,
          registerMethodCallHandler: false,
          localRootPathProvider: () => '/test_documents',
        );
        ICloudSyncService.setInstanceForTesting(service);

        await tester.pumpWidget(
          TranslationProvider(
            child: MaterialApp(
              theme: ThemeData.light(
                useMaterial3: true,
              ).copyWith(platform: TargetPlatform.iOS),
              home: const SettingsPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('icloud-sync-toggle')),
          findsOneWidget,
        );
        expect(find.text(ICloudSyncCard.privacyReassurance), findsOneWidget);

        // Filter to Stylus & Canvas to verify Apple Pencil Pro & Hover rows.
        final stylusChip = find.byKey(
          const ValueKey('settings-category-stylusCanvas'),
        );
        await tester.ensureVisible(stylusChip);
        await tester.pumpAndSettle();
        await tester.tap(stylusChip);
        await tester.pumpAndSettle();

        final hoverSwitch = find.byKey(
          const ValueKey('settings-apple-pencil-hover'),
        );
        await tester.ensureVisible(hoverSwitch);
        await tester.pumpAndSettle();
        expect(hoverSwitch, findsOneWidget);
        expect(
          find.byKey(const ValueKey('settings-apple-pencil-auto-mode')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('settings-apple-pencil-double-tap')),
          findsOneWidget,
        );

        await tester.tap(hoverSwitch);
        await tester.pumpAndSettle();
        expect(ApplePencilService.hoverEnabledStow.value, isFalse);

        expect(tester.takeException(), isNull);
      },
    );
  });
}
