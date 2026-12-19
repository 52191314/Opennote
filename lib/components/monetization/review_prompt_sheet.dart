/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
/// 🤖 Modified with Antigravity; Google DeepMind
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:saber/components/design_system/opennote_tokens.dart';
import 'package:saber/components/monetization/monetization_apple_style.dart';
import 'package:saber/data/haptics/apple_haptics.dart';

/// Internal step of the gentle two-step appreciation & feedback sheet.
enum _ReviewPromptStep {
  sentimentCheck,
  positiveStoreReview,
  privateFeedback,
  feedbackSubmitted,
}

/// Callback signature for private constructive feedback submission.
typedef ReviewFeedbackCallback =
    void Function(String message, Set<String> selectedTopics);

/// Respectful, Apple-friendly two-step appreciation and feedback sheet.
///
/// Step 1 asks "How is Opennote working for you?".
/// - "Love it!" warmly invites a quick native store rating.
/// - "Could be better" offers a quiet private feedback form so rough edges are
///   heard directly without pressure.
class ReviewPromptSheet extends StatefulWidget {
  /// Creates a [ReviewPromptSheet].
  const ReviewPromptSheet({
    super.key,
    this.onRequestStoreReview,
    this.onSubmitFeedback,
    this.onDismiss,
  });

  /// Invoked when a happy user confirms rating Opennote on the Store.
  final VoidCallback? onRequestStoreReview;

  /// Invoked when a user submits constructive private feedback.
  final ReviewFeedbackCallback? onSubmitFeedback;

  /// Invoked when the user dismisses the prompt.
  final VoidCallback? onDismiss;

  /// Presents [ReviewPromptSheet] as a calm Apple-style modal bottom sheet.
  static Future<void> show(
    BuildContext context, {
    VoidCallback? onRequestStoreReview,
    ReviewFeedbackCallback? onSubmitFeedback,
    VoidCallback? onDismiss,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(OpennoteTokens.radiusLg),
        ),
      ),
      builder: (sheetContext) => ReviewPromptSheet(
        onRequestStoreReview: onRequestStoreReview,
        onSubmitFeedback: onSubmitFeedback,
        onDismiss: () {
          Navigator.of(sheetContext).maybePop();
          onDismiss?.call();
        },
      ),
    );
  }

  @override
  State<ReviewPromptSheet> createState() => _ReviewPromptSheetState();
}

class _ReviewPromptSheetState extends State<ReviewPromptSheet> {
  static const _feedbackTopics = <String>[
    'Drawing & Ink',
    'Templates',
    'Cloud Sync',
    'PDF / Export',
    'Performance',
  ];

  var _step = _ReviewPromptStep.sentimentCheck;
  final _feedbackController = TextEditingController();
  final _selectedTopics = <String>{};

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  void _handleLoveIt() {
    unawaited(AppleHaptics.success());
    setState(() => _step = _ReviewPromptStep.positiveStoreReview);
    widget.onRequestStoreReview?.call();
  }

  void _handleCouldBeBetter() {
    unawaited(AppleHaptics.light());
    setState(() => _step = _ReviewPromptStep.privateFeedback);
  }

  void _handleSubmitFeedback() {
    unawaited(AppleHaptics.medium());
    widget.onSubmitFeedback?.call(
      _feedbackController.text.trim(),
      Set<String>.unmodifiable(_selectedTopics),
    );
    setState(() => _step = _ReviewPromptStep.feedbackSubmitted);
  }

  void _handleClose() {
    unawaited(AppleHaptics.light());
    if (widget.onDismiss != null) {
      widget.onDismiss!();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final viewInsets = MediaQuery.viewInsetsOf(context);

    return ColoredBox(
      color: MonetizationAppleStyle.sheetBackground(brightness),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.only(bottom: viewInsets.bottom),
          child: SingleChildScrollView(
            physics: MonetizationAppleStyle.scrollPhysics(context),
            padding: const EdgeInsets.fromLTRB(
              OpennoteTokens.s5,
              OpennoteTokens.s2 + 2,
              OpennoteTokens.s5,
              OpennoteTokens.s5,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const MonetizationSheetGrabber(),
                    Align(
                      alignment: Alignment.centerRight,
                      child: MonetizationCloseButton(
                        key: const Key('review_close_button'),
                        onPressed: _handleClose,
                      ),
                    ),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: switch (_step) {
                        _ReviewPromptStep.sentimentCheck => _buildSentimentStep(
                          context,
                        ),
                        _ReviewPromptStep.positiveStoreReview =>
                          _buildPositiveStep(context),
                        _ReviewPromptStep.privateFeedback =>
                          _buildPrivateFeedbackStep(context),
                        _ReviewPromptStep.feedbackSubmitted =>
                          _buildThankYouFeedbackStep(context),
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSentimentStep(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = scheme.brightness;
    final accent = MonetizationAppleStyle.accentColor(brightness);
    final warmGold = MonetizationAppleStyle.warmGold(brightness);

    return Column(
      key: const ValueKey('review_step_sentiment'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  accent.withValues(alpha: 0.16),
                  warmGold.withValues(alpha: 0.14),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: SizedBox(
              width: 58,
              height: 58,
              child: Icon(Icons.auto_awesome_rounded, color: accent, size: 28),
            ),
          ),
        ),
        const SizedBox(height: OpennoteTokens.s4),
        Text(
          'How is Opennote working for you?',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.35,
            color: scheme.onSurface,
          ),
        ),
        const SizedBox(height: OpennoteTokens.s2),
        Text(
          'We are a small team crafting a calmer studio for handwriting and thinking. Your note genuinely helps.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.44,
          ),
        ),
        const SizedBox(height: OpennoteTokens.s5),
        SizedBox(
          height: 50,
          child: FilledButton.icon(
            key: const Key('review_love_it_button'),
            onPressed: _handleLoveIt,
            style: FilledButton.styleFrom(
              backgroundColor: OpennoteTokens.brandSeed,
              foregroundColor: Colors.white,
              splashFactory: MonetizationAppleStyle.splashFactory(context),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(
                  Radius.circular(OpennoteTokens.radiusMd),
                ),
              ),
            ),
            icon: const Icon(Icons.favorite_rounded, size: 18),
            label: const Text(
              'Love it!',
              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(height: OpennoteTokens.s2 + 2),
        SizedBox(
          height: 48,
          child: OutlinedButton.icon(
            key: const Key('review_could_be_better_button'),
            onPressed: _handleCouldBeBetter,
            style: OutlinedButton.styleFrom(
              splashFactory: MonetizationAppleStyle.splashFactory(context),
              side: BorderSide(
                color: MonetizationAppleStyle.hairlineColor(brightness),
                width: MonetizationAppleStyle.hairlineWidth(context),
              ),
              backgroundColor: MonetizationAppleStyle.cardSurface(brightness),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(
                  Radius.circular(OpennoteTokens.radiusMd),
                ),
              ),
            ),
            icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
            label: const Text(
              'Could be better',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        const SizedBox(height: OpennoteTokens.s1),
        TextButton(
          key: const Key('review_later_button'),
          onPressed: _handleClose,
          style: TextButton.styleFrom(
            minimumSize: const Size(44, 44),
            foregroundColor: scheme.onSurfaceVariant,
            splashFactory: MonetizationAppleStyle.splashFactory(context),
          ),
          child: const Text('Maybe later'),
        ),
      ],
    );
  }

  Widget _buildPositiveStep(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = scheme.brightness;
    final successColor = MonetizationAppleStyle.successColor(brightness);
    final isGooglePlay = MonetizationAppleStyle.usesGooglePlayCopy(context);
    final storeName = isGooglePlay ? 'Google Play' : 'the App Store';

    return Column(
      key: const ValueKey('review_step_positive'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: successColor.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: SizedBox(
              width: 58,
              height: 58,
              child: Icon(Icons.star_rounded, color: successColor, size: 30),
            ),
          ),
        ),
        const SizedBox(height: OpennoteTokens.s4),
        Text(
          'Thank you for supporting Opennote!',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.35,
            color: scheme.onSurface,
          ),
        ),
        const SizedBox(height: OpennoteTokens.s2),
        Text(
          'A quick rating on $storeName helps other students, creators, and thinkers discover a calmer place for their notes.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.44,
          ),
        ),
        const SizedBox(height: OpennoteTokens.s5),
        SizedBox(
          height: 50,
          child: FilledButton(
            key: const Key('review_done_button'),
            onPressed: _handleClose,
            style: FilledButton.styleFrom(
              backgroundColor: OpennoteTokens.brandSeed,
              foregroundColor: Colors.white,
              splashFactory: MonetizationAppleStyle.splashFactory(context),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(
                  Radius.circular(OpennoteTokens.radiusMd),
                ),
              ),
            ),
            child: const Text(
              'Done',
              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPrivateFeedbackStep(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final brightness = scheme.brightness;
    final hairline = MonetizationAppleStyle.hairlineColor(brightness);
    final hairlineWidth = MonetizationAppleStyle.hairlineWidth(context);

    return Column(
      key: const ValueKey('review_step_feedback'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'How can we make Opennote better?',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.35,
            color: scheme.onSurface,
          ),
        ),
        const SizedBox(height: OpennoteTokens.s2),
        Text(
          'Tell us what felt rough or missing — your note goes straight to the people building Opennote.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.42,
          ),
        ),
        const SizedBox(height: OpennoteTokens.s4),
        Wrap(
          spacing: OpennoteTokens.s2,
          runSpacing: OpennoteTokens.s2,
          children: [
            for (final topic in _feedbackTopics)
              FilterChip(
                label: Text(topic),
                selected: _selectedTopics.contains(topic),
                side: BorderSide(color: hairline, width: hairlineWidth),
                onSelected: (selected) {
                  unawaited(AppleHaptics.selection());
                  setState(() {
                    if (selected) {
                      _selectedTopics.add(topic);
                    } else {
                      _selectedTopics.remove(topic);
                    }
                  });
                },
              ),
          ],
        ),
        const SizedBox(height: OpennoteTokens.s4),
        TextField(
          key: const Key('review_feedback_textfield'),
          controller: _feedbackController,
          maxLines: 3,
          minLines: 2,
          textInputAction: TextInputAction.newline,
          decoration: InputDecoration(
            hintText: 'Share details or ideas (optional)...',
            filled: true,
            fillColor: MonetizationAppleStyle.subtleFill(brightness),
            border: OutlineInputBorder(
              borderRadius: const BorderRadius.all(
                Radius.circular(OpennoteTokens.radiusMd),
              ),
              borderSide: BorderSide(color: hairline, width: hairlineWidth),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: const BorderRadius.all(
                Radius.circular(OpennoteTokens.radiusMd),
              ),
              borderSide: BorderSide(color: hairline, width: hairlineWidth),
            ),
          ),
        ),
        const SizedBox(height: OpennoteTokens.s4),
        SizedBox(
          height: 50,
          child: FilledButton(
            key: const Key('review_send_feedback_button'),
            onPressed: _handleSubmitFeedback,
            style: FilledButton.styleFrom(
              backgroundColor: OpennoteTokens.brandSeed,
              foregroundColor: Colors.white,
              splashFactory: MonetizationAppleStyle.splashFactory(context),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(
                  Radius.circular(OpennoteTokens.radiusMd),
                ),
              ),
            ),
            child: const Text(
              'Send Private Feedback',
              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(height: OpennoteTokens.s1),
        TextButton(
          onPressed: () {
            unawaited(AppleHaptics.light());
            setState(() => _step = _ReviewPromptStep.sentimentCheck);
          },
          style: TextButton.styleFrom(
            minimumSize: const Size(44, 44),
            foregroundColor: scheme.onSurfaceVariant,
            splashFactory: MonetizationAppleStyle.splashFactory(context),
          ),
          child: const Text('Back'),
        ),
      ],
    );
  }

  Widget _buildThankYouFeedbackStep(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = MonetizationAppleStyle.accentColor(scheme.brightness);

    return Column(
      key: const ValueKey('review_step_submitted'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: SizedBox(
              width: 58,
              height: 58,
              child: Icon(
                Icons.mark_email_read_rounded,
                color: accent,
                size: 28,
              ),
            ),
          ),
        ),
        const SizedBox(height: OpennoteTokens.s4),
        Text(
          'Thanks — we heard you!',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.35,
            color: scheme.onSurface,
          ),
        ),
        const SizedBox(height: OpennoteTokens.s2),
        Text(
          'Your feedback has been logged so we can prioritize improvements in upcoming releases.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.44,
          ),
        ),
        const SizedBox(height: OpennoteTokens.s5),
        SizedBox(
          height: 50,
          child: FilledButton(
            key: const Key('review_feedback_done_button'),
            onPressed: _handleClose,
            style: FilledButton.styleFrom(
              backgroundColor: OpennoteTokens.brandSeed,
              foregroundColor: Colors.white,
              splashFactory: MonetizationAppleStyle.splashFactory(context),
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.all(
                  Radius.circular(OpennoteTokens.radiusMd),
                ),
              ),
            ),
            child: const Text(
              'Done',
              style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}
