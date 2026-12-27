/// Modified with GPT-6 Codex.
/// 🤖 Generated wholely or partially with Google Antigravity
/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
library;

import 'dart:async';
import 'dart:io';

import 'package:collapsible/collapsible.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:saber/components/navbar/responsive_navbar.dart';
import 'package:saber/components/onboarding/welcome_onboarding_dialog.dart';
import 'package:saber/components/settings/app_info.dart';
import 'package:saber/components/settings/icloud_sync_card.dart';
import 'package:saber/components/settings/legal_document.dart';
import 'package:saber/components/settings/nextcloud_profile.dart';
import 'package:saber/components/settings/settings_button.dart';
import 'package:saber/components/settings/settings_color.dart';
import 'package:saber/components/settings/settings_directory_selector.dart';
import 'package:saber/components/settings/settings_dropdown.dart';
import 'package:saber/components/settings/settings_selection.dart';
import 'package:saber/components/settings/settings_sentry.dart';
import 'package:saber/components/settings/settings_switch.dart';
import 'package:saber/components/settings/writing_posture_selector.dart';
import 'package:saber/components/theming/adaptive_toggle_buttons.dart';
import 'package:saber/components/theming/saber_theme.dart';
import 'package:saber/data/haptics/apple_haptics.dart';
import 'package:saber/data/input/apple_pencil_service.dart';
import 'package:saber/data/locales.dart';
import 'package:saber/data/monetization/monetization.dart';
import 'package:saber/data/prefs.dart';
import 'package:saber/data/routes.dart';
import 'package:saber/data/sentry/sentry_init.dart';
import 'package:saber/data/tools/shape_pen.dart';
import 'package:saber/i18n/strings.g.dart';
import 'package:saber/pages/home/settings/bento_section_card.dart';
import 'package:saber/pages/home/settings/pressure_curve_setting.dart';
import 'package:saber/pages/home/settings/settings_stows.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

const _cupertinoDirectionIcons = [
  CupertinoIcons.arrow_up_to_line,
  CupertinoIcons.arrow_right_to_line,
  CupertinoIcons.arrow_down_to_line,
  CupertinoIcons.arrow_left_to_line,
];

const _materialDirectionIcons = [
  Icons.north,
  Icons.east,
  Icons.south,
  Icons.west,
];

/// Builds the (1) Opennote Pro & Cloud Sync Inset Grouped card.
Widget buildMembershipSyncSettingsCard({
  required bool isPro,
  BuildContext? context,
  bool cupertino = false,
  String? planSummary,
  VoidCallback? onUpgradeTap,
  VoidCallback? onManageSubscriptionTap,
  VoidCallback? onRestorePurchasesTap,
  EdgeInsetsGeometry margin = const EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 8,
  ),
}) {
  final isConnected = stows.username.value.isNotEmpty;
  final badge = isConnected
      ? 'Connected'
      : (isPro ? 'Pro Ready' : 'Local Only');

  final coordinator = MonetizationCoordinator.instance;
  final showOfferCodeRow =
      cupertino || (!kIsWeb && (Platform.isIOS || Platform.isMacOS));

  return BentoSectionCard(
    icon: cupertino ? CupertinoIcons.cloud : Icons.cloud_sync_outlined,
    title: 'Membership & Sync',
    subtitle: 'Cloud Sync (Nextcloud / WebDAV)',
    badge: badge,
    margin: margin,
    children: [
      Builder(
        builder: (rowContext) => SettingsButton(
          key: const ValueKey('settings-manage-subscription'),
          title: 'Manage Subscription',
          subtitle: isPro
              ? (cupertino
                    ? 'Active Pro · View or cancel in Apple Account Settings'
                    : 'Active Pro · Manage in store settings')
              : (cupertino
                    ? 'View or manage subscriptions in Apple Settings'
                    : 'View or manage store subscriptions'),
          icon: cupertino
              ? CupertinoIcons.creditcard
              : Icons.credit_card_rounded,
          onPressed:
              onManageSubscriptionTap ??
              (isPro ? onUpgradeTap : null) ??
              () => unawaited(
                coordinator.openManageSubscriptionsWithFeedback(rowContext),
              ),
        ),
      ),
      _RestorePurchasesSettingsTile(
        tileKey: const ValueKey('settings-subscription-restore'),
        cupertino: cupertino,
        onRestorePurchasesTap: onRestorePurchasesTap,
      ),
      if (showOfferCodeRow)
        SettingsButton(
          key: const ValueKey('settings-redeem-offer-code'),
          title: 'Redeem Offer Code',
          subtitle: 'Enter an App Store promo or gift code',
          icon: CupertinoIcons.gift,
          onPressed: () => unawaited(coordinator.presentOfferCodeRedeemSheet()),
        ),
      if (cupertino || (!kIsWeb && (Platform.isIOS || Platform.isMacOS)))
        const ICloudSyncCard(embedded: true),
      const NextcloudProfile(),
      SettingsSwitch(
        title: t.settings.prefLabels.allowInsecureConnections,
        subtitle: t.settings.prefDescriptions.allowInsecureConnections,
        icon: Icons.private_connectivity,
        pref: stows.allowInsecureConnections,
      ),
    ],
  );
}

/// Builds the (2) Stylus & Canvas Experience Bento card.
Widget buildStylusCanvasSettingsCard({
  required bool cupertino,
  required VoidCallback onStateChanged,
  EdgeInsetsGeometry margin = const EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 8,
  ),
}) {
  return BentoSectionCard(
    icon: Icons.draw_rounded,
    title: 'Stylus & Canvas Experience',
    subtitle: 'Pen physics, smart gestures & workspace tools',
    margin: margin,
    children: [
      SettingsSwitch(
        title: 'Opennote Studio UI',
        subtitle:
            'Use the two-row toolbar and floating document header in the editor',
        icon: Icons.auto_stories_rounded,
        pref: stows.opennoteUiMode,
      ),
      SettingsSwitch(
        title: t.settings.prefLabels.defaultInfiniteCanvas,
        subtitle: t.settings.prefDescriptions.defaultInfiniteCanvas,
        icon: Icons.all_inclusive_rounded,
        pref: stows.defaultInfiniteCanvas,
      ),
      SettingsSelection(
        title: t.settings.prefLabels.editorToolbarAlignment,
        subtitle: t
            .settings
            .axisDirections[SettingsStows.editorToolbarAlignment.value],
        iconBuilder: (num i) {
          if (i is! int || i >= _materialDirectionIcons.length) return null;
          return cupertino
              ? _cupertinoDirectionIcons[i]
              : _materialDirectionIcons[i];
        },
        pref: SettingsStows.editorToolbarAlignment,
        optionsWidth: 60,
        options: [
          for (final AxisDirection direction in AxisDirection.values)
            ToggleButtonsOption(
              direction.index,
              Icon(
                cupertino
                    ? _cupertinoDirectionIcons[direction.index]
                    : _materialDirectionIcons[direction.index],
                semanticLabel: t.settings.axisDirections[direction.index],
              ),
            ),
        ],
        afterChange: (_) => onStateChanged(),
      ),
      SettingsSwitch(
        title: t.settings.prefLabels.editorToolbarShowInFullscreen,
        icon: cupertino ? CupertinoIcons.fullscreen : Icons.fullscreen,
        pref: stows.editorToolbarShowInFullscreen,
      ),
      SettingsSwitch(
        title: t.settings.prefLabels.editorAutoInvert,
        iconBuilder: (b) =>
            b ? Icons.invert_colors_on : Icons.invert_colors_off,
        pref: stows.editorAutoInvert,
      ),
      SettingsSwitch(
        title: t.settings.prefLabels.scribbleToErase,
        subtitle: t.settings.prefDescriptions.scribbleToErase,
        icon: Icons.auto_fix_normal_rounded,
        pref: stows.scribbleToErase,
      ),
      SettingsSwitch(
        title: t.settings.prefLabels.disableEraserAfterUse,
        subtitle: t.settings.prefDescriptions.disableEraserAfterUse,
        icon: Icons.cleaning_services_outlined,
        pref: stows.disableEraserAfterUse,
      ),
      SettingsSwitch(
        key: const ValueKey('settings-finger-drawing'),
        title: cupertino
            ? 'Finger Drawing (Off = Apple Pencil Only)'
            : 'Finger Drawing (Off = Stylus Only)',
        subtitle: cupertino
            ? 'Turn off to draw only with Apple Pencil and pan with your finger'
            : 'Turn off to draw only with your stylus and pan with touch',
        icon: cupertino
            ? CupertinoIcons.pencil_outline
            : Icons.touch_app_rounded,
        pref: stows.editorFingerDrawing,
      ),
      SettingsSwitch(
        key: const ValueKey('settings-apple-pencil-hover'),
        title: 'Apple Pencil Hover Preview',
        subtitle:
            'Show a whisper-quiet nib preview ring while hovering above the page',
        icon: cupertino ? CupertinoIcons.scope : Icons.center_focus_weak,
        pref: ApplePencilService.hoverEnabledStow,
      ),
      SettingsSwitch(
        key: const ValueKey('settings-apple-pencil-auto-mode'),
        title: 'Auto Apple Pencil Mode',
        subtitle:
            'Automatically pan with fingers once Apple Pencil or stylus is detected',
        icon: cupertino ? CupertinoIcons.pencil_circle : Icons.gesture_rounded,
        pref: ApplePencilService.autoPencilModeStow,
      ),
      if (cupertino || (!kIsWeb && (Platform.isIOS || Platform.isMacOS)))
        const _ApplePencilCapabilitiesTile(),
      ValueListenableBuilder(
        valueListenable: stows.hideFingerDrawingToggle,
        builder: (context, _, _) {
          return SettingsSwitch(
            title: t.settings.prefLabels.hideFingerDrawingToggle,
            subtitle: () {
              if (!stows.hideFingerDrawingToggle.value) {
                return t.settings.prefDescriptions.hideFingerDrawing.shown;
              } else if (stows.editorFingerDrawing.value) {
                return t.settings.prefDescriptions.hideFingerDrawing.fixedOn;
              } else {
                return t.settings.prefDescriptions.hideFingerDrawing.fixedOff;
              }
            }(),
            icon: CupertinoIcons.hand_draw_fill,
            pref: stows.hideFingerDrawingToggle,
          );
        },
      ),
      ValueListenableBuilder(
        valueListenable: stows.hideFingerDrawingToggle,
        builder: (context, hideFingerDrawing, _) {
          return Collapsible(
            collapsed: hideFingerDrawing,
            axis: CollapsibleAxis.vertical,
            child: SettingsSwitch(
              title: t
                  .settings
                  .prefLabels
                  .autoDisableFingerDrawingWhenStylusDetected,
              subtitle: t
                  .settings
                  .prefDescriptions
                  .autoDisableFingerDrawingWhenStylusDetected,
              icon: CupertinoIcons.pencil,
              pref: stows.autoDisableFingerDrawingWhenStylusDetected,
            ),
          );
        },
      ),
      SettingsSelection(
        title: t.settings.prefLabels.shapeRecognitionDelay,
        subtitle: t.settings.prefDescriptions.shapeRecognitionDelay,
        icon: Icons.category_rounded,
        pref: stows.shapeRecognitionDelay,
        options: [
          const ToggleButtonsOption(500, Text('0.5s')),
          const ToggleButtonsOption(1000, Text('1s')),
          ToggleButtonsOption(-1, Text(t.settings.shapeRecognitionDisabled)),
        ],
        afterChange: (ms) {
          ShapePen.debounceDuration = ShapePen.getDebounceFromPref();
        },
      ),
      SettingsSwitch(
        title: t.settings.prefLabels.autoStraightenLines,
        subtitle: t.settings.prefDescriptions.autoStraightenLines,
        icon: Icons.straighten,
        pref: stows.autoStraightenLines,
      ),
      SettingsSwitch(
        title: t.settings.prefLabels.preferGreyscale,
        subtitle: t.settings.prefDescriptions.preferGreyscale,
        iconBuilder: (b) =>
            b ? Icons.monochrome_photos : Icons.enhance_photo_translate,
        pref: stows.preferGreyscale,
      ),
      SettingsSwitch(
        title: t.settings.prefLabels.autoClearWhiteboardOnExit,
        subtitle: t.settings.prefDescriptions.autoClearWhiteboardOnExit,
        icon: Icons.cleaning_services,
        pref: stows.autoClearWhiteboardOnExit,
      ),
      SettingsSwitch(
        title: t.settings.prefLabels.recentColorsDontSavePresets,
        icon: Icons.palette,
        pref: stows.recentColorsDontSavePresets,
      ),
      SettingsSelection(
        title: t.settings.prefLabels.recentColorsLength,
        icon: Icons.history,
        pref: stows.recentColorsLength,
        options: const [
          ToggleButtonsOption(5, Text('5')),
          ToggleButtonsOption(10, Text('10')),
        ],
      ),
      const PressureCurveSetting(),
      const Divider(),
      const WritingPostureSelector(),
    ],
  );
}

/// Builds the (3) Appearance & Theme Bento card.
Widget buildAppearanceSettingsCard({
  required bool cupertino,
  required bool usesMaterialByDefault,
  required bool usesCupertinoByDefault,
  required VoidCallback onStateChanged,
  EdgeInsetsGeometry margin = const EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 8,
  ),
}) {
  const materialIcon = Icons.android;

  return BentoSectionCard(
    icon: Icons.palette_outlined,
    title: 'Appearance & Theme',
    subtitle: 'Colors, typography, language & density',
    margin: margin,
    children: [
      SettingsSelection(
        title: t.settings.prefLabels.appTheme,
        iconBuilder: (i) {
          if (i == ThemeMode.system.index) return Icons.brightness_auto;
          if (i == ThemeMode.light.index) return Icons.light_mode;
          if (i == ThemeMode.dark.index) return Icons.dark_mode;
          return null;
        },
        pref: SettingsStows.appTheme,
        optionsWidth: 60,
        options: [
          ToggleButtonsOption(
            ThemeMode.system.index,
            Icon(
              Icons.brightness_auto,
              semanticLabel: t.settings.themeModes.system,
            ),
          ),
          ToggleButtonsOption(
            ThemeMode.light.index,
            Icon(Icons.light_mode, semanticLabel: t.settings.themeModes.light),
          ),
          ToggleButtonsOption(
            ThemeMode.dark.index,
            Icon(Icons.dark_mode, semanticLabel: t.settings.themeModes.dark),
          ),
        ],
      ),
      SettingsColor(
        title: t.settings.prefLabels.customAccentColor,
        icon: Icons.colorize,
        pref: stows.accentColor,
      ),
      SettingsDropdown(
        title: t.settings.prefLabels.locale,
        icon: cupertino ? CupertinoIcons.globe : Icons.language,
        pref: stows.locale,
        options: [
          ToggleButtonsOption('', Text(t.settings.systemLanguage)),
          ...AppLocaleUtils.supportedLocales.map((locale) {
            final localeCode = locale.toLanguageTag();
            final localeName = localeNames[localeCode];
            assert(localeName != null, 'Missing locale name for $localeCode');
            return ToggleButtonsOption(
              localeCode,
              Text(localeName ?? localeCode),
            );
          }),
        ],
      ),
      SettingsSelection(
        title: t.settings.prefLabels.platform,
        iconBuilder: (i) => switch (stows.platform.value) {
          .iOS || .macOS => Icons.apple,
          _ => materialIcon,
        },
        pref: SettingsStows.platform,
        optionsWidth: 60,
        options: [
          ToggleButtonsOption(() {
            if (usesMaterialByDefault && !defaultTargetPlatform.isCupertino) {
              return defaultTargetPlatform.index;
            }
            return TargetPlatform.android.index;
          }(), const Icon(materialIcon, semanticLabel: 'Material')),
          ToggleButtonsOption(() {
            if (kDebugMode && stows.platform.value.isCupertino) {
              return stows.platform.value.index;
            }
            if (usesCupertinoByDefault && defaultTargetPlatform.isCupertino) {
              return defaultTargetPlatform.index;
            }
            return TargetPlatform.iOS.index;
          }(), const Icon(Icons.apple, semanticLabel: 'Cupertino')),
        ],
      ),
      SettingsSelection(
        title: t.settings.prefLabels.layoutSize,
        subtitle: switch (stows.layoutSize.value) {
          .auto => t.settings.layoutSizes.auto,
          .phone => t.settings.layoutSizes.phone,
          .tablet => t.settings.layoutSizes.tablet,
        },
        afterChange: (_) => onStateChanged(),
        iconBuilder: (i) => switch (LayoutSize.values[i]) {
          .auto => Icons.aspect_ratio,
          .phone => Icons.smartphone,
          .tablet => Icons.tablet,
        },
        pref: SettingsStows.layoutSize,
        optionsWidth: 60,
        options: [
          ToggleButtonsOption(
            LayoutSize.auto.index,
            Icon(
              Icons.aspect_ratio,
              semanticLabel: t.settings.layoutSizes.auto,
            ),
          ),
          ToggleButtonsOption(
            LayoutSize.phone.index,
            Icon(Icons.smartphone, semanticLabel: t.settings.layoutSizes.phone),
          ),
          ToggleButtonsOption(
            LayoutSize.tablet.index,
            Icon(Icons.tablet, semanticLabel: t.settings.layoutSizes.tablet),
          ),
        ],
      ),
      SettingsSwitch(
        title: t.settings.prefLabels.hyperlegibleFont,
        subtitle: t.settings.prefDescriptions.hyperlegibleFont,
        iconBuilder: (b) {
          if (b) {
            return cupertino ? CupertinoIcons.textformat : Icons.font_download;
          }
          return cupertino
              ? CupertinoIcons.textformat_alt
              : Icons.font_download_off;
        },
        pref: stows.hyperlegibleFont,
      ),
      SettingsSwitch(
        title: t.settings.prefLabels.simplifiedHomeLayout,
        subtitle: t.settings.prefDescriptions.simplifiedHomeLayout,
        iconBuilder: (simplified) =>
            simplified ? Icons.grid_view : Icons.dashboard_rounded,
        pref: stows.simplifiedHomeLayout,
      ),
    ],
  );
}

/// Builds the (4) Export & Backup Bento card.
Widget buildExportBackupSettingsCard({
  required bool cupertino,
  EdgeInsetsGeometry margin = const EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 8,
  ),
}) {
  return BentoSectionCard(
    icon: Icons.save_alt_rounded,
    title: 'Export & Backup',
    subtitle: 'Autosave cadence, image quality & local storage',
    margin: margin,
    children: [
      SettingsSelection(
        title: t.settings.prefLabels.autosave,
        subtitle: t.settings.prefDescriptions.autosave,
        icon: Icons.save,
        pref: stows.autosaveDelay,
        options: [
          const ToggleButtonsOption(5000, Text('5s')),
          const ToggleButtonsOption(10000, Text('10s')),
          ToggleButtonsOption(-1, Text(t.settings.autosaveDisabled)),
        ],
      ),
      SettingsSelection(
        title: t.settings.prefLabels.maxImageSize,
        subtitle: t.settings.prefDescriptions.maxImageSize,
        icon: Icons.photo_size_select_large,
        pref: stows.maxImageSize,
        options: const <ToggleButtonsOption<double>>[
          ToggleButtonsOption(500, Text('500')),
          ToggleButtonsOption(1000, Text('1000')),
          ToggleButtonsOption(2000, Text('2000')),
        ],
      ),
      SettingsSwitch(
        title: t.settings.prefLabels.printPageIndicators,
        subtitle: t.settings.prefDescriptions.printPageIndicators,
        icon: Icons.numbers,
        pref: stows.printPageIndicators,
      ),
      SettingsSwitch(
        title: t.settings.prefLabels.editorPromptRename,
        subtitle: t.settings.prefDescriptions.editorPromptRename,
        iconBuilder: (b) {
          if (b) return cupertino ? CupertinoIcons.keyboard : Icons.keyboard;
          return cupertino
              ? CupertinoIcons.keyboard_chevron_compact_down
              : Icons.keyboard_hide;
        },
        pref: stows.editorPromptRename,
      ),
      if (Platform.isAndroid)
        SettingsDirectorySelector(
          title: t.settings.prefLabels.customDataDir,
          icon: Icons.folder,
        ),
    ],
  );
}

/// Builds the (5) Support & Community and About & Legal Inset Grouped cards.
Widget buildSupportCommunitySettingsCard({
  required BuildContext context,
  required bool cupertino,
  required bool requiresManualUpdates,
  required VoidCallback onStateChanged,
  VoidCallback? onRateAppTap,
  VoidCallback? onShareAppTap,
  VoidCallback? onRestorePurchasesTap,
  VoidCallback? onRevisitWelcomeTourTap,
  VoidCallback? onPrivacyPolicyTap,
  VoidCallback? onTermsOfUseTap,
  EdgeInsetsGeometry margin = const EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 8,
  ),
}) {
  final rateTitle = cupertino
      ? 'Rate Opennote on App Store'
      : 'Rate Opennote on Play Store';
  final allowExternalUpdates =
      !cupertino && (kIsWeb || !Platform.isIOS) && requiresManualUpdates;

  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      BentoSectionCard(
        icon: cupertino ? CupertinoIcons.heart : Icons.favorite_outline_rounded,
        title: 'Support & Community',
        subtitle: 'Reviews, sharing, restoration & walkthrough',
        margin: margin,
        children: [
          SettingsButton(
            key: const ValueKey('settings-rate-opennote'),
            title: rateTitle,
            subtitle:
                'Enjoying Opennote? A quick rating helps independent builders',
            icon: cupertino ? CupertinoIcons.star : Icons.star_outline_rounded,
            onPressed:
                onRateAppTap ??
                () {
                  if (cupertino) {
                    final appStoreUri = AppInfo.appStoreUrlOrNull;
                    if (appStoreUri != null) {
                      unawaited(
                        launchUrl(
                          appStoreUri.replace(
                            queryParameters: {'action': 'write-review'},
                          ),
                          mode: LaunchMode.externalApplication,
                        ),
                      );
                    } else {
                      unawaited(
                        MonetizationCoordinator.instance.reviewPromptService
                            .requestNativeReviewIfEligible(),
                      );
                    }
                    return;
                  }
                  unawaited(
                    launchUrl(
                      AppInfo.playStoreUrl,
                      mode: LaunchMode.externalApplication,
                    ),
                  );
                },
          ),
          Builder(
            builder: (context) => SettingsButton(
              key: const ValueKey('settings-share-opennote'),
              title: 'Share Opennote',
              subtitle:
                  'Invite friends, classmates, or teammates to try Opennote',
              icon: cupertino ? CupertinoIcons.share : Icons.share_outlined,
              onPressed:
                  onShareAppTap ??
                  () {
                    final box = context.findRenderObject() as RenderBox;
                    SharePlus.instance.share(
                      ShareParams(
                        text: AppInfo.shareText,
                        sharePositionOrigin:
                            box.localToGlobal(Offset.zero) & box.size,
                      ),
                    );
                  },
            ),
          ),
          _RestorePurchasesSettingsTile(
            tileKey: const ValueKey('settings-restore-purchases'),
            cupertino: cupertino,
            onRestorePurchasesTap: onRestorePurchasesTap,
          ),
          SettingsButton(
            key: const ValueKey('settings-revisit-welcome-tour'),
            title: 'Revisit Welcome Tour',
            subtitle: 'Replay the Opennote studio quick-start walkthrough',
            icon: cupertino ? CupertinoIcons.compass : Icons.school_outlined,
            onPressed:
                onRevisitWelcomeTourTap ??
                () => WelcomeOnboardingDialog.show(context),
          ),
        ],
      ),
      const SizedBox(height: 6),
      BentoSectionCard(
        icon: cupertino ? CupertinoIcons.doc_text : Icons.shield_outlined,
        title: 'About & Legal',
        subtitle: 'Privacy policy, terms of use & diagnostics',
        margin: margin,
        children: [
          const AppInfo(),
          SettingsButton(
            key: const ValueKey('settings-privacy-policy'),
            title: 'Privacy Policy',
            subtitle: AppInfo.privacyReassurance,
            icon: cupertino
                ? CupertinoIcons.hand_raised
                : Icons.privacy_tip_outlined,
            onPressed:
                onPrivacyPolicyTap ?? () => LegalDocument.privacy.show(context),
          ),
          SettingsButton(
            key: const ValueKey('settings-terms-of-use'),
            title: 'Terms of Use',
            subtitle: 'Subscription terms & end-user license',
            icon: cupertino
                ? CupertinoIcons.doc_plaintext
                : Icons.description_outlined,
            onPressed:
                onTermsOfUseTap ?? () => LegalDocument.terms.show(context),
          ),
          if (isSentryAvailable) const SettingsSentryConsent(),
          if (allowExternalUpdates ||
              (!cupertino &&
                  (kIsWeb || !Platform.isIOS) &&
                  stows.shouldCheckForUpdates.value !=
                      stows.shouldCheckForUpdates.defaultValue)) ...[
            SettingsSwitch(
              title: t.settings.prefLabels.shouldCheckForUpdates,
              icon: Icons.system_update,
              pref: stows.shouldCheckForUpdates,
              afterChange: (_) => onStateChanged(),
            ),
            Collapsible(
              collapsed: !stows.shouldCheckForUpdates.value,
              axis: CollapsibleAxis.vertical,
              child: SettingsSwitch(
                title: t.settings.prefLabels.shouldAlwaysAlertForUpdates,
                subtitle:
                    t.settings.prefDescriptions.shouldAlwaysAlertForUpdates,
                icon: Icons.system_security_update_warning,
                pref: stows.shouldAlwaysAlertForUpdates,
              ),
            ),
          ],
          SettingsButton(
            title: t.logs.viewLogs,
            subtitle: t.logs.debuggingInfo,
            icon: cupertino
                ? CupertinoIcons.doc_text_search
                : Icons.receipt_long,
            onPressed: () => context.push(RoutePaths.logs),
          ),
        ],
      ),
    ],
  );
}

/// Stateful Restore Purchases row showing a calm loading indicator while
/// checking App Store / Play Store entitlements.
class _RestorePurchasesSettingsTile extends StatefulWidget {
  const _RestorePurchasesSettingsTile({
    required this.tileKey,
    required this.cupertino,
    this.onRestorePurchasesTap,
  });

  final Key tileKey;
  final bool cupertino;
  final VoidCallback? onRestorePurchasesTap;

  @override
  State<_RestorePurchasesSettingsTile> createState() =>
      _RestorePurchasesSettingsTileState();
}

class _RestorePurchasesSettingsTileState
    extends State<_RestorePurchasesSettingsTile> {
  var _localRestoring = false;

  Future<void> _handleTap() async {
    if (_localRestoring) return;
    if (widget.onRestorePurchasesTap != null) {
      widget.onRestorePurchasesTap!();
      return;
    }

    setState(() => _localRestoring = true);
    try {
      final restored = await MonetizationCoordinator.instance
          .restorePurchasesWithFeedback(context);
      if (restored) {
        unawaited(AppleHaptics.success());
      } else {
        unawaited(AppleHaptics.softWarning());
      }
    } finally {
      if (mounted) {
        setState(() => _localRestoring = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final entitlementService =
        MonetizationCoordinator.instance.entitlementService;

    return ListenableBuilder(
      listenable: entitlementService,
      builder: (context, _) {
        final isBusy = _localRestoring || entitlementService.isBusy;
        return SettingsButton(
          key: widget.tileKey,
          title: 'Restore Purchases',
          subtitle: isBusy
              ? 'Checking your store receipts…'
              : 'Sync your Opennote Pro entitlement on this device',
          icon: widget.cupertino
              ? CupertinoIcons.arrow_clockwise
              : Icons.restore_rounded,
          isLoading: isBusy,
          onPressed: _handleTap,
        );
      },
    );
  }
}

/// Displays the active system Apple Pencil Double-Tap & Squeeze configuration.
class _ApplePencilCapabilitiesTile extends StatelessWidget {
  const _ApplePencilCapabilitiesTile();

  @override
  Widget build(BuildContext context) {
    final pencilService = ApplePencilService.instance;
    return ValueListenableBuilder<ApplePencilCapabilities>(
      valueListenable: pencilService.capabilities,
      builder: (context, caps, _) {
        final squeezeNote = caps.supportsSqueeze
            ? ' · Squeeze palette active'
            : '';
        return SettingsButton(
          key: const ValueKey('settings-apple-pencil-double-tap'),
          title: 'Apple Pencil Double-Tap',
          subtitle:
              'System action: ${caps.preferredTapAction.displayLabel}$squeezeNote',
          icon: CupertinoIcons.wand_stars,
          trailing: Icon(
            CupertinoIcons.refresh,
            size: 17,
            color: ColorScheme.of(
              context,
            ).onSurfaceVariant.withValues(alpha: 0.7),
          ),
          onPressed: () {
            AppleHaptics.selection();
            unawaited(pencilService.refreshCapabilities());
          },
        );
      },
    );
  }
}
