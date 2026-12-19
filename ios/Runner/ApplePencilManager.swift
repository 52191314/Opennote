// 🤖 Generated wholely or partially with Gemini 4 Neon (High); Google Antigravity
import Flutter
import UIKit

/// Native Apple Pencil bridge serving the `com.opennote.app/apple_pencil` MethodChannel.
///
/// Attaches a `UIPencilInteraction` to the active Flutter view so Opennote receives
/// Apple Pencil (2nd gen) Double-Tap and Apple Pencil Pro Squeeze events alongside
/// iPadOS system preferences (`preferredTapAction`, `prefersPencilOnlyDrawing`).
@MainActor
final class ApplePencilManager: NSObject, UIPencilInteractionDelegate {
  static let channelName = "com.opennote.app/apple_pencil"

  private typealias Payload = [String: Any]

  private var channel: FlutterMethodChannel?
  private var pencilInteraction: UIPencilInteraction?
  private weak var attachedView: UIView?
  private var isObservingScenes = false

  deinit {
    NotificationCenter.default.removeObserver(self)
  }

  // MARK: - Lifecycle

  /// Binds the `com.opennote.app/apple_pencil` MethodChannel and attaches
  /// `UIPencilInteraction` to the active Flutter view as soon as it is mounted.
  func attach(messenger: FlutterBinaryMessenger) {
    guard channel == nil else { return }
    let primary = FlutterMethodChannel(name: Self.channelName, binaryMessenger: messenger)
    primary.setMethodCallHandler { [weak self] call, result in
      Task { @MainActor [weak self] in
        self?.handle(call, result: result)
      }
    }
    channel = primary

    startObservingScenes()
    attachInteractionIfPossible()
    Task { @MainActor [weak self] in
      self?.attachInteractionIfPossible()
    }
  }

  private func startObservingScenes() {
    guard !isObservingScenes else { return }
    isObservingScenes = true
    let center = NotificationCenter.default
    center.addObserver(
      self,
      selector: #selector(handleWindowSceneUpdate),
      name: UIScene.didActivateNotification,
      object: nil
    )
    center.addObserver(
      self,
      selector: #selector(handleWindowSceneUpdate),
      name: UIWindow.didBecomeKeyNotification,
      object: nil
    )
  }

  @objc private func handleWindowSceneUpdate() {
    attachInteractionIfPossible()
  }

  /// Ensures a single `UIPencilInteraction` is attached to the foreground Flutter view.
  func attachInteractionIfPossible() {
    guard let targetView = activeFlutterView() else { return }
    if attachedView === targetView, pencilInteraction != nil {
      return
    }
    if let previousView = attachedView, let existing = pencilInteraction {
      previousView.removeInteraction(existing)
    }

    let interaction = UIPencilInteraction()
    interaction.delegate = self
    interaction.isEnabled = true
    targetView.addInteraction(interaction)
    pencilInteraction = interaction
    attachedView = targetView
  }

  private func activeFlutterView() -> UIView? {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    let orderedScenes =
      scenes.filter { $0.activationState == .foregroundActive }
      + scenes.filter { $0.activationState != .foregroundActive }

    for scene in orderedScenes {
      let windows =
        scene.windows.filter { $0.isKeyWindow }
        + scene.windows.filter { !$0.isKeyWindow }
      for window in windows {
        if let flutterView = findFlutterView(in: window.rootViewController) {
          return flutterView
        }
        if let rootView = window.rootViewController?.view {
          return rootView
        }
      }
    }
    return nil
  }

  private func findFlutterView(in controller: UIViewController?) -> UIView? {
    guard let controller = controller else { return nil }
    if controller is FlutterViewController {
      return controller.view
    }
    for child in controller.children {
      if let found = findFlutterView(in: child) {
        return found
      }
    }
    if let presented = controller.presentedViewController {
      return findFlutterView(in: presented)
    }
    return nil
  }

  // MARK: - Method dispatch

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getCapabilities":
      attachInteractionIfPossible()
      result(capabilitiesPayload())
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func capabilitiesPayload() -> Payload {
    return [
      "preferredTapAction": Self.actionName(for: UIPencilInteraction.preferredTapAction),
      "prefersPencilOnlyDrawing": UIPencilInteraction.prefersPencilOnlyDrawing,
      "supportsSqueeze": Self.supportsSqueeze(),
    ]
  }

  // MARK: - UIPencilInteractionDelegate

  /// Handles Apple Pencil double-tap on iOS/iPadOS 15.0 through 17.4.
  func pencilInteractionDidTap(_ interaction: UIPencilInteraction) {
    emitDoubleTap()
  }

  /// Handles Apple Pencil double-tap on iOS/iPadOS 17.5+ (replaces `pencilInteractionDidTap`).
  @available(iOS 17.5, *)
  func pencilInteraction(
    _ interaction: UIPencilInteraction,
    didReceiveTap tap: UIPencilInteraction.Tap
  ) {
    emitDoubleTap()
  }

  /// Handles Apple Pencil Pro barrel squeeze gestures on iPadOS 17.5+.
  @available(iOS 17.5, *)
  func pencilInteraction(
    _ interaction: UIPencilInteraction,
    didReceiveSqueeze squeeze: UIPencilInteraction.Squeeze
  ) {
    emitSqueeze(squeeze)
  }

  // MARK: - Native -> Dart events

  private func emitDoubleTap() {
    let payload: Payload = [
      "preferredAction": Self.actionName(for: UIPencilInteraction.preferredTapAction),
    ]
    channel?.invokeMethod("onPencilDoubleTap", arguments: payload)
  }

  @available(iOS 17.5, *)
  private func emitSqueeze(_ squeeze: UIPencilInteraction.Squeeze) {
    var payload: Payload = [
      "phase": Self.squeezePhaseName(squeeze.phase),
      "preferredAction": Self.actionName(for: UIPencilInteraction.preferredSqueezeAction),
    ]
    if let location = squeeze.hoverPose?.location {
      payload["x"] = Double(location.x)
      payload["y"] = Double(location.y)
    } else {
      payload["x"] = NSNull()
      payload["y"] = NSNull()
    }
    channel?.invokeMethod("onPencilSqueeze", arguments: payload)
  }

  // MARK: - Wire mapping helpers

  private static func supportsSqueeze() -> Bool {
    if #available(iOS 17.5, *) {
      return UIDevice.current.userInterfaceIdiom == .pad
    }
    return false
  }

  private static func actionName(for action: UIPencilPreferredAction) -> String {
    if #available(iOS 17.5, *) {
      switch action {
      case .showContextualPalette:
        return "showColorPalette"
      case .runSystemShortcut:
        return "ignore"
      default:
        break
      }
    }
    if #available(iOS 16.0, *) {
      if action == .showInkAttributes {
        return "showInkAttributes"
      }
    }
    switch action {
    case .ignore:
      return "ignore"
    case .switchEraser:
      return "switchEraser"
    case .switchPrevious:
      return "switchPrevious"
    case .showColorPalette:
      return "showColorPalette"
    @unknown default:
      return "ignore"
    }
  }

  @available(iOS 17.5, *)
  private static func squeezePhaseName(_ phase: UIPencilInteraction.Phase) -> String {
    switch phase {
    case .began:
      return "began"
    case .changed:
      return "changed"
    case .ended:
      return "ended"
    case .cancelled:
      return "cancelled"
    @unknown default:
      return "cancelled"
    }
  }
}
