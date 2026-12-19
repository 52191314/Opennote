/// 🤖 Generated wholely or partially with Google Antigravity
library;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:saber/components/theming/saber_theme.dart';
import 'package:saber/data/haptics/apple_haptics.dart';

/// Platform-adaptive form text input rendering a refined [CupertinoTextField]
/// with Apple's `#767680` (12% opacity) tertiary fill and clear button on
/// iOS/macOS, and a Material [TextFormField] elsewhere.
class AdaptiveTextField extends StatefulWidget {
  /// Creates an adaptive text field integrated with ancestor [Form] validation.
  const AdaptiveTextField({
    super.key,
    this.controller,
    this.autofillHints,
    this.placeholder,
    this.prefixIcon,
    this.isPassword = false,
    this.keyboardType,
    this.textInputAction,
    required this.focusOrder,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
  });

  /// Canonical Apple tertiary input fill (`#767680` at 12% opacity).
  static const cupertinoFillColor = Color.fromRGBO(0x76, 0x76, 0x80, 0.12);

  /// Optional controller managing the text being edited.
  final TextEditingController? controller;

  /// Autofill hints forwarded to the underlying platform input.
  final Iterable<String>? autofillHints;

  /// Keyboard layout requested when the field gains focus.
  final TextInputType? keyboardType;

  /// Action button label shown on the software keyboard.
  final TextInputAction? textInputAction;

  /// Keyboard traversal order within the enclosing focus group.
  final NumericFocusOrder focusOrder;

  /// Placeholder hint displayed when the input is empty.
  final String? placeholder;

  /// Optional leading icon displayed inside the text field.
  final Widget? prefixIcon;

  /// Whether the text field obscures characters and shows a visibility toggle.
  final bool isPassword;

  /// Optional validation callback registered with an enclosing [Form].
  final String? Function(String?)? validator;

  /// Optional callback invoked whenever the edited text changes.
  final ValueChanged<String>? onChanged;

  /// Optional callback invoked when the user submits the field.
  final ValueChanged<String>? onSubmitted;

  /// Whether this field requests focus automatically on mount.
  final bool autofocus;

  @override
  State<StatefulWidget> createState() => _AdaptiveTextFieldState();
}

class _AdaptiveTextFieldState extends State<AdaptiveTextField> {
  var obscureText = false;
  TextEditingController? _fallbackController;
  final _focusNode = FocusNode();
  final _formFieldKey = GlobalKey<FormFieldState<String>>();

  TextEditingController get _effectiveController =>
      widget.controller ?? (_fallbackController ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    obscureText = widget.isPassword;
    _effectiveController.addListener(_handleControllerChanged);
    _focusNode.addListener(_handleFocusChanged);
  }

  @override
  void didUpdateWidget(covariant AdaptiveTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      (oldWidget.controller ?? _fallbackController)?.removeListener(
        _handleControllerChanged,
      );
      if (oldWidget.controller == null && widget.controller != null) {
        _fallbackController?.dispose();
        _fallbackController = null;
      }
      _effectiveController.addListener(_handleControllerChanged);
      final text = _effectiveController.text;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final fieldState = _formFieldKey.currentState;
        if (mounted && fieldState != null && fieldState.value != text) {
          fieldState.didChange(text);
        }
      });
    }
  }

  void _handleControllerChanged() {
    final fieldState = _formFieldKey.currentState;
    final currentText = _effectiveController.text;
    if (fieldState != null && fieldState.value != currentText) {
      fieldState.didChange(currentText);
    }
  }

  void _handleFocusChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    (widget.controller ?? _fallbackController)?.removeListener(
      _handleControllerChanged,
    );
    _fallbackController?.dispose();
    _focusNode
      ..removeListener(_handleFocusChanged)
      ..dispose();
    super.dispose();
  }

  void _togglePasswordVisibility() {
    AppleHaptics.selection();
    setState(() {
      obscureText = !obscureText;
    });
  }

  Widget? _buildMaterialSuffixIcon() {
    if (!widget.isPassword) return null;
    return IconButton(
      icon: Icon(obscureText ? Icons.visibility_off : Icons.visibility),
      iconSize: 18,
      tooltip: obscureText ? 'Show password' : 'Hide password',
      onPressed: _togglePasswordVisibility,
    );
  }

  Widget? _buildCupertinoSuffixIcon(ColorScheme colorScheme) {
    if (!widget.isPassword) return null;
    return FocusTraversalOrder(
      order: NumericFocusOrder(widget.focusOrder.order + 100),
      child: Semantics(
        button: true,
        label: obscureText ? 'Show password' : 'Hide password',
        child: CupertinoButton(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          minimumSize: const Size(36, 36),
          onPressed: _togglePasswordVisibility,
          child: Icon(
            obscureText ? CupertinoIcons.eye_slash : CupertinoIcons.eye,
            size: 18,
            color: colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    var keyboardType = widget.keyboardType;
    if (widget.isPassword) {
      keyboardType = obscureText ? null : TextInputType.visiblePassword;
    }

    if (theme.platform.isCupertino) {
      final clearLabel =
          Localizations.of<CupertinoLocalizations>(
            context,
            CupertinoLocalizations,
          )?.clearButtonLabel ??
          'Clear';
      final errorColor = CupertinoColors.systemRed.resolveFrom(context);

      return FormField<String>(
        key: _formFieldKey,
        initialValue: _effectiveController.text,
        validator: widget.validator,
        builder: (field) {
          final hasError = field.hasError;
          final isFocused = _focusNode.hasFocus;
          final borderColor = hasError
              ? errorColor
              : (isFocused
                    ? colorScheme.primary.withValues(alpha: 0.85)
                    : colorScheme.onSurface.withValues(alpha: 0.08));

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FocusTraversalOrder(
                order: widget.focusOrder,
                child: CupertinoTextField(
                  controller: _effectiveController,
                  focusNode: _focusNode,
                  autofocus: widget.autofocus,
                  autofillHints: widget.autofillHints,
                  keyboardType: keyboardType,
                  textInputAction: widget.textInputAction,
                  obscureText: obscureText,
                  cursorColor: colorScheme.primary,
                  clearButtonMode: widget.isPassword
                      ? OverlayVisibilityMode.never
                      : OverlayVisibilityMode.editing,
                  clearButtonSemanticLabel: clearLabel,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: AdaptiveTextField.cupertinoFillColor,
                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                    border: Border.all(
                      color: borderColor,
                      width: isFocused || hasError ? 1.2 : 0.6,
                    ),
                  ),
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: 16,
                    letterSpacing: -0.2,
                  ),
                  placeholder: widget.placeholder,
                  placeholderStyle: TextStyle(
                    color: colorScheme.onSurface.withValues(alpha: 0.42),
                    fontSize: 16,
                    letterSpacing: -0.2,
                  ),
                  prefix: widget.prefixIcon != null
                      ? Padding(
                          padding: const EdgeInsets.only(left: 10),
                          child: IconTheme.merge(
                            data: IconThemeData(
                              size: 18,
                              color: colorScheme.onSurface.withValues(
                                alpha: 0.56,
                              ),
                            ),
                            child: widget.prefixIcon!,
                          ),
                        )
                      : null,
                  suffix: _buildCupertinoSuffixIcon(colorScheme),
                  onChanged: (value) {
                    field.didChange(value);
                    widget.onChanged?.call(value);
                  },
                  onSubmitted: widget.onSubmitted,
                ),
              ),
              if (hasError && field.errorText != null)
                Padding(
                  padding: const EdgeInsets.only(top: 5, left: 4, right: 4),
                  child: Text(
                    field.errorText!,
                    style: TextStyle(
                      color: errorColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      letterSpacing: -0.05,
                    ),
                  ),
                ),
            ],
          );
        },
      );
    }

    final materialSuffix = _buildMaterialSuffixIcon();
    return FocusTraversalOrder(
      order: widget.focusOrder,
      child: TextFormField(
        controller: widget.controller,
        autofocus: widget.autofocus,
        autofillHints: widget.autofillHints,
        keyboardType: keyboardType,
        textInputAction: widget.textInputAction,
        obscureText: obscureText,
        validator: widget.validator,
        onChanged: widget.onChanged,
        onFieldSubmitted: widget.onSubmitted,
        decoration: InputDecoration(
          labelText: widget.placeholder,
          labelStyle: TextStyle(
            color: colorScheme.onSurface.withValues(alpha: 0.5),
          ),
          prefixIcon: widget.prefixIcon,
          suffixIcon: materialSuffix != null
              ? FocusTraversalOrder(
                  order: NumericFocusOrder(widget.focusOrder.order + 100),
                  child: materialSuffix,
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 8,
            horizontal: 12,
          ),
          border: OutlineInputBorder(
            borderSide: BorderSide(
              color: colorScheme.onSurface.withValues(alpha: 0.12),
            ),
            borderRadius: const BorderRadius.all(Radius.circular(8)),
          ),
        ),
      ),
    );
  }
}
