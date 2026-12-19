/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
/// 🤖 Modified with Claude Opus 4.5; Google Antigravity
/// 🤖 Modified with Antigravity; Google DeepMind
library;

import 'package:flutter/material.dart';

/// Contextual feature trigger that opened a paywall or Pro gate surface.
enum PaywallTriggerContext {
  /// Triggered from engineering paper templates (isometric, schematic, Smith chart).
  engineeringTemplates,

  /// Triggered from multi-device encrypted cloud sync settings or prompts.
  infiniteCloudSync,

  /// Triggered from high-resolution SVG/PDF vector or batch notebook export.
  vectorBatchExport,

  /// Triggered from precision drafting tools (ruler, protractor, snap shapes).
  precisionDrafting,

  /// Triggered when creating beyond the free notebook limit.
  unlimitedNotebooks,

  /// Triggered during Day-0 onboarding trial offer.
  onboardingTrial,

  /// Triggered from Home or Settings Pro upgrade entry points.
  generalUpgrade,
}

/// Billing cadence for an Opennote Pro plan.
enum PaywallBillingPeriod {
  /// Yearly auto-renewing subscription.
  annual,

  /// Monthly auto-renewing subscription.
  monthly,

  /// One-time non-consumable lifetime purchase.
  lifetime,
}

/// Interactive purchase lifecycle state displayed by paywall CTAs.
enum PaywallPurchaseState {
  /// Ready for user interaction.
  idle,

  /// Currently processing a purchase with the store.
  purchasing,

  /// Currently restoring previous purchases.
  restoring,

  /// Purchase or restore succeeded.
  success,

  /// Purchase or restore failed; display calm recovery feedback.
  error,

  /// Waiting for external store approval (e.g. Apple Ask to Buy).
  pending,

  /// User dismissed the native payment sheet; returns calmly without errors.
  cancelled,

  /// User already holds an active Opennote Pro entitlement.
  alreadyPro,
}

/// Single benefit bullet rendered in paywall and contextual gate surfaces.
@immutable
class ProFeatureHighlight {
  /// Creates a [ProFeatureHighlight].
  const ProFeatureHighlight({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.isPrimaryHighlight = false,
  });

  /// Material icon representing the feature.
  final IconData icon;

  /// Short scannable headline for the feature.
  final String title;

  /// Concise one-line value explanation.
  final String subtitle;

  /// Whether this highlight should receive subtle visual emphasis.
  final bool isPrimaryHighlight;
}

/// Presentation view-model for a selectable Opennote Pro plan card.
@immutable
class PaywallPlanViewModel {
  /// Creates a [PaywallPlanViewModel].
  const PaywallPlanViewModel({
    required this.id,
    required this.title,
    required this.billingPeriod,
    required this.priceDisplay,
    this.equivalentMonthlyDisplay,
    this.badgeText,
    this.savingsPill,
    this.freeTrialDays = 0,
    this.billingFootnote,
    this.isRecommended = false,
  });

  /// Store SKU or logical plan identifier.
  final String id;

  /// User-facing plan title (e.g. `Annual`, `Monthly`, `Lifetime`).
  final String title;

  /// Billing cadence for this plan.
  final PaywallBillingPeriod billingPeriod;

  /// Formatted primary price string (e.g. `$9.99/yr`).
  final String priceDisplay;

  /// Optional per-month breakdown or billing subtitle (e.g. `$0.83/mo`).
  final String? equivalentMonthlyDisplay;

  /// Optional top ribbon or callout label (e.g. `Best Value · Save 50%`).
  final String? badgeText;

  /// Optional compact inline savings pill (e.g. `Save 50%`).
  final String? savingsPill;

  /// Number of free trial days offered before first charge (`0` if none).
  final int freeTrialDays;

  /// Clear billing disclosure shown beneath the primary CTA button.
  final String? billingFootnote;

  /// Whether this plan is anchored and pre-selected by default.
  final bool isRecommended;

  /// Whether this plan includes an introductory free trial.
  bool get hasFreeTrial => freeTrialDays > 0;

  /// Clear human-readable billing cadence label shown on the plan card.
  String get billingPeriodLabel => switch (billingPeriod) {
    PaywallBillingPeriod.annual => 'Billed annually',
    PaywallBillingPeriod.monthly => 'Billed monthly',
    PaywallBillingPeriod.lifetime => 'One-time purchase',
  };

  /// Dynamic primary CTA button label matched to this plan.
  String get ctaLabel {
    if (hasFreeTrial) return 'Start $freeTrialDays-Day Free Trial';
    if (billingPeriod == PaywallBillingPeriod.lifetime) {
      return 'Unlock Lifetime Pro';
    }
    return 'Continue with $title';
  }

  /// Concise disclosure line rendered directly below the CTA button.
  String get effectiveFootnote {
    if (billingFootnote != null) return billingFootnote!;
    if (hasFreeTrial) {
      return '$freeTrialDays days free, then $priceDisplay · Cancel anytime';
    }
    if (billingPeriod == PaywallBillingPeriod.lifetime) {
      return 'One-time purchase ($priceDisplay) · No recurring fees';
    }
    return 'Billed at $priceDisplay · Cancel anytime';
  }

  /// Calm reassurance strip rendered directly beneath the primary CTA.
  String reassuranceStrip({bool isGooglePlay = false}) {
    final settingsLabel = isGooglePlay
        ? 'Google Play Settings'
        : 'Apple Settings';
    if (billingPeriod == PaywallBillingPeriod.lifetime) {
      return 'One-time purchase · Yours forever · Private & ad-free';
    }
    if (hasFreeTrial) {
      return '$freeTrialDays-day free trial · Cancel anytime in $settingsLabel · Private & ad-free';
    }
    return 'Cancel anytime in $settingsLabel · Private & ad-free';
  }

  /// Full App Store Guideline 3.1.2 auto-renewable subscription disclosure.
  String autoRenewalDisclosure({bool isGooglePlay = false}) {
    final accountLabel = isGooglePlay
        ? 'Google Play account'
        : 'Apple ID account';
    final manageLabel = isGooglePlay
        ? 'Google Play Account Settings'
        : 'Apple Account Settings';

    if (billingPeriod == PaywallBillingPeriod.lifetime) {
      return 'One-time payment of $priceDisplay will be charged to your '
          '$accountLabel at confirmation of purchase. No recurring '
          'subscription or auto-renewal.';
    }

    final trialClause = hasFreeTrial
        ? ' after your $freeTrialDays-day free trial ends'
        : '';
    return 'Payment will be charged to your $accountLabel at confirmation of '
        'purchase$trialClause. Subscription automatically renews at '
        '$priceDisplay unless canceled at least 24 hours before the end of '
        'the current period. Manage or cancel anytime in $manageLabel.';
  }

  /// Returns a copy of this plan with updated fields.
  PaywallPlanViewModel copyWith({
    String? id,
    String? title,
    PaywallBillingPeriod? billingPeriod,
    String? priceDisplay,
    String? equivalentMonthlyDisplay,
    String? badgeText,
    String? savingsPill,
    int? freeTrialDays,
    String? billingFootnote,
    bool? isRecommended,
  }) {
    return PaywallPlanViewModel(
      id: id ?? this.id,
      title: title ?? this.title,
      billingPeriod: billingPeriod ?? this.billingPeriod,
      priceDisplay: priceDisplay ?? this.priceDisplay,
      equivalentMonthlyDisplay:
          equivalentMonthlyDisplay ?? this.equivalentMonthlyDisplay,
      badgeText: badgeText ?? this.badgeText,
      savingsPill: savingsPill ?? this.savingsPill,
      freeTrialDays: freeTrialDays ?? this.freeTrialDays,
      billingFootnote: billingFootnote ?? this.billingFootnote,
      isRecommended: isRecommended ?? this.isRecommended,
    );
  }
}

/// Contextual copy and benefits tailored to the feature trigger.
@immutable
class PaywallContext {
  /// Creates a [PaywallContext].
  const PaywallContext({
    required this.trigger,
    required this.headline,
    required this.subheadline,
    required this.highlights,
    this.eyebrow = 'OPENNOTE PRO',
    this.lockedFeatureName,
    this.lockedFeatureIcon,
    this.showcaseTagline,
  });

  /// Trigger that launched this paywall or feature gate.
  final PaywallTriggerContext trigger;

  /// Uppercase micro-label above the hero title.
  final String eyebrow;

  /// Calm, human-centered hero headline.
  final String headline;

  /// Concise supporting value proposition.
  final String subheadline;

  /// Tailored benefit bullets (4 recommended for full paywall, 3 for gate).
  final List<ProFeatureHighlight> highlights;

  /// Specific feature title showcased by contextual gate sheets.
  final String? lockedFeatureName;

  /// Specific icon representing the showcased feature in gate sheets.
  final IconData? lockedFeatureIcon;

  /// Optional warm studio preview caption displayed inside feature gate sheets.
  final String? showcaseTagline;

  /// Warm feature showcase tailored for Infinite Paper canvases.
  factory PaywallContext.infinitePaper() => const PaywallContext(
    trigger: PaywallTriggerContext.unlimitedNotebooks,
    headline: 'Think Freely on Infinite Paper',
    subheadline:
        'Give your ideas room to breathe with boundless canvases, effortless Apple Pencil flow, and zero page walls.',
    lockedFeatureName: 'Infinite Paper',
    lockedFeatureIcon: Icons.all_inclusive_rounded,
    showcaseTagline: 'A quiet, boundless canvas built for deep focus.',
    highlights: [
      ProFeatureHighlight(
        icon: Icons.all_inclusive_rounded,
        title: 'Boundless Infinite Paper',
        subtitle: 'Pan and zoom smoothly without running out of space.',
        isPrimaryHighlight: true,
      ),
      ProFeatureHighlight(
        icon: Icons.edit_rounded,
        title: 'Effortless Apple Pencil Flow',
        subtitle:
            'Low-latency ink and gentle palm rejection for long sessions.',
      ),
      ProFeatureHighlight(
        icon: Icons.layers_rounded,
        title: 'Unlimited Layers & Notebooks',
        subtitle: 'Separate sketches, annotations, and final notes cleanly.',
      ),
      ProFeatureHighlight(
        icon: Icons.lock_outline_rounded,
        title: 'Private & Ad-Free Forever',
        subtitle: 'Your thoughts stay on your devices and encrypted sync.',
      ),
    ],
  );

  /// Warm feature showcase tailored for Unlimited Layers.
  factory PaywallContext.unlimitedLayers() => const PaywallContext(
    trigger: PaywallTriggerContext.precisionDrafting,
    headline: 'Layer Your Sketches Without Clutter',
    subheadline:
        'Keep rough Pencil ideas, clean diagrams, and study annotations neatly separated and easy to toggle.',
    lockedFeatureName: 'Unlimited Layers',
    lockedFeatureIcon: Icons.layers_rounded,
    showcaseTagline: 'Build clean notes layer by layer with calm control.',
    highlights: [
      ProFeatureHighlight(
        icon: Icons.layers_rounded,
        title: 'Unlimited Canvas Layers',
        subtitle:
            'Trace, annotate, and hide notes without disturbing ink below.',
        isPrimaryHighlight: true,
      ),
      ProFeatureHighlight(
        icon: Icons.architecture_rounded,
        title: 'Precision Drafting Toolkit',
        subtitle: 'Magnetic ruler, protractor, and clean geometric snaps.',
      ),
      ProFeatureHighlight(
        icon: Icons.grid_4x4_rounded,
        title: 'Full Studio Paper Library',
        subtitle: 'Isometric, Cornell, dot, and warm engineering papers.',
      ),
      ProFeatureHighlight(
        icon: Icons.ios_share_rounded,
        title: 'Crisp Vector & PDF Export',
        subtitle: 'Share layered artwork as razor-sharp PDFs and SVGs.',
      ),
    ],
  );

  /// Warm feature showcase tailored for Study Tape Pro.
  factory PaywallContext.studyTapePro() => const PaywallContext(
    trigger: PaywallTriggerContext.engineeringTemplates,
    headline: 'Study Calmly with Study Tape Pro',
    subheadline:
        'Cover key formulas and terms right on your handwritten pages, then tap to reveal as you master each concept.',
    lockedFeatureName: 'Study Tape Pro',
    lockedFeatureIcon: Icons.style_rounded,
    showcaseTagline: 'Turn handwritten notes into calm active-recall sessions.',
    highlights: [
      ProFeatureHighlight(
        icon: Icons.style_rounded,
        title: 'Interactive Study Tape & Reveal',
        subtitle: 'Quiz yourself directly on Apple Pencil notes and PDFs.',
        isPrimaryHighlight: true,
      ),
      ProFeatureHighlight(
        icon: Icons.grid_4x4_rounded,
        title: 'Cornell & Engineering Papers',
        subtitle: 'Structured study templates designed for clarity and memory.',
      ),
      ProFeatureHighlight(
        icon: Icons.all_inclusive_rounded,
        title: 'Unlimited Notebooks & Folders',
        subtitle: 'Keep every semester, lecture, and review sheet organized.',
      ),
      ProFeatureHighlight(
        icon: Icons.cloud_done_rounded,
        title: 'Private Encrypted Sync',
        subtitle: 'Review smoothly on iPad at your desk or iPhone on the go.',
      ),
    ],
  );

  /// Warm feature showcase tailored for PDF Studio & Vector Export.
  factory PaywallContext.pdfStudio() => const PaywallContext(
    trigger: PaywallTriggerContext.vectorBatchExport,
    headline: 'Share Crisp, Publication-Ready PDFs',
    subheadline:
        'Annotate lecture decks and export razor-sharp vector PDFs and SVGs in one calm tap.',
    lockedFeatureName: 'PDF Studio',
    lockedFeatureIcon: Icons.picture_as_pdf_rounded,
    showcaseTagline: 'Sharp vector exports that look effortless in every doc.',
    highlights: [
      ProFeatureHighlight(
        icon: Icons.picture_as_pdf_rounded,
        title: 'Razor-Sharp Vector PDF & SVG',
        subtitle: 'Zero pixelation in lab reports, papers, and client decks.',
        isPrimaryHighlight: true,
      ),
      ProFeatureHighlight(
        icon: Icons.library_books_rounded,
        title: 'One-Tap Batch Notebook Export',
        subtitle: 'Bundle complete folders into clean, shareable documents.',
      ),
      ProFeatureHighlight(
        icon: Icons.layers_rounded,
        title: 'Clean Annotation Layers',
        subtitle: 'Mark up imported PDFs without altering the original pages.',
      ),
      ProFeatureHighlight(
        icon: Icons.lock_outline_rounded,
        title: 'Private Local-First Workflow',
        subtitle: 'Export directly from your device with zero cloud lock-in.',
      ),
    ],
  );

  /// Returns curated, empathetic Apple-native copy for a given [trigger].
  factory PaywallContext.forTrigger(PaywallTriggerContext trigger) {
    return switch (trigger) {
      PaywallTriggerContext.engineeringTemplates => const PaywallContext(
        trigger: PaywallTriggerContext.engineeringTemplates,
        headline: 'Draft on Precision Engineering Paper',
        subheadline:
            'Unlock warm isometric grids, circuit schematics, Cornell study layouts, and bespoke papers built for Apple Pencil comfort.',
        lockedFeatureName: 'Engineering Templates',
        lockedFeatureIcon: Icons.grid_4x4_rounded,
        showcaseTagline: 'Thoughtful studio papers that keep your focus calm.',
        highlights: [
          ProFeatureHighlight(
            icon: Icons.grid_4x4_rounded,
            title: 'Engineering & Isometric Papers',
            subtitle: 'Isometric, polar, Smith chart, and warm studio grids.',
            isPrimaryHighlight: true,
          ),
          ProFeatureHighlight(
            icon: Icons.straighten_rounded,
            title: 'Effortless Precision Drafting',
            subtitle: 'Magnetic ruler, protractor, and clean geometric snaps.',
          ),
          ProFeatureHighlight(
            icon: Icons.picture_as_pdf_rounded,
            title: 'Crisp Vector & Batch Export',
            subtitle: 'Publication-ready SVG and multi-notebook PDF exports.',
          ),
          ProFeatureHighlight(
            icon: Icons.lock_outline_rounded,
            title: 'Private, Encrypted Sync',
            subtitle: 'Keep every notebook backed up privately across devices.',
          ),
        ],
      ),
      PaywallTriggerContext.infiniteCloudSync => const PaywallContext(
        trigger: PaywallTriggerContext.infiniteCloudSync,
        headline: 'Your Notes, Quietly Synced Everywhere',
        subheadline:
            'End-to-end encrypted backup across iPad, iPhone, and desktop so your thoughts are always waiting right where you left them.',
        lockedFeatureName: 'Infinite Cloud Sync',
        lockedFeatureIcon: Icons.cloud_sync_rounded,
        showcaseTagline: 'Private by design, always ready on every screen.',
        highlights: [
          ProFeatureHighlight(
            icon: Icons.cloud_sync_rounded,
            title: 'Automatic Encrypted Sync',
            subtitle: 'Offline-first speed with seamless private backup.',
            isPrimaryHighlight: true,
          ),
          ProFeatureHighlight(
            icon: Icons.history_rounded,
            title: 'Peace-of-Mind Backups',
            subtitle:
                'Keep semesters, journals, and studio diagrams protected.',
          ),
          ProFeatureHighlight(
            icon: Icons.all_inclusive_rounded,
            title: 'Unlimited Notebooks & Paper',
            subtitle: 'Create infinite canvases and folders without caps.',
          ),
          ProFeatureHighlight(
            icon: Icons.picture_as_pdf_rounded,
            title: 'Vector & Batch PDF Export',
            subtitle: 'Share sharp handwritten pages cleanly in one tap.',
          ),
        ],
      ),
      PaywallTriggerContext.vectorBatchExport => const PaywallContext(
        trigger: PaywallTriggerContext.vectorBatchExport,
        headline: 'Export Razor-Sharp Vector Diagrams',
        subheadline:
            'Deliver crisp SVG schematics, clean high-DPI prints, and complete notebook PDFs in a single calm tap.',
        lockedFeatureName: 'Vector & Batch Export',
        lockedFeatureIcon: Icons.ios_share_rounded,
        showcaseTagline: 'Clean vector quality crafted for reports and decks.',
        highlights: [
          ProFeatureHighlight(
            icon: Icons.ios_share_rounded,
            title: 'Scalable Vector SVG & HD PDF',
            subtitle:
                'Zero pixelation in lab reports, papers, and slide decks.',
            isPrimaryHighlight: true,
          ),
          ProFeatureHighlight(
            icon: Icons.library_books_rounded,
            title: 'One-Tap Batch Export',
            subtitle: 'Bundle entire project folders into clean deliverables.',
          ),
          ProFeatureHighlight(
            icon: Icons.straighten_rounded,
            title: 'Precision Drafting Suite',
            subtitle: 'Ruler, protractor, and natural Apple Pencil shape snap.',
          ),
          ProFeatureHighlight(
            icon: Icons.lock_outline_rounded,
            title: 'Private & Ad-Free Studio',
            subtitle:
                'Your documents stay completely yours — offline or synced.',
          ),
        ],
      ),
      PaywallTriggerContext.precisionDrafting => const PaywallContext(
        trigger: PaywallTriggerContext.precisionDrafting,
        headline: 'Sketch with Quiet Precision',
        subheadline:
            'Glide smoothly with magnetic rulers, angle-locked protractors, unlimited layers, and tactile Apple Pencil tools.',
        lockedFeatureName: 'Precision Drafting Tools',
        lockedFeatureIcon: Icons.architecture_rounded,
        showcaseTagline: 'Natural Pencil control with crisp geometric polish.',
        highlights: [
          ProFeatureHighlight(
            icon: Icons.architecture_rounded,
            title: 'Magnetic Ruler & Protractor',
            subtitle: 'Snap to 15° increments and measure exact proportions.',
            isPrimaryHighlight: true,
          ),
          ProFeatureHighlight(
            icon: Icons.layers_rounded,
            title: 'Unlimited Canvas Layers',
            subtitle:
                'Keep sketches, callouts, and ink effortlessly organized.',
          ),
          ProFeatureHighlight(
            icon: Icons.grid_4x4_rounded,
            title: 'Full Studio Paper Library',
            subtitle: 'Isometric, dot, blueprint, and calm technical papers.',
          ),
          ProFeatureHighlight(
            icon: Icons.picture_as_pdf_rounded,
            title: 'Vector SVG & Batch Export',
            subtitle: 'Share clean diagrams ready for docs and presentations.',
          ),
        ],
      ),
      PaywallTriggerContext.unlimitedNotebooks => const PaywallContext(
        trigger: PaywallTriggerContext.unlimitedNotebooks,
        headline: 'Write and Think Without Limits',
        subheadline:
            'Organize every course, journal, and project with infinite paper canvases, unlimited folders, and zero distractions.',
        lockedFeatureName: 'Unlimited Notebooks',
        lockedFeatureIcon: Icons.book_rounded,
        showcaseTagline: 'Boundless room for every idea, sketch, and class.',
        highlights: [
          ProFeatureHighlight(
            icon: Icons.all_inclusive_rounded,
            title: 'Unlimited Notebooks & Infinite Paper',
            subtitle:
                'No caps on pages, boundless canvases, or nested folders.',
            isPrimaryHighlight: true,
          ),
          ProFeatureHighlight(
            icon: Icons.grid_4x4_rounded,
            title: 'Pro Paper & Study Templates',
            subtitle:
                'Switch effortlessly between Cornell, dot, and grid paper.',
          ),
          ProFeatureHighlight(
            icon: Icons.cloud_sync_rounded,
            title: 'Private Encrypted Sync',
            subtitle: 'Pick up right where you left off across your devices.',
          ),
          ProFeatureHighlight(
            icon: Icons.ios_share_rounded,
            title: 'Vector & Batch PDF Export',
            subtitle: 'Turn full notebooks into sharp, shareable documents.',
          ),
        ],
      ),
      PaywallTriggerContext.onboardingTrial => const PaywallContext(
        trigger: PaywallTriggerContext.onboardingTrial,
        headline: 'A Calmer Studio for Your Best Thinking',
        subheadline:
            'Explore every Pro paper, Apple Pencil drafting tool, and crisp export free for 7 days — private, ad-free, and cancelable anytime.',
        lockedFeatureName: 'Opennote Pro',
        lockedFeatureIcon: Icons.workspace_premium_rounded,
        showcaseTagline: 'Crafted for peaceful focus and natural handwriting.',
        highlights: [
          ProFeatureHighlight(
            icon: Icons.all_inclusive_rounded,
            title: 'Unlimited Notebooks & Infinite Paper',
            subtitle:
                'Room for every lecture, visual map, and quiet brainstorm.',
            isPrimaryHighlight: true,
          ),
          ProFeatureHighlight(
            icon: Icons.architecture_rounded,
            title: 'Effortless Apple Pencil & Drafting',
            subtitle: 'Magnetic ruler, unlimited layers, and crisp shape snap.',
          ),
          ProFeatureHighlight(
            icon: Icons.ios_share_rounded,
            title: 'Razor-Sharp Vector & PDF Studio',
            subtitle: 'Export crisp SVGs and multi-page PDFs without limits.',
          ),
          ProFeatureHighlight(
            icon: Icons.lock_outline_rounded,
            title: 'Private, Encrypted & Ad-Free',
            subtitle: 'Offline-first peace of mind with zero tracking.',
          ),
        ],
      ),
      PaywallTriggerContext.generalUpgrade => const PaywallContext(
        trigger: PaywallTriggerContext.generalUpgrade,
        headline: 'Unlock Your Full Opennote Studio',
        subheadline:
            'A calm, private space for effortless Apple Pencil writing, infinite canvases, and crisp studio exports.',
        lockedFeatureName: 'Opennote Pro',
        lockedFeatureIcon: Icons.workspace_premium_rounded,
        showcaseTagline:
            'Everything you need to think, write, and create calmly.',
        highlights: [
          ProFeatureHighlight(
            icon: Icons.architecture_rounded,
            title: 'Effortless Drafting & Studio Papers',
            subtitle:
                'Magnetic ruler, unlimited layers, isometric & Cornell grids.',
            isPrimaryHighlight: true,
          ),
          ProFeatureHighlight(
            icon: Icons.all_inclusive_rounded,
            title: 'Unlimited Notebooks & Infinite Paper',
            subtitle: 'Give every subject and sketch room to grow freely.',
          ),
          ProFeatureHighlight(
            icon: Icons.ios_share_rounded,
            title: 'Vector SVG & PDF Studio Export',
            subtitle: 'Share sharp, publication-ready notes in one tap.',
          ),
          ProFeatureHighlight(
            icon: Icons.lock_outline_rounded,
            title: 'Private Encrypted Sync · Ad-Free',
            subtitle: 'Your notes stay yours across every Apple device.',
          ),
        ],
      ),
    };
  }
}

/// Default Opennote Pro plan catalog used when store pricing is not yet loaded.
abstract final class OpennotePaywallDefaults {
  /// Anchored recommended Annual plan with 7-day free trial.
  static const defaultAnnualPlan = PaywallPlanViewModel(
    id: 'opennote_pro_annual',
    title: 'Annual',
    billingPeriod: PaywallBillingPeriod.annual,
    priceDisplay: r'$9.99/yr',
    equivalentMonthlyDisplay: r'$0.83/mo',
    badgeText: 'Best Value · Save 50%',
    savingsPill: 'Save 50%',
    freeTrialDays: 7,
    billingFootnote: r'7 days free, then $9.99/yr ($0.83/mo) · Cancel anytime',
    isRecommended: true,
  );

  /// Flexible Monthly subscription plan.
  static const defaultMonthlyPlan = PaywallPlanViewModel(
    id: 'opennote_pro_monthly',
    title: 'Monthly',
    billingPeriod: PaywallBillingPeriod.monthly,
    priceDisplay: r'$1.69/mo',
    equivalentMonthlyDisplay: 'Billed monthly',
    billingFootnote: r'Billed monthly at $1.69/mo · Cancel anytime',
  );

  /// One-time Lifetime IAP unlock.
  static const defaultLifetimePlan = PaywallPlanViewModel(
    id: 'opennote_pro_lifetime',
    title: 'Lifetime',
    billingPeriod: PaywallBillingPeriod.lifetime,
    priceDisplay: r'$23.99',
    equivalentMonthlyDisplay: 'One-time',
    badgeText: 'Pay Once · Forever',
    billingFootnote: r'One-time purchase ($23.99) · Yours forever',
  );

  /// Ordered default plans with Annual pre-selected as the anchor.
  static const defaultPlans = <PaywallPlanViewModel>[
    defaultAnnualPlan,
    defaultMonthlyPlan,
    defaultLifetimePlan,
  ];
}
