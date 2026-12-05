/// Data models for SS2 Chapter 5: Trigonometry (1) — The Sine Rule,
/// Subtopic 1: Trigonometric Ratios (0° to 360°).
/// Covers Section 5.1, Figs. 5.1–5.9, Worked Examples 1 & 2, all problem
/// families in Exercise 5a (acute, obtuse, reflex & negative angles; solving
/// trig equations on 0°–360° and 0°–180°; SOH-CAH-TOA revision; degrees &
/// minutes conversion; and the ACTS/CAST 4-quadrant guide) with zero skipped steps.

/// Represents a single zero-skipped-step pedagogical card in the Trigonometric
/// Ratios module. Every element in [mathLinesLaTeX] is rendered on its own
/// dedicated vertical line via `Math.tex` and included in full inside Section 3
/// (Exam-Ready Solution Protocol).
class TrigRatiosStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 / rule recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const TrigRatiosStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// Visual board rendering family for the Trigonometric Ratios CustomPainter Canvas.
enum TrigRatiosVisualKind {
  unitCircleActsBoard, // Modes 0, 1 & 4: 4-Quadrant Cartesian plane, ACTS labels, rotating ray(s) OP & reference triangle
  rightTriangleSohCahToaBoard, // Mode 2 (Fig. 5.1): Right-angled △OMP with Opposite |MP|, Adjacent |OM|, Hypotenuse |OP|
  dmsConversionFlowBoard, // Mode 3: Degrees & Minutes (D°M' ↔ D.d°) step-by-step conversion diagram
}

/// Complete scene specification for the Pan & Zoom CustomPainter Board.
class TrigRatiosCanvasData {
  final int totalSteps;
  final TrigRatiosVisualKind visualKind;

  // Unit-Circle & ACTS Quadrant Board fields (Modes 0, 1 & 4)
  final List<double> rayAnglesDeg; // Normalized terminal ray angle(s) in [0, 360)
  final List<int> activeQuadrants; // 1, 2, 3, 4
  final double originalAngleDeg; // Raw angle (may be negative like -219°)
  final double referenceAngleDeg; // Acute angle α with x-axis (0° to 90°)
  final bool showNegativeRotationArc;
  final String ratioName; // "sin", "cos", or "tan"
  final String signBadgeText; // e.g. "Q2: sin is POSITIVE (+)"
  final String raySummaryText; // e.g. "θ = 127°  →  Ref. α = 53°  →  cos 127° = −0.6018"

  // Right-Angled Triangle SOH-CAH-TOA fields (Mode 2 — Fig. 5.1)
  final double oppLen;
  final double adjLen;
  final double hypLen;
  final String oppLabel;
  final String adjLabel;
  final String hypLabel;
  final String acuteThetaLabel;

  // Degrees & Minutes Conversion fields (Mode 3)
  final String dmsInputPlain;
  final String dmsMidStepPlain;
  final String dmsOutputPlain;

  /// Step indices when specific layers glow deep orange during playback.
  final List<int> stage1HighlightSteps;
  final List<int> stage2HighlightSteps;
  final List<int> stage3HighlightSteps;

  // Top & Bottom LaTeX banners and 3 summary cards inside the visualizer board
  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const TrigRatiosCanvasData({
    this.totalSteps = 1,
    this.visualKind = TrigRatiosVisualKind.unitCircleActsBoard,
    this.rayAnglesDeg = const [45.0],
    this.activeQuadrants = const [1],
    this.originalAngleDeg = 45.0,
    this.referenceAngleDeg = 45.0,
    this.showNegativeRotationArc = false,
    this.ratioName = 'sin',
    this.signBadgeText = '',
    this.raySummaryText = '',
    this.oppLen = 3.0,
    this.adjLen = 4.0,
    this.hypLen = 5.0,
    this.oppLabel = '',
    this.adjLabel = '',
    this.hypLabel = '',
    this.acuteThetaLabel = '',
    this.dmsInputPlain = '',
    this.dmsMidStepPlain = '',
    this.dmsOutputPlain = '',
    this.stage1HighlightSteps = const [],
    this.stage2HighlightSteps = const [],
    this.stage3HighlightSteps = const [],
    this.headerLaTeX = '',
    this.subHeaderLaTeX = '',
    this.card1Title = '',
    this.card1LaTeX = '',
    this.card2Title = '',
    this.card2LaTeX = '',
    this.card3Title = '',
    this.card3LaTeX = '',
    this.bottomSummaryLaTeX = '',
  });
}

/// Pre-configured SS2 & WAEC preset for Section 5.1: Trigonometric Ratios.
///
/// [toolMode] mapping:
/// - `0`: Find Ratio of Any Angle (`ratioType`: 0=sin, 1=cos, 2=tan; `p1 = angle°` including negative or >360°)
/// - `1`: Solve Trig Equation for θ (`ratioType`: 0=sin, 1=cos, 2=tan; `subOption`: 0=0°–360°, 1=0°–180°; `p1 = ratio value k`)
/// - `2`: Right-Angled Triangle SOH-CAH-TOA (Fig. 5.1 — `subOption`: 0=Opp & Adj, 1=Opp & Hyp, 2=Adj & Hyp; `p1, p2 = sides`)
/// - `3`: Degrees & Minutes Converter (`subOption`: 0=D°M' → Decimal°, 1=Decimal° → D°M'; `p1, p2`)
/// - `4`: ACTS / CAST & Four-Quadrant Concept Guide (Figs. 5.3–5.9 & Summary p. 55)
class TrigRatiosPreset {
  final String chipLabel;
  final int toolMode;
  final int ratioType; // 0 = sin, 1 = cos, 2 = tan
  final int subOption;
  final String p1;
  final String p2;

  const TrigRatiosPreset({
    required this.chipLabel,
    required this.toolMode,
    this.ratioType = 0,
    this.subOption = 0,
    this.p1 = '',
    this.p2 = '',
  });
}

/// Complete evaluated result for Trigonometric Ratios (0° to 360°).
class TrigRatiosResult {
  final int toolMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final List<String> givenSummaryItems;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<TrigRatiosStep> steps;
  final TrigRatiosCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const TrigRatiosResult({
    required this.toolMode,
    this.ruleRecallTitle = '',
    this.ruleRecallBody = '',
    this.givenSummaryItems = const [],
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory TrigRatiosResult.error({
    required int toolMode,
    required String message,
  }) {
    return TrigRatiosResult(
      toolMode: toolMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const TrigRatiosCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}