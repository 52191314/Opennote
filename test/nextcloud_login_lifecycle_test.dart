/// Modified with GPT-6 Codex.
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:saber/data/nextcloud/login_flow.dart';
import 'package:saber/data/nextcloud/nc_http_overrides.dart';

void main() {
  late HttpServer server;
  late Uri serverUrl;

  setUp(() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    serverUrl = Uri(
      scheme: 'http',
      host: server.address.address,
      port: server.port,
    );
  });

  tearDown(() async {
    await server.close(force: true);
    expect(NcHttpOverrides.temporarilyExemptHost, isNull);
  });

  test(
    'a server error finishes authorization instead of leaving the spinner running',
    () async {
      server.listen((request) async {
        request.response.statusCode = HttpStatus.serviceUnavailable;
        await request.response.close();
      });
      final flow = SaberLoginFlow.start(serverUrl: serverUrl);
      try {
        await expectLater(
          flow.future.timeout(const Duration(seconds: 5)),
          throwsA(isNot(isA<TimeoutException>())),
        );
      } finally {
        flow.dispose();
      }
    },
  );

  test(
    'cancelling before the server returns cancels the pending login',
    () async {
      final started = Completer<void>();
      server.listen((request) {
        if (!started.isCompleted) started.complete();
      });
      final flow = SaberLoginFlow.start(serverUrl: serverUrl);
      final cancelled = expectLater(
        flow.future,
        throwsA(isA<TimeoutException>()),
      );
      await started.future.timeout(const Duration(seconds: 5));
      flow.dispose();
      await cancelled;
      flow.dispose();
    },
  );
}
