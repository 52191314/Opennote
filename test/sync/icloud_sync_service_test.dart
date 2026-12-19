/// 🤖 Generated wholely or partially with Google Antigravity (storekit-dart-bridge agent)
library;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saber/data/sync/icloud_sync_service.dart';
import 'package:stow_plain/stow_plain.dart';

const _channel = MethodChannel(ICloudSyncService.channelName);

void _mock(Future<Object?> Function(MethodCall call) handler) {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(_channel, handler);
}

Future<void> _push(String method, Object? args) async {
  await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .handlePlatformMessage(
        _channel.name,
        const StandardMethodCodec().encodeMethodCall(MethodCall(method, args)),
        (_) {},
      );
  await Future<void>.delayed(Duration.zero);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
    ICloudSyncService.resetInstanceForTesting();
  });

  group('channel & availability', () {
    test('uses canonical channel and container id', () {
      expect(ICloudSyncService.channelName, 'com.opennote.app/icloud_sync');
      expect(ICloudSyncService.containerId, 'iCloud.com.opennote.app');
    });

    test('non-Apple platform stays unavailable and no-ops cleanly', () async {
      final calls = <String>[];
      _mock((call) async {
        calls.add(call.method);
        return {'available': true};
      });

      final service = ICloudSyncService(isApplePlatform: false);
      addTearDown(service.dispose);

      expect(service.value.status, ICloudSyncStatus.unavailable);
      expect(service.isSupportedPlatform, isFalse);

      final avail = await service.checkAvailability();
      expect(avail.available, isFalse);
      expect(await service.setEnabled(true), isFalse);
      expect(service.isEnabled, isFalse);

      final sync = await service.syncNow();
      expect(sync.ok, isFalse);
      expect((await service.uploadNote('/a', 'a.sbn2')).ok, isFalse);
      expect(await service.listRemoteFiles(), isEmpty);
      expect(calls, isEmpty);
    });

    test(
      'MissingPluginException falls back gracefully to unavailable',
      () async {
        final service = ICloudSyncService(isApplePlatform: true);
        addTearDown(service.dispose);

        final avail = await service.checkAvailability();
        expect(avail.available, isFalse);
        expect(service.value.status, ICloudSyncStatus.unavailable);
        expect(await service.setEnabled(true), isFalse);
      },
    );

    test('signed_out reports needsICloudSignIn and blocks enabling', () async {
      _mock((call) async {
        if (call.method == 'isAvailable') {
          return {
            'available': false,
            'containerPath': null,
            'accountStatus': 'signed_out',
          };
        }
        return null;
      });

      final service = ICloudSyncService(isApplePlatform: true);
      addTearDown(service.dispose);

      final avail = await service.checkAvailability();
      expect(avail.available, isFalse);
      expect(avail.accountStatus, ICloudAccountStatus.signedOut);
      expect(service.value.needsICloudSignIn, isTrue);
      expect(service.value.status, ICloudSyncStatus.unavailable);

      expect(await service.setEnabled(true), isFalse);
      expect(service.isEnabled, isFalse);
    });
  });

  group('state transitions & sync operations', () {
    test(
      'setEnabled toggles disabled <-> idle and syncNow transitions syncing -> synced',
      () async {
        final now = DateTime.utc(2026, 12, 17, 22, 0);
        final seenStatuses = <ICloudSyncStatus>[];
        final stow = PlainStow<bool>('icloudSyncTest', false, volatile: true);
        final recordedCalls = <MethodCall>[];

        _mock((call) async {
          recordedCalls.add(call);
          switch (call.method) {
            case 'isAvailable':
              return {
                'available': true,
                'containerPath':
                    '/var/mobile/Library/Mobile Documents/iCloud~com~opennote~app/Documents',
                'accountStatus': 'available',
              };
            case 'syncNow':
              return {
                'ok': true,
                'uploadedCount': 2,
                'downloadedCount': 1,
                'conflictCount': 1,
                'syncedAt': '2026-12-17T22:00:05Z',
              };
            case 'listRemoteFiles':
              return [
                {
                  'relativePath': 'Notes/Calc.sbn2',
                  'modifiedAt': '2026-12-17T22:00:05Z',
                  'sizeBytes': 2048,
                  'downloadStatus': 'current',
                },
                {
                  'relativePath': 'Notes/Physics.sbn2',
                  'modifiedAt': '2026-12-17T21:55:00Z',
                  'sizeBytes': 4096,
                  'downloadStatus': 'current',
                },
              ];
            default:
              return null;
          }
        });

        final service = ICloudSyncService(
          isApplePlatform: true,
          enabledStow: stow,
          localRootPathProvider: () => '/docs/opennote',
          clock: () => now,
        );
        addTearDown(service.dispose);
        service.addListener(() => seenStatuses.add(service.value.status));

        await service.initialize();
        expect(service.value.status, ICloudSyncStatus.disabled);
        expect(service.value.accountStatus, ICloudAccountStatus.available);

        expect(await service.setEnabled(true), isTrue);
        expect(stow.value, isTrue);
        expect(service.value.status, ICloudSyncStatus.idle);

        final result = await service.syncNow();
        expect(result.ok, isTrue);
        expect(result.uploadedCount, 2);
        expect(result.downloadedCount, 1);
        expect(result.conflictCount, 1);

        expect(
          seenStatuses,
          containsAllInOrder([
            ICloudSyncStatus.disabled,
            ICloudSyncStatus.idle,
            ICloudSyncStatus.syncing,
            ICloudSyncStatus.synced,
          ]),
        );
        expect(service.value.syncedFileCount, 2);
        expect(service.value.lastConflictCount, 1);
        expect(
          service.value.lastSyncedAt,
          DateTime.utc(2026, 12, 17, 22, 0, 5),
        );

        final syncCall = recordedCalls.firstWhere((c) => c.method == 'syncNow');
        expect((syncCall.arguments as Map)['localRootPath'], '/docs/opennote');

        expect(await service.setEnabled(false), isTrue);
        expect(stow.value, isFalse);
        expect(service.value.status, ICloudSyncStatus.disabled);
      },
    );

    test('syncNow surfaces calm error state on native failure', () async {
      final stow = PlainStow<bool>('icloudSyncErr', true, volatile: true);
      _mock((call) async {
        if (call.method == 'syncNow') {
          return {'ok': false, 'errorMessage': 'iCloud storage is full.'};
        }
        return null;
      });

      final service = ICloudSyncService(
        isApplePlatform: true,
        enabledStow: stow,
      );
      addTearDown(service.dispose);

      final result = await service.syncNow(localRootPath: '/docs');
      expect(result.ok, isFalse);
      expect(service.value.status, ICloudSyncStatus.error);
      expect(service.value.errorMessage, 'iCloud storage is full.');
    });

    test(
      'uploadNote, downloadFile, deleteFile, and listRemoteFiles honor Channel A',
      () async {
        final stow = PlainStow<bool>('icloudOps', true, volatile: true);
        final calls = <MethodCall>[];
        _mock((call) async {
          calls.add(call);
          return switch (call.method) {
            'uploadFile' => {'ok': true, 'modifiedAt': '2026-12-17T22:01:00Z'},
            'downloadFile' => {'ok': true, 'localPath': '/docs/Welcome.sbn2'},
            'deleteFile' => {'ok': true},
            'listRemoteFiles' => [
              {
                'relativePath': 'Welcome.sbn2',
                'modifiedAt': '2026-12-17T22:01:00Z',
                'sizeBytes': 1024,
                'downloadStatus': 'downloading',
              },
            ],
            _ => null,
          };
        });

        final service = ICloudSyncService(
          isApplePlatform: true,
          enabledStow: stow,
        );
        addTearDown(service.dispose);

        final upload = await service.uploadNote(
          '/docs/Welcome.sbn2',
          'Welcome.sbn2',
        );
        expect(upload.ok, isTrue);
        expect(service.value.status, ICloudSyncStatus.synced);
        expect(service.value.lastSyncedAt, DateTime.utc(2026, 12, 17, 22, 1));

        final download = await service.downloadFile(
          'Welcome.sbn2',
          '/docs/Welcome.sbn2',
        );
        expect(download.ok, isTrue);
        expect(download.localPath, '/docs/Welcome.sbn2');

        final del = await service.deleteFile('Welcome.sbn2');
        expect(del.ok, isTrue);

        final files = await service.listRemoteFiles();
        expect(files.single.relativePath, 'Welcome.sbn2');
        expect(files.single.downloadStatus, ICloudDownloadStatus.downloading);
        expect(calls.map((c) => c.method).toList(), [
          'uploadFile',
          'downloadFile',
          'deleteFile',
          'listRemoteFiles',
        ]);
      },
    );
  });

  group('remote push events', () {
    test(
      'onICloudFilesChanged notifies stream and direct callback listener',
      () async {
        final service = ICloudSyncService(isApplePlatform: true);
        addTearDown(service.dispose);

        final streamEvents = <ICloudFilesChangedEvent>[];
        final callbackEvents = <ICloudFilesChangedEvent>[];
        final sub = service.remoteChanges.listen(streamEvents.add);
        addTearDown(sub.cancel);
        service.setRemoteChangeListener(callbackEvents.add);

        await _push('onICloudFilesChanged', {
          'changedPaths': ['Chem/Lab1.sbn2', 'Welcome.sbn2'],
          'timestamp': '2026-12-17T22:10:00Z',
        });

        expect(streamEvents, hasLength(1));
        expect(callbackEvents, hasLength(1));
        expect(streamEvents.single.changedPaths, [
          'Chem/Lab1.sbn2',
          'Welcome.sbn2',
        ]);
        expect(
          streamEvents.single.timestamp,
          DateTime.utc(2026, 12, 17, 22, 10),
        );
      },
    );
  });
}
