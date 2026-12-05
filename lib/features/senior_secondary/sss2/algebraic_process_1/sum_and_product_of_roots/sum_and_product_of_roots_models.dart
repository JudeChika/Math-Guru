/// Data models for SS2 Chapter 3: Algebraic Processes (1) — Quadratic Equations,
/// Subtopic 5: Sum and Product of Roots.
/// Covers Section 3.5, the derivation of x² − (α + β)x + αβ = 0, Worked
/// Examples 10 & 11, all questions in Exercise 3f (including rearrangement of
/// a(a − 1) = 5 and x + 1/x = 3), forming equations from roots α & β, and
/// WAEC symmetric functions of roots with zero skipped steps.

/// Represents a single zero-skipped-step pedagogical card in the Sum & Product
/// of Roots module. Every element in [mathLinesLaTeX] is rendered on its own
/// dedicated vertical line via `Math.tex` and included in full inside Section 3
/// (Exam-Ready Solution Protocol).
class SumProductRootsStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 / theorem / rule recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const SumProductRootsStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// Visual board rendering family for the Sum & Product of Roots CustomPainter Canvas.
enum SumProductVisualKind {
  equationToVietaBridgeBoard, // Mode 0 & Mode 4: Equation ax² + bx + c = 0 → Divide by a → Vieta Map α + β & αβ
  vietaToEquationBuilderBoard, // Mode 1 & Mode 2: Sum & Product (or α, β) → x² − (α+β)x + αβ = 0 → Clear Denominators
  symmetricIdentitiesBoard, // Mode 3: Base α + β & αβ feeding α² + β², 1/α + 1/β, (α − β)², and α/β + β/α cards
}

/// Complete scene specification for the Pan & Zoom CustomPainter Board.
class SumProductCanvasData {
  final int totalSteps;
  final SumProductVisualKind visualKind;

  final String variableSymbol;
  final String standardEqPlain; // e.g. "5x² − 4x − 9 = 0"
  final String monicEqPlain; // e.g. "x² − (4/5)x − 9/5 = 0"
  final String sumPlain; // e.g. "4/5"
  final String productPlain; // e.g. "-9/5"
  final String rootAlphaPlain; // Optional given α
  final String rootBetaPlain; // Optional given β
  final String lcmMultiplierPlain; // e.g. "× 10" or "× 2"

  // Optional symmetric identity values for Mode 3
  final String sumSquaresPlain; // α² + β²
  final String sumReciprocalsPlain; // 1/α + 1/β
  final String diffSquaredPlain; // (α − β)²
  final String ratioSumPlain; // α/β + β/α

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

  const SumProductCanvasData({
    this.totalSteps = 1,
    this.visualKind = SumProductVisualKind.equationToVietaBridgeBoard,
    this.variableSymbol = 'x',
    this.standardEqPlain = '',
    this.monicEqPlain = '',
    this.sumPlain = '',
    this.productPlain = '',
    this.rootAlphaPlain = '',
    this.rootBetaPlain = '',
    this.lcmMultiplierPlain = '',
    this.sumSquaresPlain = '',
    this.sumReciprocalsPlain = '',
    this.diffSquaredPlain = '',
    this.ratioSumPlain = '',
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

/// Pre-configured SS2 & WAEC preset for Sum & Product of Roots.
///
/// [toolMode] mapping:
/// - `0`: Equation → Find Sum (α + β) & Product (αβ)
///   * `subOption = 0`: Standard coefficients (`p1 = a`, `p2 = b`, `p3 = c`)
///   * `subOption = 1`: Rearrange Equation LHS = RHS (`p1 = LHS`, `p2 = RHS`, supports `2x^2 + 9x = 6`, `a(a - 1) = 5`, `x + 1/x = 3`)
/// - `1`: Given Sum & Product → Form Equation `ax² + bx + c = 0` (`p1 = α + β`, `p2 = αβ`)
/// - `2`: Given Roots α & β → Form Equation `ax² + bx + c = 0` (`p1 = α`, `p2 = β`)
/// - `3`: Symmetric Functions of Roots (WAEC Extension: `p1 = a`, `p2 = b`, `p3 = c`)
/// - `4`: Concept Guide & Derivation of `x² − (α + β)x + αβ = 0`
class SumProductRootsPreset {
  final String chipLabel;
  final int toolMode;
  final int subOption;
  final String varName;
  final String p1;
  final String p2;
  final String p3;

  const SumProductRootsPreset({
    required this.chipLabel,
    required this.toolMode,
    this.subOption = 0,
    this.varName = 'x',
    this.p1 = '',
    this.p2 = '',
    this.p3 = '',
  });
}

/// Complete evaluated result for Sum & Product of Roots.
class SumProductRootsResult {
  final int toolMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final List<String> givenSummaryItems;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<SumProductRootsStep> steps;
  final SumProductCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const SumProductRootsResult({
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

  factory SumProductRootsResult.error({
    required int toolMode,
    required String message,
  }) {
    return SumProductRootsResult(
      toolMode: toolMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const SumProductCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}