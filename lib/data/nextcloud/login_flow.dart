/// Modified with GPT-6 Codex.
/// 🤖 Generated wholely or partially with Google Antigravity
library;

import 'dart:async';

import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:logging/logging.dart';
import 'package:nextcloud/core.dart';
import 'package:nextcloud/nextcloud.dart';
import 'package:saber/data/nextcloud/nc_http_overrides.dart';
import 'package:saber/data/nextcloud/nextcloud_client_extension.dart';

class SaberLoginFlow {
  SaberLoginFlow.start({required this.serverUrl}) {
    NcHttpOverrides.tempAcceptBadCertificateFrom(serverUrl);
    unawaited(_run());
  }

  final Uri serverUrl;

  final _client = NextcloudClientExtension.newHttpClient();
  final _result = Completer<LoginFlowV2Credentials>();
  final _log = Logger('SaberLoginFlow');

  /// Resolves once Nextcloud authorizes the app, or fails on cancellation.
  Future<LoginFlowV2Credentials> get future => _result.future;

  LoginFlowV2? _init;
  Timer? _pollTimer;
  Timer? _timeout;
  var _opening = false;

  /// Reopens the browser if the user closed it before granting access.
  Future<void> openLoginUrl() async {
    final init = _init;
    if (init == null || _opening || _result.isCompleted) return;
    _opening = true;
    try {
      await FlutterWebAuth2.authenticate(
        url: init.login,
        callbackUrlScheme: 'nc',
      );
    } on Exception {
      _log.fine('Nextcloud authorization window closed');
    } finally {
      _opening = false;
    }
  }

  Future<void> _run() async {
    _timeout = Timer(const Duration(minutes: 5), () {
      _fail(TimeoutException('Nextcloud authorization expired'));
    });
    try {
      final api = NextcloudClient(
        serverUrl,
        httpClient: _client,
      ).core.clientFlowLoginV2;
      final init = (await api.init().timeout(const Duration(seconds: 20))).body;
      if (_result.isCompleted) return;
      _init = init;
      unawaited(openLoginUrl());
      final request = ClientFlowLoginV2PollRequestApplicationJson(
        (b) => b..token = init.poll.token,
      );

      Future<void> poll() async {
        if (_result.isCompleted) return;
        try {
          final response = await api
              .poll($body: request)
              .timeout(const Duration(seconds: 20));
          if (!_result.isCompleted) _result.complete(response.body);
          _timeout?.cancel();
        } on DynamiteStatusCodeException catch (error) {
          if (error.statusCode == 404 && !_result.isCompleted) {
            _pollTimer = Timer(const Duration(seconds: 1), poll);
          } else {
            _fail(error);
          }
        } catch (error) {
          _fail(error);
        }
      }

      _pollTimer = Timer(const Duration(seconds: 1), poll);
    } catch (error) {
      _fail(error);
    }
  }

  void _fail(Object error) {
    _pollTimer?.cancel();
    _timeout?.cancel();
    if (!_result.isCompleted) _result.completeError(error);
  }

  /// Stops the active request and prevents pending callbacks from restarting it.
  void dispose() {
    _fail(TimeoutException('Login cancelled'));
    _client.close();
    if (NcHttpOverrides.temporarilyExemptHost == serverUrl.host) {
      NcHttpOverrides.temporarilyExemptHost = null;
    }
  }
}
