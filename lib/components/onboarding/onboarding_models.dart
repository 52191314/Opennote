/// 🤖 Generated wholely or partially with Gemini 4 Neon (Medium); Google Antigravity
/// 🤖 Modified with Claude Opus 5.5; Google Antigravity
/// 🤖 Modified with Gemini 4 Neon (High); Google Antigravity
library;

import 'package:flutter/material.dart';
import 'package:saber/data/monetization/subscription_plan.dart';
import 'package:saber/i18n/strings.g.dart';

/// Canonical subscription product identifiers offered during onboarding.
abstract final class OnboardingPlanSku {
  /// Annual Opennote Pro subscription with a 7-day free trial.
  static const annual = 'opennote_pro_annual';

  /// Monthly Opennote Pro subscription.
  static const monthly = 'opennote_pro_monthly';
}

/// Live or fallback subscription pricing shown on the onboarding trial step.
///
/// Build it from the store-hydrated catalog with [OnboardingTrialPricing.fromCatalog]
/// so StoreKit / Play Billing localized prices appear automatically.
@immutable
class OnboardingTrialPricing {
  /// Creates an immutable pricing snapshot.
  const OnboardingTrialPricing({
    required this.annualPrice,
    required this.monthlyPrice,
    this.annualMonthlyEquivalent,
    this.trialDays = 7,
    this.annualSavingsPercent = 0,
  });

  /// Builds pricing from [catalog], falling back to
  /// [OpennoteSubscriptionCatalog] defaults for any missing plan.
  factory OnboardingTrialPricing.fromCatalog(
    Iterable<SubscriptionPlan> catalog,
  ) {
    final annual =
        _planFor(catalog, OpennoteSubscriptionCatalog.annualSkuId) ??
        OpennoteSubscriptionCatalog.proAnnual;
    final monthly =
        _planFor(catalog, OpennoteSubscriptionCatalog.monthlySkuId) ??
        OpennoteSubscriptionCatalog.proMonthly;
    return OnboardingTrialPricing(
      annualPrice: annual.formattedPrice,
      monthlyPrice: monthly.formattedPrice,
      annualMonthlyEquivalent: annual.formattedMonthlyEquivalent,
      trialDays: annual.trialDays,
      annualSavingsPercent: annual.savingsPercentAgainst(monthly),
    );
  }

  /// Pricing derived from the bundled default catalog, used when offline.
  static final fallback = OnboardingTrialPricing.fromCatalog(
    OpennoteSubscriptionCatalog.standardPlans,
  );

  /// Localized annual price without cadence (e.g. "$9.99").
  final String annualPrice;

  /// Localized monthly price without cadence (e.g. "$1.69").
  final String monthlyPrice;

  /// Subordinate monthly equivalent of the annual plan (e.g. "$0.83/mo").
  final String? annualMonthlyEquivalent;

  /// Length of the annual plan's introductory free trial in days.
  final int trialDays;

  /// Honest savings of the annual plan versus paying monthly for a year.
  final int annualSavingsPercent;

  /// Whether the annual plan includes a free trial.
  bool get hasTrial => trialDays > 0;

  /// Trial day on which the friendly renewal reminder is sent.
  int get reminderDay => trialDays > 2 ? trialDays - 2 : 1;

  /// Annual price with its full billing cycle (e.g. "$9.99/year").
  String get annualBillingLabel => '$annualPrice/year';

  /// Monthly price with its full billing cycle (e.g. "$1.69/month").
  String get monthlyBillingLabel => '$monthlyPrice/month';

  /// Price label including billing cycle for [sku].
  String billingLabelFor(String sku) => sku == OnboardingPlanSku.monthly
      ? monthlyBillingLabel
      : annualBillingLabel;

  /// Whether [sku] starts with a free trial.
  bool hasTrialFor(String sku) => sku == OnboardingPlanSku.annual && hasTrial;

  /// Plain-language auto-renewal disclosure shown directly above the CTA.
  String disclosureFor(String sku) {
    const renewal = 'Auto-renews until canceled.';
    if (hasTrialFor(sku)) {
      return 'Free for $trialDays days, then $annualBillingLabel. $renewal';
    }
    return '${billingLabelFor(sku)}, billed today. $renewal';
  }

  static SubscriptionPlan? _planFor(
    Iterable<SubscriptionPlan> catalog,
    String skuId,
  ) {
    for (final plan in catalog) {
      if (OpennoteSubscriptionCatalog.canonicalizeSkuId(plan.skuId) == skuId) {
        return plan;
      }
    }
    return null;
  }

  @override
  bool operator ==(Object other) =>
      other is OnboardingTrialPricing &&
      other.annualPrice == annualPrice &&
      other.monthlyPrice == monthlyPrice &&
      other.annualMonthlyEquivalent == annualMonthlyEquivalent &&
      other.trialDays == trialDays &&
      other.annualSavingsPercent == annualSavingsPercent;

  @override
  int get hashCode => Object.hash(
    annualPrice,
    monthlyPrice,
    annualMonthlyEquivalent,
    trialDays,
    annualSavingsPercent,
  );
}

/// A single capability highlight previewed on the superpowers step.
@immutable
class OnboardingSuperpower {
  /// Creates an immutable superpower highlight.
  const OnboardingSuperpower({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.badge,
  });

  static const _pencilFlowTitle = 'Pencil Flow';
  static const _pencilFlowSubtitle =
      'Ink follows every flick of your wrist, as smooth as pen on paper.';
  static const _infiniteCanvasTitle = 'Infinite Canvas';
  static const _infiniteCanvasSubtitle =
      'Keep going in any direction. Your ideas never hit the edge.';
  static const _studyTapeTitle = 'Study Tape';
  static const _studyTapeSubtitle =
      'Cover key ideas, then tap to reveal. Learning that sticks.';
  static const _smartShapesTitle = 'Smart Shapes';
  static const _smartShapesSubtitle =
      'Sketch a rough circle or arrow and watch it settle neatly.';
  static const _privateSyncTitle = 'Private Sync';
  static const _privateSyncSubtitle =
      'Notebooks follow you across devices, end-to-end encrypted.';

  /// Pencil flow: natural, pressure-sensitive ink.
  static const pencilFlow = OnboardingSuperpower(
    icon: Icons.edit_rounded,
    title: _pencilFlowTitle,
    subtitle: _pencilFlowSubtitle,
    badge: 'Effortless',
  );

  /// Infinite canvas: room to keep going in any direction.
  static const infiniteCanvas = OnboardingSuperpower(
    icon: Icons.all_inclusive_rounded,
    title: _infiniteCanvasTitle,
    subtitle: _infiniteCanvasSubtitle,
    badge: 'Room to breathe',
  );

  /// Study tape: cover and reveal for active recall.
  static const studyTape = OnboardingSuperpower(
    icon: Icons.visibility_off_rounded,
    title: _studyTapeTitle,
    subtitle: _studyTapeSubtitle,
    badge: 'Calm recall',
  );

  /// Smart shapes: rough sketches settle into clean geometry.
  static const smartShapes = OnboardingSuperpower(
    icon: Icons.category_rounded,
    title: _smartShapesTitle,
    subtitle: _smartShapesSubtitle,
    badge: 'Instantly neat',
  );

  /// Private sync: encrypted notebooks across devices.
  static const privateSync = OnboardingSuperpower(
    icon: Icons.lock_rounded,
    title: _privateSyncTitle,
    subtitle: _privateSyncSubtitle,
    badge: 'Yours alone',
  );

  /// Icon representing the capability.
  final IconData icon;

  /// Short capability headline.
  final String title;

  /// One sentence describing how the capability feels.
  final String subtitle;

  /// A short feeling word summarizing the benefit.
  final String badge;
}

/// Primary note-taking style selected by the user during onboarding.
///
/// Only [featured] personas are offered as cards. [pdfAnnotation] and
/// [visualBrainstorming] remain for previously stored preferences and map to
/// a featured [family].
enum OnboardingPersona {
  /// Sketches, diagrams, plans and precision drafting.
  engineeringDiagrams(
    icon: Icons.architecture_rounded,
    recommendedPaperTemplate: 'Blueprint Grid',
    recommendedTemplateId: 'grid',
    accentPitch:
        'A quiet grid and endless room, so plans and sketches can grow freely.',
    starterNotebookTitle: 'Sketches & Plans',
    trialHeadline: 'Every drafting tool and unlimited canvases, ready for you.',
    trialBenefits: [
      'Drafting ruler, protractor & smart shapes',
      'Unlimited infinite canvases',
      'Crisp PDF & SVG exports',
    ],
  ),

  /// Lectures, research papers and exam preparation.
  universityNotes(
    icon: Icons.school_rounded,
    recommendedPaperTemplate: 'Cornell Notes',
    recommendedTemplateId: 'cornell',
    accentPitch:
        'Structured paper and gentle recall tools that help ideas truly stick.',
    starterNotebookTitle: 'Semester Lecture Notes',
    trialHeadline: 'Study Tape, every template and unlimited notebooks.',
    trialBenefits: [
      'Study Tape for tap-to-reveal recall',
      'Cornell, lined and math grid templates',
      'Unlimited notebooks for every course',
    ],
  ),

  /// Reading and marking up PDFs (legacy, grouped with [universityNotes]).
  pdfAnnotation(
    icon: Icons.picture_as_pdf_rounded,
    recommendedPaperTemplate: 'Infinite-Margin PDF Sheet',
    recommendedTemplateId: 'blank',
    accentPitch:
        'Read comfortably and annotate dense documents without cramped margins.',
    starterNotebookTitle: 'Annotated Research Papers',
    trialHeadline: 'Annotate unlimited PDFs with comfortable dark reading.',
    trialBenefits: [
      'PDF dark mode that keeps ink crisp',
      'Infinite margins for deep commentary',
      'Lossless PDF export',
    ],
  ),

  /// Freeform mindmaps (legacy, grouped with [engineeringDiagrams]).
  visualBrainstorming(
    icon: Icons.hub_rounded,
    recommendedPaperTemplate: 'Infinite Dot Canvas',
    recommendedTemplateId: 'dots',
    accentPitch: 'Think spatially across an unbounded dot canvas.',
    starterNotebookTitle: 'Visual Mindmap & Ideas',
    trialHeadline: 'Infinite canvases, reusable elements and pro exports.',
    trialBenefits: [
      'Unbounded dot canvas for mindmaps',
      'Reusable element tray',
      'Circle-to-select lasso',
    ],
  ),

  /// Daily journaling, meetings and work planning.
  dailyJournal(
    icon: Icons.wb_sunny_rounded,
    recommendedPaperTemplate: 'Classic Lined Paper',
    recommendedTemplateId: 'lined',
    accentPitch:
        'Soft lined paper for meetings, plans and reflections, all in one calm place.',
    starterNotebookTitle: 'My Daily Journal',
    trialHeadline: 'Unlimited journals, private sync and every paper style.',
    trialBenefits: [
      'Unlimited notebooks and journals',
      'End-to-end encrypted sync',
      'Every paper style and template',
    ],
  );

  const OnboardingPersona({
    required this.icon,
    required this.recommendedPaperTemplate,
    required this.recommendedTemplateId,
    required this.accentPitch,
    required this.starterNotebookTitle,
    required this.trialHeadline,
    required this.trialBenefits,
  });

  /// The three calm choices offered on the personalize step.
  static const featured = [universityNotes, engineeringDiagrams, dailyJournal];

  /// Icon representing this workflow.
  final IconData icon;

  /// Human-readable name of the recommended starter paper template.
  final String recommendedPaperTemplate;

  /// Internal template identifier aligned with Opennote paper patterns.
  final String recommendedTemplateId;

  /// Warm, persona-tailored line shown on the superpowers step.
  final String accentPitch;

  /// Suggested title for the user's starter notebook.
  final String starterNotebookTitle;

  /// Short persona-tailored line displayed on the trial step.
  final String trialHeadline;

  /// Persona-specific Pro benefits.
  final List<String> trialBenefits;

  /// The [featured] persona card this persona belongs to.
  OnboardingPersona get family => switch (this) {
    OnboardingPersona.pdfAnnotation => OnboardingPersona.universityNotes,
    OnboardingPersona.visualBrainstorming =>
      OnboardingPersona.engineeringDiagrams,
    _ => this,
  };

  /// Display title of the persona.
  String get title => switch (this) {
    OnboardingPersona.engineeringDiagrams => 'Creative & Architect',
    OnboardingPersona.universityNotes => 'Student & Researcher',
    OnboardingPersona.dailyJournal => 'Daily Journal & Work',
    OnboardingPersona.pdfAnnotation => t.onboarding.flow.personas.pdfTitle,
    OnboardingPersona.visualBrainstorming =>
      t.onboarding.flow.personas.brainstormTitle,
  };

  /// Short description shown on the persona card.
  String get subtitle => switch (this) {
    OnboardingPersona.engineeringDiagrams =>
      'Sketches, diagrams and plans with room to think.',
    OnboardingPersona.universityNotes =>
      'Lectures, papers and exam prep, beautifully organized.',
    OnboardingPersona.dailyJournal =>
      'Meetings, plans and reflections in one calm place.',
    OnboardingPersona.pdfAnnotation => t.onboarding.flow.personas.pdfSubtitle,
    OnboardingPersona.visualBrainstorming =>
      t.onboarding.flow.personas.brainstormSubtitle,
  };

  /// All five studio superpowers, ordered so the most relevant comes first.
  List<OnboardingSuperpower> get superpowers => switch (family) {
    OnboardingPersona.universityNotes => const [
      OnboardingSuperpower.studyTape,
      OnboardingSuperpower.pencilFlow,
      OnboardingSuperpower.infiniteCanvas,
      OnboardingSuperpower.smartShapes,
      OnboardingSuperpower.privateSync,
    ],
    OnboardingPersona.engineeringDiagrams => const [
      OnboardingSuperpower.infiniteCanvas,
      OnboardingSuperpower.smartShapes,
      OnboardingSuperpower.pencilFlow,
      OnboardingSuperpower.studyTape,
      OnboardingSuperpower.privateSync,
    ],
    _ => const [
      OnboardingSuperpower.pencilFlow,
      OnboardingSuperpower.privateSync,
      OnboardingSuperpower.infiniteCanvas,
      OnboardingSuperpower.smartShapes,
      OnboardingSuperpower.studyTape,
    ],
  };
}

/// Outcome returned when [OpennoteOnboardingFlow] completes or is dismissed.
@immutable
class OnboardingCompletionResult {
  /// Creates a completion result describing the user's onboarding choices.
  const OnboardingCompletionResult({
    required this.persona,
    required this.startedTrial,
    this.selectedPlanSku,
    this.skipped = false,
    this.restoredPurchases = false,
  });

  /// The workflow persona chosen by the user.
  final OnboardingPersona persona;

  /// Whether the user initiated the Pro free trial or subscription.
  final bool startedTrial;

  /// Product SKU selected if [startedTrial] is true, otherwise null.
  final String? selectedPlanSku;

  /// Whether the user exited onboarding early via the Skip control.
  final bool skipped;

  /// Whether the user triggered Restore Purchases and restored an entitlement.
  final bool restoredPurchases;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OnboardingCompletionResult &&
        other.persona == persona &&
        other.startedTrial == startedTrial &&
        other.selectedPlanSku == selectedPlanSku &&
        other.skipped == skipped &&
        other.restoredPurchases == restoredPurchases;
  }

  @override
  int get hashCode => Object.hash(
    persona,
    startedTrial,
    selectedPlanSku,
    skipped,
    restoredPurchases,
  );

  @override
  String toString() =>
      'OnboardingCompletionResult(persona: $persona, '
      'startedTrial: $startedTrial, selectedPlanSku: $selectedPlanSku, '
      'skipped: $skipped, restoredPurchases: $restoredPurchases)';
}
