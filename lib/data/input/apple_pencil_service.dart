/// 🤖 Generated wholely or partially with Claude Opus / Google Antigravity
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:stow_plain/stow_plain.dart';

/// System double-tap / squeeze action configured in Apple Pencil Settings.
enum ApplePencilPreferredAction {
  ignore('ignore'),
  switchEraser('switchEraser'),
  switchPrevious('switchPrevious'),
  showColorPalette('showColorPalette'),
  showInkAttributes('showInkAttributes');

  const ApplePencilPreferredAction(this.wireName);

  /// Wire identifier matching `com.opennote.app/apple_pencil`.
  final String wireName;

  /// Human-readable label suitable for iOS/iPadOS Settings rows.
  String get displayLabel => switch (this) {
    ApplePencilPreferredAction.ignore => 'Off',
    ApplePencilPreferredAction.switchEraser =>
      'Switch Between Current Tool & Eraser',
    ApplePencilPreferredAction.switchPrevious =>
      'Switch Between Current & Last Tool',
    ApplePencilPreferredAction.showColorPalette => 'Show Color Palette',
    ApplePencilPreferredAction.showInkAttributes => 'Show Ink Attributes',
  };

  /// Parses [raw] from native `UIPencilInteraction` wire values.
  static ApplePencilPreferredAction parse(Object? raw) {
    if (raw is String) {
      for (final action in values) {
        if (action.wireName == raw) return action;
      }
    }
    return ApplePencilPreferredAction.switchEraser;
  }
}

/// Lifecycle phase of an Apple Pencil Pro squeeze gesture.
enum ApplePencilSqueezePhase {
  began('began'),
  changed('changed'),
  ended('ended'),
  cancelled('cancelled');

  const ApplePencilSqueezePhase(this.wireName);

  /// Wire identifier matching `com.opennote.app/apple_pencil`.
  final String wireName;

  /// Parses [raw] from native squeeze phase strings.
  static ApplePencilSqueezePhase parse(Object? raw) {
    if (raw is String) {
      for (final phase in values) {
        if (phase.wireName == raw) return phase;
      }
    }
    return ApplePencilSqueezePhase.ended;
  }
}

/// Snapshot of system Apple Pencil hardware & user preference capabilities.
@immutable
class ApplePencilCapabilities {
  const ApplePencilCapabilities({
    this.preferredTapAction = ApplePencilPreferredAction.switchEraser,
    this.prefersPencilOnlyDrawing = false,
    this.supportsSqueeze = false,
  });

  /// Parses native `getCapabilities` response map.
  factory ApplePencilCapabilities.fromMap(Map<Object?, Object?>? map) {
    if (map == null) return const ApplePencilCapabilities();
    return ApplePencilCapabilities(
      preferredTapAction: ApplePencilPreferredAction.parse(
        map['preferredTapAction'],
      ),
      prefersPencilOnlyDrawing: map['prefersPencilOnlyDrawing'] == true,
      supportsSqueeze: map['supportsSqueeze'] == true,
    );
  }

  /// User's chosen system double-tap action from iPadOS Settings.
  final ApplePencilPreferredAction preferredTapAction;

  /// Whether iPadOS "Only Draw with Apple Pencil" is enabled in system Settings.
  final bool prefersPencilOnlyDrawing;

  /// Whether the connected hardware/OS supports Apple Pencil Pro squeeze.
  final bool supportsSqueeze;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ApplePencilCapabilities &&
          other.preferredTapAction == preferredTapAction &&
          other.prefersPencilOnlyDrawing == prefersPencilOnlyDrawing &&
          other.supportsSqueeze == supportsSqueeze;

  @override
  int get hashCode => Object.hash(
    preferredTapAction,
    prefersPencilOnlyDrawing,
    supportsSqueeze,
  );
}

/// Base event emitted by [ApplePencilService.events] for Apple Pencil gestures.
@immutable
sealed class ApplePencilEvent {
  const ApplePencilEvent({required this.preferredAction});

  /// The system preferred action associated with this Pencil interaction.
  final ApplePencilPreferredAction preferredAction;
}

/// Event emitted when the user double-taps Apple Pencil (2nd gen or Pro).
final class ApplePencilDoubleTapEvent extends ApplePencilEvent {
  const ApplePencilDoubleTapEvent({required super.preferredAction});
}

/// Event emitted when the user squeezes Apple Pencil Pro.
final class ApplePencilSqueezeEvent extends ApplePencilEvent {
  const ApplePencilSqueezeEvent({
    required this.phase,
    required super.preferredAction,
    this.hoverPosition,
  });

  /// Phase of the squeeze gesture (`began`, `changed`, `ended`, `cancelled`).
  final ApplePencilSqueezePhase phase;

  /// Optional hover location in logical viewport coordinates, when available.
  final Offset? hoverPosition;
}

/// Bridges native iPadOS `UIPencilInteraction` events and Apple Pencil studio
/// preferences (`com.opennote.app/apple_pencil`) into Opennote's editor and
/// settings.
class ApplePencilService {
  /// Canonical Flutter MethodChannel name shared with `ApplePencilManager.swift`.
  static const channelName = 'com.opennote.app/apple_pencil';

  /// Persistent preference controlling the Apple Pencil Hover translucent nib ring.
  static final hoverEnabledStow = PlainStow<bool>(
    'applePencilHoverEnabled',
    true,
  );

  /// Persistent preference automatically treating finger touches as pan/zoom
  /// once an Apple Pencil / stylus is detected in the current session.
  static final autoPencilModeStow = PlainStow<bool>(
    'applePencilAutoModeEnabled',
    true,
  );

  /// Global shared service instance.
  static final instance = ApplePencilService();

  /// Creates an [ApplePencilService] with an optional injectable [channel] and
  /// [platformResolver] for deterministic unit testing.
  ApplePencilService({
    MethodChannel? channel,
    TargetPlatform Function()? platformResolver,
  }) : _channel = channel ?? const MethodChannel(channelName),
       _platformResolver = platformResolver ?? _defaultPlatformResolver {
    _channel.setMethodCallHandler(_handleNativeCall);
  }

  static TargetPlatform _defaultPlatformResolver() => defaultTargetPlatform;

  final MethodChannel _channel;
  final TargetPlatform Function() _platformResolver;

  final _capabilities = ValueNotifier<ApplePencilCapabilities>(
    const ApplePencilCapabilities(),
  );
  final _stylusDetected = ValueNotifier<bool>(false);
  final _eventsController = StreamController<ApplePencilEvent>.broadcast();

  bool get _isApplePlatform {
    if (kIsWeb) return false;
    final platform = _platformResolver();
    return platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
  }

  /// Live snapshot of system Apple Pencil capabilities.
  ValueListenable<ApplePencilCapabilities> get capabilities => _capabilities;

  /// Whether a stylus (`PointerDeviceKind.stylus` / `invertedStylus`) has been
  /// detected during the active app session.
  ValueListenable<bool> get stylusDetectedInSession => _stylusDetected;

  /// Broadcast stream of native Apple Pencil Double-Tap and Squeeze events.
  Stream<ApplePencilEvent> get events => _eventsController.stream;

  /// Reactive listenable for whether Apple Pencil Hover cursor preview is on.
  ValueListenable<bool> get hoverEnabled => hoverEnabledStow;

  /// Reactive listenable for whether Auto Apple Pencil Mode is enabled.
  ValueListenable<bool> get autoPencilMode => autoPencilModeStow;

  /// Whether Apple Pencil Hover cursor preview is currently enabled.
  bool get isHoverEnabled => hoverEnabledStow.value;
  set isHoverEnabled(bool enabled) => hoverEnabledStow.value = enabled;

  /// Whether Auto Apple Pencil Mode is currently enabled.
  bool get isAutoPencilModeEnabled => autoPencilModeStow.value;
  set isAutoPencilModeEnabled(bool enabled) =>
      autoPencilModeStow.value = enabled;

  /// Whether finger touches should gracefully pan/zoom instead of inking
  /// because a stylus was detected and Auto Apple Pencil Mode (or iPadOS
  /// Pencil-Only Drawing) is active.
  bool get shouldPreferPencilOnlyDrawing =>
      _stylusDetected.value &&
      (autoPencilModeStow.value ||
          _capabilities.value.prefersPencilOnlyDrawing);

  /// Records that a hardware stylus was detected during this writing session.
  void markStylusDetected() {
    if (_stylusDetected.value) return;
    _stylusDetected.value = true;
  }

  /// Clears the session stylus-detected flag (e.g. when the user explicitly
  /// re-enables finger drawing or in unit tests).
  void resetStylusDetection() {
    if (!_stylusDetected.value) return;
    _stylusDetected.value = false;
  }

  /// Queries native `UIPencilInteraction` capabilities on Apple platforms.
  ///
  /// Gracefully returns default [ApplePencilCapabilities] on non-Apple
  /// platforms or when the native channel is unavailable (e.g. widget tests).
  Future<ApplePencilCapabilities> refreshCapabilities() async {
    if (!_isApplePlatform) {
      return _capabilities.value;
    }
    try {
      final raw = await _channel.invokeMethod<Object?>('getCapabilities');
      if (raw is Map<Object?, Object?>) {
        final parsed = ApplePencilCapabilities.fromMap(raw);
        _capabilities.value = parsed;
        return parsed;
      }
    } on MissingPluginException {
      return _capabilities.value;
    } on PlatformException {
      return _capabilities.value;
    }
    return _capabilities.value;
  }

  Future<void> _handleNativeCall(MethodCall call) async {
    final args = call.arguments is Map<Object?, Object?>
        ? call.arguments as Map<Object?, Object?>
        : const <Object?, Object?>{};

    switch (call.method) {
      case 'onPencilDoubleTap':
        markStylusDetected();
        final action = ApplePencilPreferredAction.parse(
          args['preferredAction'] ??
              _capabilities.value.preferredTapAction.wireName,
        );
        if (!_eventsController.isClosed) {
          _eventsController.add(
            ApplePencilDoubleTapEvent(preferredAction: action),
          );
        }
      case 'onPencilSqueeze':
        markStylusDetected();
        final phase = ApplePencilSqueezePhase.parse(args['phase']);
        final action = ApplePencilPreferredAction.parse(
          args['preferredAction'] ??
              _capabilities.value.preferredTapAction.wireName,
        );
        final x = args['x'];
        final y = args['y'];
        final hoverPos = (x is num && y is num)
            ? Offset(x.toDouble(), y.toDouble())
            : null;
        if (!_eventsController.isClosed) {
          _eventsController.add(
            ApplePencilSqueezeEvent(
              phase: phase,
              preferredAction: action,
              hoverPosition: hoverPos,
            ),
          );
        }
      default:
        return;
    }
  }

  /// Emits a synthetic [event] for widget and integration tests.
  @visibleForTesting
  void emitEventForTesting(ApplePencilEvent event) {
    if (!_eventsController.isClosed) {
      _eventsController.add(event);
    }
  }

  /// Releases channel handler and stream resources (for isolated test instances).
  @visibleForTesting
  void dispose() {
    _channel.setMethodCallHandler(null);
    _capabilities.dispose();
    _stylusDetected.dispose();
    unawaited(_eventsController.close());
  }
}
