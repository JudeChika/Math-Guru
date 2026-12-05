/// Data models for SS2 Chapter 3: Algebraic Processes (1) — Quadratic Equations,
/// Subtopic 1: Quadratic Equations (Revision & Factorisation).
/// Covers Section 3.1, Worked Examples 1 & 2, and all 20 problem families in
/// Exercise 3a with zero skipped steps.

/// Represents a single zero-skipped-step pedagogical card in the Quadratic
/// Equations (Revision & Factorisation) module. Every element in
/// [mathLinesLaTeX] is rendered on its own dedicated vertical line via
/// `Math.tex` and included in full inside Section 3 (Exam-Ready Solution Protocol).
class QuadraticRevisionStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 / theorem / rule recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const QuadraticRevisionStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// Visual board rendering family for the Quadratic Revision CustomPainter Canvas.
enum QuadraticRevisionVisualKind {
  factorisationBoxAndParabolaBoard, // Mode 0 & Mode 3: 2x2 AC-Method Area Box + Parabola y = ax² + bx + c root plot
  zeroProductSplitBoard, // Mode 1 & Mode 2: Two-branch zero-product split + number line roots
  commonFactorAndConceptBoard, // Common-factor quadratics (c = 0) & Mode 4 Zero-Product Concept Guide
}

/// Complete scene specification for the Pan & Zoom CustomPainter Board.
class QuadraticRevisionCanvasData {
  final int totalSteps;
  final QuadraticRevisionVisualKind visualKind;

  // Quadratic coefficients a*x^2 + b*x + c = 0 (after standard rearrangement with a > 0)
  final double coeffA;
  final double coeffB;
  final double coeffC;
  final String variableSymbol;

  // Exact root numeric values & clean display labels for the parabola / number line
  final double root1Value;
  final double root2Value;
  final String root1Label;
  final String root2Label;
  final bool isRepeatedRoot;

  // Optional 2x2 AC-Method Area Box labels (top-left, top-right, bottom-left, bottom-right)
  final String boxTopHeader1; // e.g. "2x"
  final String boxTopHeader2; // e.g. "+15"
  final String boxLeftHeader1; // e.g. "x"
  final String boxLeftHeader2; // e.g. "-1"
  final String boxCellTL; // e.g. "2x²"
  final String boxCellTR; // e.g. "+15x"
  final String boxCellBL; // e.g. "-2x"
  final String boxCellBR; // e.g. "-15"

  // Optional zero-product factor labels for Mode 1 / Mode 2
  final String factor1Label; // e.g. "2x + 15 = 0"
  final String factor2Label; // e.g. "x - 1 = 0"

  /// Step indices when specific layers glow deep orange during playback.
  final List<int> rearrangeHighlightSteps;
  final List<int> factorBoxHighlightSteps;
  final List<int> zeroProductHighlightSteps;
  final List<int> rootPlotHighlightSteps;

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

  const QuadraticRevisionCanvasData({
    this.totalSteps = 1,
    this.visualKind =
        QuadraticRevisionVisualKind.factorisationBoxAndParabolaBoard,
    this.coeffA = 1.0,
    this.coeffB = 0.0,
    this.coeffC = 0.0,
    this.variableSymbol = 'x',
    this.root1Value = 0.0,
    this.root2Value = 0.0,
    this.root1Label = '0',
    this.root2Label = '0',
    this.isRepeatedRoot = false,
    this.boxTopHeader1 = '',
    this.boxTopHeader2 = '',
    this.boxLeftHeader1 = '',
    this.boxLeftHeader2 = '',
    this.boxCellTL = '',
    this.boxCellTR = '',
    this.boxCellBL = '',
    this.boxCellBR = '',
    this.factor1Label = '',
    this.factor2Label = '',
    this.rearrangeHighlightSteps = const [],
    this.factorBoxHighlightSteps = const [],
    this.zeroProductHighlightSteps = const [],
    this.rootPlotHighlightSteps = const [],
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

/// Pre-configured SS2 & WAEC preset for Quadratic Equations (Revision & Factorisation).
///
/// [toolMode] mapping:
/// - `0`: Standard Quadratic `ax² + bx + c = 0` (`p1 = a`, `p2 = b`, `p3 = c`, `varName = x/d/p/e/h/...`)
/// - `1`: Already Factorised `(px + q)(rx + s) = 0` (`p1 = p`, `p2 = q`, `p3 = r`, `p4 = s`)
/// - `2`: Repeated Perfect Square `(px + q)² = 0` (`p1 = p`, `p2 = q`)
/// - `3`: Rearrange & Factorise `LHS = RHS` (`p1 = LHS expr`, `p2 = RHS expr`)
/// - `4`: Zero-Product Principle & Factorisation Method Guide
class QuadraticRevisionPreset {
  final String chipLabel;
  final int toolMode;
  final String varName;
  final String p1;
  final String p2;
  final String p3;
  final String p4;

  const QuadraticRevisionPreset({
    required this.chipLabel,
    required this.toolMode,
    this.varName = 'x',
    this.p1 = '',
    this.p2 = '',
    this.p3 = '',
    this.p4 = '',
  });
}

/// Complete evaluated result for Quadratic Equations (Revision & Factorisation).
class QuadraticRevisionResult {
  final int toolMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final List<String> givenSummaryItems;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<QuadraticRevisionStep> steps;
  final QuadraticRevisionCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const QuadraticRevisionResult({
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

  factory QuadraticRevisionResult.error({
    required int toolMode,
    required String message,
  }) {
    return QuadraticRevisionResult(
      toolMode: toolMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const QuadraticRevisionCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}