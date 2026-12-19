/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
library;

import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:saber/components/design_system/opennote_tokens.dart';
import 'package:saber/components/settings/settings_button.dart';
import 'package:saber/components/theming/adaptive_circular_progress_indicator.dart';
import 'package:saber/components/theming/adaptive_switch_list_tile.dart';
import 'package:saber/components/theming/saber_theme.dart';
import 'package:saber/data/haptics/apple_haptics.dart';
import 'package:saber/data/sync/icloud_sync_service.dart';

/// Native iOS Inset Grouped card (or embedded row group) for personal iCloud
/// Drive synchronization controls and privacy assurance.
class ICloudSyncCard extends StatefulWidget {
  const ICloudSyncCard({
    super.key,
    this.service,
    this.embedded = false,
    this.checkAvailabilityOnInit = false,
    this.margin = EdgeInsets.zero,
  });

  /// Sync controller to bind to. Defaults to [ICloudSyncService.instance].
  final ICloudSyncService? service;

  /// When `true`, renders raw grouped rows suitable for nesting inside a
  /// parent [BentoSectionCard] without adding a second outer card frame.
  final bool embedded;

  /// Whether to query native availability automatically when mounted.
  final bool checkAvailabilityOnInit;

  /// Outer margin applied when [embedded] is `false`.
  final EdgeInsetsGeometry margin;

  /// Privacy reassurance copy displayed beneath iCloud Drive sync controls.
  static const privacyReassurance =
      'End-to-end private in your personal iCloud Drive — Opennote never sees your notes';

  @override
  State<ICloudSyncCard> createState() => _ICloudSyncCardState();
}

class _ICloudSyncCardState extends State<ICloudSyncCard> {
  ICloudSyncService get _service =>
      widget.service ?? ICloudSyncService.instance;

  @override
  void initState() {
    super.initState();
    if (widget.checkAvailabilityOnInit) {
      unawaited(_service.checkAvailability());
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ICloudSyncSnapshot>(
      valueListenable: _service,
      builder: (context, snapshot, _) {
        final colorScheme = ColorScheme.of(context);
        final isDark = colorScheme.brightness == Brightness.dark;
        final cupertino = Theme.of(context).platform.isCupertino;
        final dividerColor = isDark
            ? const Color(0xFF38383A)
            : const Color(0xFFC6C6C8).withValues(alpha: 0.55);

        final rows = _buildRows(
          context: context,
          snapshot: snapshot,
          colorScheme: colorScheme,
          isDark: isDark,
          cupertino: cupertino,
          dividerColor: dividerColor,
        );

        if (widget.embedded) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: rows,
          );
        }

        final cardSurface = isDark
            ? const Color(0xFF1C1C1E)
            : OpennoteTokens.cardLightSurface;
        final borderColor = isDark
            ? const Color(0xFF38383A)
            : const Color(0xFFE5E5EA);

        return Padding(
          padding: widget.margin,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 2, 12, 6),
                child: Row(
                  children: [
                    Icon(
                      cupertino
                          ? CupertinoIcons.cloud
                          : Icons.cloud_queue_rounded,
                      size: 15,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        'ICLOUD DRIVE',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.55,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    _ICloudStatusBadge(snapshot: snapshot),
                  ],
                ),
              ),
              Material(
                key: const ValueKey('icloud-sync-card'),
                color: cardSurface,
                borderRadius: BorderRadius.circular(OpennoteTokens.radiusMd),
                clipBehavior: Clip.antiAlias,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(
                      OpennoteTokens.radiusMd,
                    ),
                    border: Border.all(color: borderColor, width: 0.5),
                    boxShadow: isDark
                        ? null
                        : [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.03),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: rows,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildRows({
    required BuildContext context,
    required ICloudSyncSnapshot snapshot,
    required ColorScheme colorScheme,
    required bool isDark,
    required bool cupertino,
    required Color dividerColor,
  }) {
    final subtitleText = _statusDescription(snapshot);
    final canSyncNow = snapshot.isEnabled && !snapshot.isSyncing;

    return [
      ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: AdaptiveSwitchListTile(
          key: const ValueKey('icloud-sync-toggle'),
          contentPadding: const EdgeInsets.symmetric(
            vertical: 4,
            horizontal: 16,
          ),
          secondary: Icon(
            cupertino ? CupertinoIcons.cloud : Icons.cloud_done_rounded,
            size: 22,
            color: colorScheme.primary,
          ),
          title: Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'iCloud Drive Sync',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: colorScheme.onSurface,
                ),
              ),
              if (widget.embedded) _ICloudStatusBadge(snapshot: snapshot),
            ],
          ),
          subtitle: Text(
            subtitleText,
            style: TextStyle(
              fontSize: 13,
              color: snapshot.status == ICloudSyncStatus.error
                  ? _dangerFor(colorScheme.brightness)
                  : colorScheme.onSurfaceVariant,
            ),
          ),
          splashRadius: cupertino ? 0 : null,
          value: snapshot.isEnabled,
          onChanged: (enabled) {
            AppleHaptics.selection();
            unawaited(_service.setEnabled(enabled, syncImmediately: enabled));
          },
        ),
      ),
      Divider(
        height: 0.5,
        thickness: 0.5,
        indent: 56,
        endIndent: 0,
        color: dividerColor,
      ),
      SettingsButton(
        key: const ValueKey('icloud-sync-now-button'),
        title: 'Sync Now',
        subtitle: snapshot.isSyncing
            ? 'Syncing notebooks with your personal iCloud Drive…'
            : _syncNowSubtitle(snapshot),
        icon: cupertino ? CupertinoIcons.refresh : Icons.sync_rounded,
        isLoading: snapshot.isSyncing,
        onPressed: canSyncNow
            ? () {
                AppleHaptics.light();
                unawaited(_service.syncNow());
              }
            : null,
      ),
      Divider(
        height: 0.5,
        thickness: 0.5,
        indent: 16,
        endIndent: 16,
        color: dividerColor,
      ),
      Padding(
        key: const ValueKey('icloud-sync-privacy-note'),
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              cupertino ? CupertinoIcons.lock_shield_fill : Icons.lock_outline,
              size: 15,
              color: _successFor(colorScheme.brightness),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                ICloudSyncCard.privacyReassurance,
                style: TextStyle(
                  fontSize: 12,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    ];
  }

  String _statusDescription(ICloudSyncSnapshot snapshot) {
    if (snapshot.needsICloudSignIn) {
      return 'Sign in to iCloud in Apple Settings';
    }
    return switch (snapshot.status) {
      ICloudSyncStatus.syncing => 'Syncing your notes with iCloud Drive…',
      ICloudSyncStatus.synced =>
        snapshot.syncedFileCount > 0
            ? '${snapshot.syncedFileCount} items backed up in iCloud Drive'
            : 'All notebooks up to date in iCloud Drive',
      ICloudSyncStatus.idle => 'Ready · Automatic background sync active',
      ICloudSyncStatus.disabled => 'Sync your notes privately via iCloud Drive',
      ICloudSyncStatus.error =>
        snapshot.errorMessage ?? 'Could not reach iCloud Drive just now',
      ICloudSyncStatus.unavailable => 'Sign in to iCloud in Apple Settings',
    };
  }

  String _syncNowSubtitle(ICloudSyncSnapshot snapshot) {
    if (!snapshot.isEnabled) {
      return 'Enable iCloud Drive Sync above to sync manually';
    }
    final syncedAt = snapshot.lastSyncedAt;
    if (syncedAt == null) {
      return 'Back up and merge recent changes right now';
    }
    final local = syncedAt.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return 'Last synced at $hh:$mm · ${snapshot.syncedFileCount} items';
  }
}

class _ICloudStatusBadge extends StatelessWidget {
  const _ICloudStatusBadge({required this.snapshot});

  final ICloudSyncSnapshot snapshot;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme.of(context);

    final (label, foreground, background) = switch (snapshot.status) {
      ICloudSyncStatus.synced => (
        'Synced',
        _successFor(brightness),
        _successFor(brightness).withValues(alpha: 0.14),
      ),
      ICloudSyncStatus.syncing => (
        'Syncing...',
        colorScheme.primary,
        colorScheme.primary.withValues(alpha: isDark ? 0.22 : 0.12),
      ),
      ICloudSyncStatus.idle => (
        'Ready',
        colorScheme.primary,
        colorScheme.primary.withValues(alpha: isDark ? 0.22 : 0.12),
      ),
      ICloudSyncStatus.disabled => (
        'Off',
        colorScheme.onSurfaceVariant,
        colorScheme.onSurface.withValues(alpha: isDark ? 0.1 : 0.06),
      ),
      ICloudSyncStatus.error => (
        'Sync Error',
        _dangerFor(brightness),
        _dangerFor(brightness).withValues(alpha: 0.14),
      ),
      ICloudSyncStatus.unavailable => (
        snapshot.needsICloudSignIn
            ? 'Sign in to iCloud in Apple Settings'
            : 'Unavailable',
        OpennoteTokens.proAccentFor(brightness),
        OpennoteTokens.proAccentFor(brightness).withValues(alpha: 0.14),
      ),
    };

    return DecoratedBox(
      key: const ValueKey('icloud-sync-status-badge'),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(OpennoteTokens.radiusPill),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (snapshot.isSyncing) ...[
              const SizedBox(
                width: 11,
                height: 11,
                child: AdaptiveCircularProgressIndicator(strokeWidth: 1.6),
              ),
              const SizedBox(width: 5),
            ],
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: foreground,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Color _successFor(Brightness brightness) => brightness == Brightness.dark
    ? OpennoteTokens.successDark
    : OpennoteTokens.successLight;

Color _dangerFor(Brightness brightness) => brightness == Brightness.dark
    ? OpennoteTokens.dangerDark
    : OpennoteTokens.dangerLight;
