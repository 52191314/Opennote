/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
library;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:saber/components/home/sentry_consent_dialog.dart';
import 'package:saber/components/theming/saber_theme.dart';
import 'package:saber/data/haptics/apple_haptics.dart';
import 'package:saber/data/prefs.dart';
import 'package:saber/data/sentry/sentry_init.dart';
import 'package:saber/i18n/strings.g.dart';

/// Settings row for inspecting and changing Sentry crash-reporting consent.
class SettingsSentryConsent extends StatelessWidget {
  const SettingsSentryConsent({super.key});

  bool _isSentryCurrentlyActive() {
    try {
      return isSentryEnabled;
    } catch (_) {
      return false;
    }
  }

  String _getSubtitle() {
    final isActive = _isSentryCurrentlyActive();
    if (isActive) {
      final willStayActive = stows.sentryConsent.value == .granted;
      return willStayActive
          ? t.settings.prefDescriptions.sentry.active
          : t.settings.prefDescriptions.sentry.activeUntilRestart;
    } else {
      final willStayInactive = stows.sentryConsent.value != .granted;
      return willStayInactive
          ? t.settings.prefDescriptions.sentry.inactive
          : t.settings.prefDescriptions.sentry.inactiveUntilRestart;
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = t.settings.prefLabels.sentry;
    final colorScheme = ColorScheme.of(context);
    final cupertino = Theme.of(context).platform.isCupertino;
    return ValueListenableBuilder(
      valueListenable: stows.sentryConsent,
      builder: (context, consent, child) {
        final subtitle = _getSubtitle();
        return ListTile(
          minTileHeight: 48,
          splashColor: cupertino ? Colors.transparent : null,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 4,
            horizontal: 16,
          ),
          leading: Icon(
            cupertino ? CupertinoIcons.ant : Icons.bug_report,
            size: 22,
            color: colorScheme.primary,
          ),
          title: Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: colorScheme.onSurface,
              fontStyle:
                  stows.sentryConsent.value != stows.sentryConsent.defaultValue
                  ? FontStyle.italic
                  : null,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: TextStyle(fontSize: 13, color: colorScheme.onSurfaceVariant),
          ),
          trailing: Icon(
            cupertino
                ? CupertinoIcons.chevron_forward
                : Icons.chevron_right_rounded,
            size: cupertino ? 18 : 22,
            color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
          ),
          onTap: () {
            AppleHaptics.light();
            SentryConsentDialog.show(context);
          },
          onLongPress: () => SentryConsentDialog.show(context),
        );
      },
    );
  }
}
