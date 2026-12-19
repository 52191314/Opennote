/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
/// 🤖 Modified with Gemini 4 Neon (Medium); Google Antigravity
library;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:nextcloud/provisioning_api.dart';
import 'package:saber/components/theming/adaptive_icon.dart';
import 'package:saber/components/theming/adaptive_linear_progress_indicator.dart';
import 'package:saber/components/theming/saber_theme.dart';
import 'package:saber/data/extensions/quota_extension.dart';
import 'package:saber/data/file_manager/file_manager.dart';
import 'package:saber/data/haptics/apple_haptics.dart';
import 'package:saber/data/nextcloud/nextcloud_client_extension.dart';
import 'package:saber/data/nextcloud/saber_syncer.dart';
import 'package:saber/data/prefs.dart';
import 'package:saber/data/routes.dart';
import 'package:saber/i18n/strings.g.dart';
import 'package:saber/pages/user/login.dart';

typedef Quota = UserDetailsQuota;

/// Account and storage sync status tile for Cloud Sync (Nextcloud / WebDAV).
class NextcloudProfile extends HookWidget {
  const NextcloudProfile({super.key});

  /// If non-null, this will be used instead of the actual login state.
  @visibleForTesting
  static LoginStep? forceLoginStep;

  @override
  Widget build(BuildContext context) {
    final username = useValueListenable(stows.username);
    final encPassword = useValueListenable(stows.encPassword);
    final key = useValueListenable(stows.key);
    final iv = useValueListenable(stows.iv);
    final pfp = useValueListenable(stows.pfp);

    final quota = useValueListenable(stows.lastStorageQuota);
    useMemoized(getStorageQuota, [username, encPassword, key, iv]);

    final loginStep = forceLoginStep ?? NcLoginPage.getCurrentStep();
    final heading = switch (loginStep) {
      .waitingForPrefs => '',
      .nc => t.login.status.loggedOut,
      .enc || .done => t.login.status.hi(u: stows.username.value),
    };
    final subheading = switch (loginStep) {
      .waitingForPrefs => '',
      .nc => 'Cloud Sync (Nextcloud / WebDAV) · Tap to connect',
      .enc => t.login.status.almostDone,
      .done => 'Cloud Sync connected · Nextcloud / WebDAV',
    };
    const pfpSize = 44.0;
    final colorScheme = ColorScheme.of(context);
    final cupertino = Theme.of(context).platform.isCupertino;

    return ListTile(
      minTileHeight: 52,
      splashColor: cupertino ? Colors.transparent : null,
      visualDensity: VisualDensity.standard,
      onTap: () {
        AppleHaptics.light();
        context.push(RoutePaths.login);
      },
      leading: ClipRSuperellipse(
        borderRadius: const BorderRadius.all(Radius.circular(14)),
        child: pfp == null
            ? _UnknownPfp(size: pfpSize, isLoggedOut: loginStep == .nc)
            : Image.memory(pfp, width: pfpSize, height: pfpSize),
      ),
      title: Text(
        heading,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: colorScheme.onSurface,
        ),
      ),
      subtitle: Text(
        subheading,
        style: TextStyle(fontSize: 13, color: colorScheme.onSurfaceVariant),
      ),
      trailing: loginStep == .done
          ? Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                _QuotaSummary(quota: quota),
                IconButton(
                  icon: const AdaptiveIcon(
                    icon: Icons.cloud_upload,
                    cupertinoIcon: CupertinoIcons.cloud_upload,
                  ),
                  tooltip: t.settings.resyncEverything,
                  onPressed: () async {
                    AppleHaptics.light();
                    stows.fileSyncResyncEverythingDate.value = DateTime.now();
                    final allFiles = await FileManager.getAllFiles(
                      includeExtensions: true,
                      includeAssets: true,
                    );
                    for (final file in allFiles) {
                      syncer.uploader.enqueueRel(file);
                    }
                  },
                ),
              ],
            )
          : Icon(
              cupertino
                  ? CupertinoIcons.chevron_forward
                  : Icons.chevron_right_rounded,
              size: cupertino ? 18 : 22,
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
            ),
    );
  }

  static Future<Quota?> getStorageQuota() async {
    if (forceLoginStep != null) return stows.lastStorageQuota.value;

    final client = NextcloudClientExtension.withSavedDetails();
    if (client == null) return stows.lastStorageQuota.value = null;

    final user = await client.provisioningApi.users.getCurrentUser();
    return stows.lastStorageQuota.value = user.body.ocs.data.quota;
  }
}

class _UnknownPfp extends StatelessWidget {
  const _UnknownPfp({required this.size, required this.isLoggedOut});

  final double size;
  final bool isLoggedOut;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    return SizedBox(
      width: size,
      height: size,
      child: ColoredBox(
        color: colorScheme.primaryContainer,
        child: Icon(
          isLoggedOut ? Icons.cloud_sync_rounded : Icons.person,
          color: colorScheme.onPrimaryContainer,
          size: size * 0.58,
        ),
      ),
    );
  }
}

class _QuotaSummary extends StatelessWidget {
  const _QuotaSummary({required this.quota});

  final Quota? quota;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);

    return IntrinsicWidth(
      child: Column(
        mainAxisSize: .min,
        spacing: 2,
        children: [
          AdaptiveLinearProgressIndicator(
            semanticsLabel: 'Storage usage',
            value: quota?.progressIndicatorValue,
            backgroundColor: colorScheme.primary.withValues(alpha: 0.3),
            color: colorScheme.primary.withValues(alpha: 0.8),
            minHeight: 8,
          ),
          Text(quota.summary),
        ],
      ),
    );
  }
}
