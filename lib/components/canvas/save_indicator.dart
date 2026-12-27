/// Modified with GPT-6 Codex.
library;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:saber/components/theming/adaptive_circular_progress_indicator.dart';
import 'package:saber/data/is_this_a_test.dart';
import 'package:saber/data/routes.dart';
import 'package:saber/i18n/strings.g.dart';

/// Replaces the back button as the
/// [AppBar.leading] widget in the [AppBar]
/// to indicate the state of saving in the editor.
class SaveIndicator extends StatelessWidget {
  const SaveIndicator({
    super.key,
    required this.savingState,
    required this.triggerSave,
    this.inline = false,
  });

  /// Hides the back action when the toolbar already has a navigation button.
  final bool inline;

  final ValueNotifier<SavingState> savingState;
  final VoidCallback triggerSave;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: savingState,
      builder: (context, state, _) {
        if (inline && state == SavingState.saved)
          return const SizedBox.shrink();
        return AnimatedSwitcher(
          duration: isThisATest
              ? Duration.zero
              : const Duration(milliseconds: 300),
          child: IconButton(
            key: ValueKey(state),
            tooltip: state == SavingState.waitingToSave
                ? t.editor.actions.save
                : null,
            iconSize: inline ? 18 : null,
            onPressed: state == SavingState.saving
                ? null
                : () => _onPressed(context),
            icon: switch (state) {
              .waitingToSave => const Icon(Icons.save),
              .saving => const AdaptiveCircularProgressIndicator(),
              .saved => const Icon(Icons.arrow_back),
            },
          ),
        );
      },
    );
  }

  void _onPressed(BuildContext context) {
    switch (savingState.value) {
      case .waitingToSave:
        triggerSave();
      case .saving:
        break;
      case .saved:
        _back(context);
    }
  }

  void _back(BuildContext context) {
    final navigator = Navigator.of(context);
    final isWhiteboard = !navigator.canPop();
    if (isWhiteboard) {
      // if on whiteboard, go to "recents" tab of home screen
      context.go(HomeRoutes.getRoute(0));
    } else {
      navigator.pop();
    }
  }
}

enum SavingState { waitingToSave, saving, saved }
