/// Modified with GPT-6 Codex.
/// 🤖 Generated wholely or partially with Google Antigravity
library;

import 'dart:async';
import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:nextcloud/core.dart';
import 'package:nextcloud/nextcloud.dart';
import 'package:saber/components/settings/legal_document.dart';
import 'package:saber/components/theming/adaptive_circular_progress_indicator.dart';
import 'package:saber/data/nextcloud/login_flow.dart';
import 'package:saber/data/nextcloud/nextcloud_client_extension.dart';
import 'package:saber/data/prefs.dart';
import 'package:saber/i18n/strings.g.dart';
import 'package:saber/pages/user/login.dart';
import 'package:url_launcher/url_launcher.dart';

class NcLoginStep extends StatefulHookWidget {
  const NcLoginStep({super.key, required this.recheckCurrentStep});

  final void Function() recheckCurrentStep;

  /// Returns whether [url] is a valid HTTP or HTTPS Nextcloud server URL.
  static bool isValidServerUrl(String url) {
    if (url.isEmpty || url.contains(' ')) return false;
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    if (uri.scheme != 'http' && uri.scheme != 'https') return false;
    final host = uri.host;
    if (host.isEmpty || uri.authority.endsWith(':')) return false;
    if (host == 'localhost') return true;
    if (!host.contains('.')) return false;

    final segments = host.split('.');
    if (segments.length < 2 || segments.any((s) => s.isEmpty)) return false;
    final isIpv4 =
        segments.length == 4 &&
        segments.every((s) {
          final octet = int.tryParse(s);
          return octet != null && octet >= 0 && octet <= 255;
        });
    return isIpv4 || segments.last.length >= 2;
  }

  @override
  State<NcLoginStep> createState() => _NcLoginStepState();
}

class _NcLoginStepState extends State<NcLoginStep> {
  static const width = 400.0;

  static const ncColor = Color(0xFF0082c9);

  Future<void> _signIn(String url) async {
    final completed = await showAdaptiveDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _LoginFlowDialog(server: Uri.parse(url)),
    );
    if (mounted && completed == true) widget.recheckCurrentStep();
  }

  static String _prependHttpsIfMissing(String url) =>
      url.startsWith(RegExp(r'https?://')) ? url : 'https://$url';

  @override
  Widget build(BuildContext context) {
    final serverUrlController = useTextEditingController();

    final isServerUrlValid = useListenableSelector(serverUrlController, () {
      final url = _prependHttpsIfMissing(serverUrlController.text.trim());
      return NcLoginStep.isValidServerUrl(url);
    });

    void submit() {
      if (!isServerUrlValid) return;
      final url = _prependHttpsIfMissing(serverUrlController.text.trim());
      serverUrlController.text = url;
      unawaited(_signIn(url));
    }

    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final screenHeight = MediaQuery.sizeOf(context).height;
    return ListView(
      padding: .symmetric(
        horizontal: screenWidth > width ? (screenWidth - width) / 2 : 16,
        vertical: 16,
      ),
      children: [
        const SizedBox(height: 16),
        if (screenHeight > 500) ...[
          SvgPicture.asset(
            'assets/images/undraw_cloud_sync_re_02p1.svg',
            width: width,
            height: min(width * 576 / 844.6693, screenHeight * 0.25),
            excludeFromSemantics: true,
          ),
          SizedBox(height: min(64, screenHeight * 0.05)),
        ],
        Text(
          t.login.ncLoginStep.whereToStoreData,
          style: textTheme.headlineSmall,
        ),
        Text.rich(
          t.login.form.agreeToPrivacyPolicy(
            linkToPrivacyPolicy: (text) => TextSpan(
              text: text,
              style: TextStyle(color: colorScheme.primary),
              recognizer: TapGestureRecognizer()
                ..onTap = () {
                  LegalDocument.privacy.show(context);
                },
            ),
          ),
        ),
        const SizedBox(height: 32),
        Text.rich(
          t.login.signup(
            linkToSignup: (text) => TextSpan(
              text: text,
              style: TextStyle(color: colorScheme.primary),
              recognizer: TapGestureRecognizer()
                ..onTap = () {
                  launchUrl(NcLoginPage.signupUrl);
                },
            ),
          ),
        ),
        const SizedBox(height: 32),
        Row(
          mainAxisAlignment: .end,
          children: [
            SvgPicture.asset(
              'assets/images/nextcloud-logo.svg',
              width: 32,
              height: 32,
            ),
            const SizedBox(width: 16),
            Expanded(child: Text('Nextcloud', style: textTheme.headlineSmall)),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          autocorrect: false,
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.go,
          onSubmitted: (_) => submit(),
          autofillHints: const [AutofillHints.url],
          controller: serverUrlController,
          decoration: InputDecoration(
            labelText: t.login.ncLoginStep.serverUrl,
            hintText: 'https://nc.example.com',
          ),
        ),
        const SizedBox(height: 4),
        ElevatedButton(
          onPressed: isServerUrlValid ? submit : null,
          style: buttonColorStyle(ncColor),
          child: Text(t.login.ncLoginStep.loginWithNextcloud),
        ),
      ],
    );
  }

  static ButtonStyle buttonColorStyle(Color primary, [Color? onPrimary]) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primary,
      primary: primary,
      onPrimary: onPrimary,
    );
    return ElevatedButton.styleFrom(
      backgroundColor: colorScheme.primary,
      foregroundColor: colorScheme.onPrimary,
    );
  }
}

class _LoginFlowDialog extends StatefulWidget {
  const _LoginFlowDialog({required this.server});
  final Uri server;

  @override
  State<_LoginFlowDialog> createState() => _LoginFlowDialogState();
}

class _LoginFlowDialogState extends State<_LoginFlowDialog> {
  late final _flow = SaberLoginFlow.start(serverUrl: widget.server);
  final _client = NextcloudClientExtension.newHttpClient();
  var _failed = false;
  var _checkingAccount = false;
  var _cancelled = false;

  @override
  void initState() {
    super.initState();
    unawaited(_authorize());
  }

  @override
  void dispose() {
    _flow.dispose();
    _client.close();
    super.dispose();
  }

  Future<void> _authorize() async {
    try {
      final credentials = await _flow.future;
      if (!mounted || _cancelled) return;
      setState(() => _checkingAccount = true);
      final client = NextcloudClient(
        Uri.parse(credentials.server),
        loginName: credentials.loginName,
        appPassword: credentials.appPassword,
        httpClient: _client,
      );
      final username = await client.getUsername().timeout(
        const Duration(seconds: 20),
      );
      if (!mounted || _cancelled) return;
      stows.url.value =
          credentials.server ==
              NextcloudClientExtension.defaultNextcloudUri.toString()
          ? ''
          : credentials.server;
      stows.username.value = username;
      stows.ncPassword.value = credentials.appPassword;
      stows.encPassword.value = '';
      stows.pfp.value = null;
      unawaited(_loadAvatar(credentials, username));
      Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted && !_cancelled) setState(() => _failed = true);
    }
  }

  Future<void> _loadAvatar(
    LoginFlowV2Credentials credentials,
    String username,
  ) async {
    final httpClient = NextcloudClientExtension.newHttpClient();
    try {
      final client = NextcloudClient(
        Uri.parse(credentials.server),
        loginName: credentials.loginName,
        appPassword: credentials.appPassword,
        httpClient: httpClient,
      );
      final response = await client.core.avatar
          .getAvatar(userId: username, size: AvatarGetAvatarSize.$512)
          .timeout(const Duration(seconds: 15));
      if (stows.username.value == username &&
          stows.ncPassword.value == credentials.appPassword) {
        stows.pfp.value = response.body;
      }
    } on Exception {
      // A missing avatar should not interrupt sign-in.
    } finally {
      httpClient.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final labels = t.login.ncLoginStep.loginFlow;
    return PopScope<bool>(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _cancelled = true;
      },
      child: AlertDialog.adaptive(
        title: Text(_failed ? t.login.title : labels.pleaseAuthorize),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_failed)
                Text(t.login.encLoginStep.connectionFailed)
              else ...[
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: AdaptiveCircularProgressIndicator(),
                ),
                if (!_checkingAccount) ...[
                  Text(labels.followPrompts),
                  TextButton(
                    onPressed: _flow.openLoginUrl,
                    child: Text(labels.browserDidntOpen),
                  ),
                ],
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(_failed ? t.common.done : t.common.cancel),
          ),
        ],
      ),
    );
  }
}
