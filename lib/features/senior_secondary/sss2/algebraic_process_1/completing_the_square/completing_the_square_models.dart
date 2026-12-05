/// Data models for SS2 Chapter 3: Algebraic Processes (1) — Quadratic Equations,
/// Subtopic 3: Completing the Square Method.
/// Covers Section 3.3, Worked Examples 4–8, Exercises 3c & 3d (integers,
/// fractions, mixed numbers, two-variable expressions, monic & non-monic
/// quadratics) with zero skipped steps.

/// Represents a single zero-skipped-step pedagogical card in the Completing the
/// Square module. Every element in [mathLinesLaTeX] is rendered on its own
/// dedicated vertical line via `Math.tex` and included in full inside Section 3
/// (Exam-Ready Solution Protocol).
class CompletingSquareStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 / theorem / rule recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const CompletingSquareStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// Visual board rendering family for the Completing the Square CustomPainter Canvas.
enum CompletingSquareVisualKind {
  geometricSquareTileBoard, // Mode 0 & Mode 3: Full geometric x² + (b/2)x + (b/2)x + (b/2)² square dissection
  tileAndEquationBalanceBoard, // Modes 1 & 2: Left = Geometric tile dissection, Right = Completed-square equation balance & roots
}

/// Complete scene specification for the Pan & Zoom CustomPainter Board.
class CompletingSquareCanvasData {
  final int totalSteps;
  final CompletingSquareVisualKind visualKind;

  final String variableSymbol;
  final String secondVarSymbol; // Non-empty for two-variable expressions like m² - 8mn

  // Geometric tile labels for the square dissection (x + halfB)²
  final String mainSquareLabel; // e.g. "x²"
  final String stripLabel; // e.g. "+3x" or "-5/2 d"
  final String cornerTileLabel; // e.g. "+9" or "+25/4"
  final String sideVarLabel; // e.g. "x"
  final String sideHalfBLabel; // e.g. "+3" or "-5/2" or "+3/4"
  final String completedBracketLabel; // e.g. "(x + 3)²" or "(d - 2½)²"
  final bool isNegativeB;

  // Equation balance & root summary for Modes 1 & 2
  final bool isEquationMode;
  final bool hasRealRoots;
  final String lhsCompletedLabel; // e.g. "(x - 4)²"
  final String rhsValueLabel; // e.g. "13" or "17/4"
  final String root1Label; // e.g. "4 + √13 (≈ 7.61)"
  final String root2Label; // e.g. "4 - √13 (≈ 0.39)"
  final bool isRepeatedRoot;

  /// Step indices when specific layers glow deep orange during playback.
  final List<int> halfBHighlightSteps;
  final List<int> cornerTileHighlightSteps;
  final List<int> factoriseHighlightSteps;
  final List<int> rootSolveHighlightSteps;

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

  const CompletingSquareCanvasData({
    this.totalSteps = 1,
    this.visualKind = CompletingSquareVisualKind.geometricSquareTileBoard,
    this.variableSymbol = 'x',
    this.secondVarSymbol = '',
    this.mainSquareLabel = 'x²',
    this.stripLabel = '+3x',
    this.cornerTileLabel = '+9',
    this.sideVarLabel = 'x',
    this.sideHalfBLabel = '+3',
    this.completedBracketLabel = '(x + 3)²',
    this.isNegativeB = false,
    this.isEquationMode = false,
    this.hasRealRoots = true,
    this.lhsCompletedLabel = '',
    this.rhsValueLabel = '',
    this.root1Label = '',
    this.root2Label = '',
    this.isRepeatedRoot = false,
    this.halfBHighlightSteps = const [],
    this.cornerTileHighlightSteps = const [],
    this.factoriseHighlightSteps = const [],
    this.rootSolveHighlightSteps = const [],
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

/// Pre-configured SS2 & WAEC preset for Completing the Square Method.
///
/// [toolMode] mapping:
/// - `0`: Make a Perfect Square Expression `v² + b*v` (or `v² + b*v*w`) (`p1 = b`, `p2 = optional second variable w`)
/// - `1`: Solve Monic Equation `v² + b*v + c = 0` (`p1 = b`, `p2 = c`)
/// - `2`: Solve General Equation `a*v² + b*v + c = 0` (`p1 = a`, `p2 = b`, `p3 = c`)
/// - `3`: Concept Guide (Why (b/2)² Works & Factorisation vs. Completing the Square)
class CompletingSquarePreset {
  final String chipLabel;
  final int toolMode;
  final String varName;
  final String p1;
  final String p2;
  final String p3;

  const CompletingSquarePreset({
    required this.chipLabel,
    required this.toolMode,
    this.varName = 'x',
    this.p1 = '',
    this.p2 = '',
    this.p3 = '',
  });
}

/// Complete evaluated result for Completing the Square Method.
class CompletingSquareResult {
  final int toolMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final List<String> givenSummaryItems;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<CompletingSquareStep> steps;
  final CompletingSquareCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const CompletingSquareResult({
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

  factory CompletingSquareResult.error({
    required int toolMode,
    required String message,
  }) {
    return CompletingSquareResult(
      toolMode: toolMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const CompletingSquareCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}