/// 🤖 Generated wholely or partially with Google Antigravity
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Semantic tactile feedback categories aligned with Apple Human Interface Guidelines.
enum AppleHapticType {
  /// Crisp selection tick for tab changes, tool switches, swatches, and segmented toggles.
  selection,

  /// Whisper-soft impact for cards, toolbar buttons, and sheet dismissals.
  light,

  /// Confident impact for creating a note, toggling locks, and primary Pro actions.
  medium,

  /// Gentle double-pulse confirmation for purchase completion or restore success.
  success,

  /// Subtle tactile nudge for validation feedback or soft boundary limits.
  softWarning,
}

/// Centralized, platform-aware tactile feedback helper for Opennote.
///
/// Delivers calibrated haptic patterns on mobile platforms (`iOS` and `Android`)
/// while safely no-opping on desktop, web, and widget-test environments or when
/// [enabled] is `false`.
abstract final class AppleHaptics {
  /// Master toggle controlling whether tactile feedback is dispatched.
  static var enabled = true;

  /// Optional callback hook for unit tests to observe triggered haptic events.
  ///
  /// When non-null, matching haptic calls invoke [debugHandler] instead of
  /// dispatching over [SystemChannels.platform] (unless
  /// [debugAllowPlatformChannelInTests] is also `true`).
  static ValueChanged<AppleHapticType>? debugHandler;

  /// Optional platform override for unit tests verifying platform gating.
  static TargetPlatform? debugPlatformOverride;

  /// Allows unit tests with mocked [SystemChannels.platform] handlers to
  /// exercise the underlying [HapticFeedback] channel calls directly.
  static var debugAllowPlatformChannelInTests = false;

  static const _successPulseDelay = Duration(milliseconds: 65);
  static const _warningPulseDelay = Duration(milliseconds: 55);

  /// Resets all testing hooks and configuration flags back to defaults.
  @visibleForTesting
  static void resetForTesting() {
    enabled = true;
    debugHandler = null;
    debugPlatformOverride = null;
    debugAllowPlatformChannelInTests = false;
  }

  /// Returns `true` when [platform] supports mobile tactile haptics.
  static bool isSupportedPlatform(TargetPlatform platform) {
    if (kIsWeb) return false;
    return switch (platform) {
      TargetPlatform.iOS || TargetPlatform.android => true,
      TargetPlatform.macOS ||
      TargetPlatform.windows ||
      TargetPlatform.linux ||
      TargetPlatform.fuchsia => false,
    };
  }

  /// Crisp selection tick for tab switches, tool changes, color swatches, and plan toggles.
  static Future<void> selection() => _dispatch(AppleHapticType.selection);

  /// Whisper-soft tap for cards, toolbar buttons, and sheet dismissals.
  static Future<void> light() => _dispatch(AppleHapticType.light);

  /// Confident confirmation for creating a note, toggling locks, and primary CTAs.
  static Future<void> medium() => _dispatch(AppleHapticType.medium);

  /// Gentle ascending double-pulse for purchase success or restore completion.
  static Future<void> success() => _dispatch(AppleHapticType.success);

  /// Subtle double-tap nudge for validation prompts or soft boundary limits.
  static Future<void> softWarning() => _dispatch(AppleHapticType.softWarning);

  static Future<void> _dispatch(AppleHapticType type) async {
    if (!enabled) return;

    final platform = debugPlatformOverride ?? defaultTargetPlatform;
    if (!isSupportedPlatform(platform)) return;

    final handler = debugHandler;
    if (handler != null) {
      handler(type);
      if (!debugAllowPlatformChannelInTests) return;
    }

    if (!debugAllowPlatformChannelInTests && _isTestOrUninitializedBinding()) {
      return;
    }

    try {
      switch (type) {
        case AppleHapticType.selection:
          await HapticFeedback.selectionClick();
        case AppleHapticType.light:
          await HapticFeedback.lightImpact();
        case AppleHapticType.medium:
          await HapticFeedback.mediumImpact();
        case AppleHapticType.success:
          await HapticFeedback.lightImpact();
          await Future<void>.delayed(_successPulseDelay);
          if (!enabled) return;
          await HapticFeedback.mediumImpact();
        case AppleHapticType.softWarning:
          await HapticFeedback.selectionClick();
          await Future<void>.delayed(_warningPulseDelay);
          if (!enabled) return;
          await HapticFeedback.lightImpact();
      }
    } on Object {
      return;
    }
  }

  static bool _isTestOrUninitializedBinding() {
    try {
      final bindingName = WidgetsBinding.instance.runtimeType.toString();
      return bindingName.contains('Test');
    } on Object {
      return true;
    }
  }
}
