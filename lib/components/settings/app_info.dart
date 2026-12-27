/// Modified with GPT-6 Codex.
/// 🤖 Modified with Claude Code (Claude Opus 5.5); Google Antigravity
/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
library;

import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:saber/components/design_system/opennote_tokens.dart';
import 'package:saber/components/settings/legal_document.dart';
import 'package:saber/components/settings/update_manager.dart';
import 'package:saber/components/theming/saber_theme.dart';
import 'package:saber/data/flavor_config.dart';
import 'package:saber/data/haptics/apple_haptics.dart';
import 'package:saber/data/is_this_a_test.dart';
import 'package:saber/data/prefs.dart';
import 'package:saber/data/version.dart';
import 'package:saber/i18n/strings.g.dart';
import 'package:url_launcher/url_launcher.dart';

/// Displays Opennote's version metadata and opens the branded About dialog.
class AppInfo extends StatelessWidget {
  const AppInfo({super.key});

  /// Numeric Apple App Store ID configured via `--dart-define=APP_STORE_ID=...`
  /// once assigned in App Store Connect.
  static const appStoreId = String.fromEnvironment('APP_STORE_ID');

  /// Whether a valid numeric Apple App Store ID has been configured.
  static bool get hasValidAppStoreId => RegExp(r'^\d+$').hasMatch(appStoreId);

  /// Valid `https://apps.apple.com/app/id<numericId>` URL when [appStoreId] is
  /// configured, or `null` otherwise.
  static Uri? get appStoreUrlOrNull => hasValidAppStoreId
      ? Uri.parse('https://apps.apple.com/app/id$appStoreId')
      : null;

  static final Uri sponsorUrl = Uri.parse(
    'https://github.com/${UpdateManager.repository}',
  );
  static final Uri privacyPolicyUrl = Uri.parse(
    'https://52191314.github.io/Opennote/privacy-policy.html',
  );
  static final Uri termsOfUseUrl = Uri.parse(
    'https://52191314.github.io/Opennote/terms.html',
  );
  static final Uri licenseUrl = Uri.parse(
    'https://github.com/${UpdateManager.repository}/blob/main/LICENSE.md',
  );
  static final Uri releasesUrl = Uri.parse(
    'https://github.com/${UpdateManager.repository}/releases',
  );
  static final Uri appStoreUrl = Uri.parse(
    hasValidAppStoreId
        ? 'https://apps.apple.com/app/id$appStoreId'
        : 'https://apps.apple.com',
  );
  static final Uri playStoreUrl = Uri.parse(
    'https://play.google.com/store/apps/details?id=com.woaiyj1314.opennote',
  );
  static const shareText =
      'Check out Opennote — precision digital notebook & engineering diagram studio! https://52191314.github.io/Opennote/';

  static String get info => [
    // Tests use static values to improve reducibility
    if (isThisATest) 'v1.33.3' else 'v$buildName',
    if (FlavorConfig.flavor.isNotEmpty) FlavorConfig.flavor,
    if (kDebugMode && !isThisATest) t.appInfo.debug,
    if (isThisATest) '(133030)' else '($buildNumber)',
  ].join(' ');

  /// Privacy reassurance line displayed in Settings and About footers.
  static const privacyReassurance = 'Your notes stay private on your device';

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final cupertino = Theme.of(context).platform.isCupertino;

    return InkWell(
      splashFactory: cupertino ? NoSplash.splashFactory : null,
      splashColor: cupertino ? Colors.transparent : null,
      highlightColor: cupertino
          ? colorScheme.onSurface.withValues(alpha: 0.05)
          : null,
      onTap: () {
        AppleHaptics.light();
        _showAboutDialog(context);
      },
      child: ListTile(
        minTileHeight: 52,
        contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(OpennoteTokens.radiusSm),
          child: Image.asset(
            'assets/icon/icon_opaque.png',
            width: 30,
            height: 30,
          ),
        ),
        title: Text(
          'Opennote',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface,
          ),
        ),
        subtitle: ValueListenableBuilder(
          valueListenable: stows.locale,
          builder: (context, _, _) => Text(
            '$info · $privacyReassurance',
            style: TextStyle(fontSize: 13, color: colorScheme.onSurfaceVariant),
          ),
        ),
        trailing: Icon(
          cupertino
              ? CupertinoIcons.chevron_forward
              : Icons.chevron_right_rounded,
          size: cupertino ? 18 : 22,
          color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    final cupertino = Theme.of(context).platform.isCupertino;
    final hideExternalRepo = Platform.isIOS || cupertino;

    showAboutDialog(
      context: context,
      applicationName: 'Opennote',
      applicationVersion: info,
      applicationIcon: ClipRRect(
        borderRadius: BorderRadius.circular(OpennoteTokens.radiusSm),
        child: Image.asset(
          'assets/icon/icon_opaque.png',
          width: 50,
          height: 50,
        ),
      ),
      applicationLegalese:
          '© $buildYear Opennote Contributors · $privacyReassurance',
      children: [
        const SizedBox(height: 10),
        if (!hideExternalRepo)
          // Apple rejects apps linking to external donations or updates outside the App Store.
          TextButton(
            onPressed: () => launchUrl(sponsorUrl),
            child: const SizedBox(
              width: double.infinity,
              child: Text('Opennote on GitHub'),
            ),
          ),
        TextButton(
          onPressed: () => LegalDocument.privacy.show(context),
          child: SizedBox(
            width: double.infinity,
            child: Text(t.appInfo.privacyPolicyButton),
          ),
        ),
        TextButton(
          onPressed: () => LegalDocument.terms.show(context),
          child: const SizedBox(
            width: double.infinity,
            child: Text('Terms of Use'),
          ),
        ),
        TextButton(
          onPressed: () => launchUrl(licenseUrl),
          child: SizedBox(
            width: double.infinity,
            child: Text(t.appInfo.licenseButton),
          ),
        ),
      ],
    );
  }
}

/// Calm Apple-style privacy footer shown at the bottom of Settings.
class AppInfoPrivacyFooter extends StatelessWidget {
  const AppInfoPrivacyFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    return Padding(
      key: const ValueKey('settings-privacy-footer'),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                CupertinoIcons.lock_shield_fill,
                size: 14,
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.75),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  AppInfo.privacyReassurance,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: colorScheme.onSurfaceVariant.withValues(alpha: 0.85),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Opennote ${AppInfo.info}',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.65),
            ),
          ),
        ],
      ),
    );
  }
}
