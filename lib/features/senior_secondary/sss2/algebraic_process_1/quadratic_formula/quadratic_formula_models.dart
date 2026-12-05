/// Data models for SS2 Chapter 3: Algebraic Processes (1) — Quadratic Equations,
/// Subtopic 4: The Quadratic Formula.
/// Covers Section 3.4, the complete derivation of x = (-b ± √(b² - 4ac)) / 2a,
/// Worked Example 9, and all 20 problem families in Exercise 3e (including
/// discriminant analysis, exact surd simplification, decimal rounding, and
/// automatic factorisation cross-checks for rational roots) with zero skipped steps.

/// Represents a single zero-skipped-step pedagogical card in the Quadratic
/// Formula module. Every element in [mathLinesLaTeX] is rendered on its own
/// dedicated vertical line via `Math.tex` and included in full inside Section 3
/// (Exam-Ready Solution Protocol).
class QuadraticFormulaStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 / theorem / rule recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const QuadraticFormulaStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// Visual board rendering family for the Quadratic Formula CustomPainter Canvas.
enum QuadraticFormulaVisualKind {
  discriminantAndParabolaBoard, // Modes 0, 1, 2: Left = Discriminant Δ = b² - 4ac & Formula Anatomy, Right = Parabola y = ax² + bx + c with vertex & roots
  derivationBlueprintBoard, // Mode 3: Visual 6-stage derivation flow from ax² + bx + c = 0 to x = (-b ± √(b² - 4ac)) / 2a
}

/// Nature of the roots determined by the discriminant Δ = b² - 4ac.
enum DiscriminantNature {
  twoDistinctRational, // Δ > 0 and perfect square (factorisable!)
  twoDistinctIrrational, // Δ > 0 and non-square (surd roots)
  oneRepeatedReal, // Δ = 0 (parabola touches x-axis at vertex)
  noRealRoots, // Δ < 0 (parabola never crosses x-axis)
}

/// Complete scene specification for the Pan & Zoom CustomPainter Board.
class QuadraticFormulaCanvasData {
  final int totalSteps;
  final QuadraticFormulaVisualKind visualKind;
  final DiscriminantNature nature;

  final String variableSymbol;
  final double coeffA;
  final double coeffB;
  final double coeffC;
  final double discriminant;
  final double vertexX;
  final double vertexY;

  final bool hasRealRoots;
  final double root1Value;
  final double root2Value;
  final String root1Label;
  final String root2Label;

  // Formula anatomy display labels for the Left Dashboard Panel
  final String coeffSummaryText; // e.g. "a = 3,  b = −5,  c = −7"
  final String discFormulaText; // e.g. "Δ = (−5)² − 4(3)(−7) = 25 + 84 = 109"
  final String natureBadgeText; // e.g. "Δ > 0 (Non-Square) → 2 Irrational Roots"
  final String vertexLabelText; // e.g. "Vertex: (0.83, −9.08)"

  /// Step indices when specific layers glow deep orange during playback.
  final List<int> coeffHighlightSteps;
  final List<int> discriminantHighlightSteps;
  final List<int> rootEvalHighlightSteps;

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

  const QuadraticFormulaCanvasData({
    this.totalSteps = 1,
    this.visualKind = QuadraticFormulaVisualKind.discriminantAndParabolaBoard,
    this.nature = DiscriminantNature.twoDistinctIrrational,
    this.variableSymbol = 'x',
    this.coeffA = 1.0,
    this.coeffB = 0.0,
    this.coeffC = 0.0,
    this.discriminant = 0.0,
    this.vertexX = 0.0,
    this.vertexY = 0.0,
    this.hasRealRoots = true,
    this.root1Value = 0.0,
    this.root2Value = 0.0,
    this.root1Label = '0',
    this.root2Label = '0',
    this.coeffSummaryText = '',
    this.discFormulaText = '',
    this.natureBadgeText = '',
    this.vertexLabelText = '',
    this.coeffHighlightSteps = const [],
    this.discriminantHighlightSteps = const [],
    this.rootEvalHighlightSteps = const [],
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

/// Pre-configured SS2 & WAEC preset for The Quadratic Formula.
///
/// [toolMode] mapping:
/// - `0`: Standard Quadratic Formula `ax² + bx + c = 0` (`p1 = a`, `p2 = b`, `p3 = c`)
/// - `1`: Rearrange & Apply Formula `LHS = RHS` (`p1 = LHS expr`, `p2 = RHS expr`)
/// - `2`: Discriminant Δ = b² − 4ac & Nature of Roots Analyzer (`p1 = a`, `p2 = b`, `p3 = c`)
/// - `3`: Step-by-Step Derivation of the Quadratic Formula from `ax² + bx + c = 0` (p. 38)
class QuadraticFormulaPreset {
  final String chipLabel;
  final int toolMode;
  final int roundingOption; // 0 = 2 d.p. (default), 1 = 1 d.p., 2 = 3 s.f.
  final String varName;
  final String p1;
  final String p2;
  final String p3;

  const QuadraticFormulaPreset({
    required this.chipLabel,
    required this.toolMode,
    this.roundingOption = 0,
    this.varName = 'x',
    this.p1 = '',
    this.p2 = '',
    this.p3 = '',
  });
}

/// Complete evaluated result for The Quadratic Formula.
class QuadraticFormulaResult {
  final int toolMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final List<String> givenSummaryItems;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<QuadraticFormulaStep> steps;
  final QuadraticFormulaCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const QuadraticFormulaResult({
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

  factory QuadraticFormulaResult.error({
    required int toolMode,
    required String message,
  }) {
    return QuadraticFormulaResult(
      toolMode: toolMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const QuadraticFormulaCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}