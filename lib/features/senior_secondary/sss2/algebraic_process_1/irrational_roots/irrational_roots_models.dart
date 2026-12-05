/// Data models for SS2 Chapter 3: Algebraic Processes (1) — Quadratic Equations,
/// Subtopic 2: Equations with Irrational Roots.
/// Covers Section 3.2, Worked Example 3, and all 25 problem families in
/// Exercise 3b (integers, fractions, mixed numbers, surd simplification,
/// exact & decimal approximations) with zero skipped steps.

/// Represents a single zero-skipped-step pedagogical card in the Equations with
/// Irrational Roots module. Every element in [mathLinesLaTeX] is rendered on
/// its own dedicated vertical line via `Math.tex` and included in full inside
/// Section 3 (Exam-Ready Solution Protocol).
class IrrationalRootsStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 / theorem / rule recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const IrrationalRootsStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// Visual board rendering family for the Irrational Roots CustomPainter Canvas.
enum IrrationalRootsVisualKind {
  symmetricNumberLineBoard, // Modes 0, 1, 2: Axis of symmetry x = center with -jump and +jump root arcs
  conceptComparisonBoard, // Mode 3: Visual comparison of Rational Perfect Squares vs. Irrational Surds
}

/// Complete scene specification for the Pan & Zoom CustomPainter Board.
class IrrationalRootsCanvasData {
  final int totalSteps;
  final IrrationalRootsVisualKind visualKind;

  final String variableSymbol;
  final double centerValue; // Axis of symmetry value (e.g. -3 in x = -3 ± √7)
  final double jumpDistance; // Distance from center to each root (e.g. √7 ≈ 2.65)
  final double leftRootValue; // center - jump
  final double rightRootValue; // center + jump

  final String centerLabel; // e.g. "-3" or "2½"
  final String jumpLabel; // e.g. "√7 (≈ 2.65)" or "2√2 (≈ 2.83)" or "5/3"
  final String leftRootLabel; // e.g. "-3 - √7 (≈ -5.65)" or "-1"
  final String rightRootLabel; // e.g. "-3 + √7 (≈ -0.35)" or "7"
  final bool isIrrational;
  final bool isRepeatedRoot;

  /// Step indices when specific layers glow deep orange during playback.
  final List<int> sqrtHighlightSteps;
  final List<int> centerHighlightSteps;
  final List<int> rootBranchHighlightSteps;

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

  const IrrationalRootsCanvasData({
    this.totalSteps = 1,
    this.visualKind = IrrationalRootsVisualKind.symmetricNumberLineBoard,
    this.variableSymbol = 'x',
    this.centerValue = 0.0,
    this.jumpDistance = 2.0,
    this.leftRootValue = -2.0,
    this.rightRootValue = 2.0,
    this.centerLabel = '0',
    this.jumpLabel = '2',
    this.leftRootLabel = '-2',
    this.rightRootLabel = '2',
    this.isIrrational = false,
    this.isRepeatedRoot = false,
    this.sqrtHighlightSteps = const [],
    this.centerHighlightSteps = const [],
    this.rootBranchHighlightSteps = const [],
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

/// Pre-configured SS2 & WAEC preset for Equations with Irrational Roots.
///
/// [toolMode] mapping:
/// - `0`: Standard Perfect Square `(x + p)² = q` (`p1 = p` with sign e.g. `3`, `-2`, `1/3`, `-2 1/2`; `p2 = q` e.g. `7`, `9`, `2 1/4`, `2 7/9`)
/// - `1`: Scaled Bracket `a(kx + p)² = q` (`p1 = a`, `p2 = k`, `p3 = p`, `p4 = q`)
/// - `2`: Simple Pure Square `a x² = q` (`p1 = a`, `p2 = q`)
/// - `3`: Concept Guide (Rational vs. Irrational Roots & Surd Simplification)
class IrrationalRootsPreset {
  final String chipLabel;
  final int toolMode;
  final String varName;
  final String p1;
  final String p2;
  final String p3;
  final String p4;

  const IrrationalRootsPreset({
    required this.chipLabel,
    required this.toolMode,
    this.varName = 'x',
    this.p1 = '',
    this.p2 = '',
    this.p3 = '',
    this.p4 = '',
  });
}

/// Complete evaluated result for Equations with Irrational Roots.
class IrrationalRootsResult {
  final int toolMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final List<String> givenSummaryItems;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<IrrationalRootsStep> steps;
  final IrrationalRootsCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const IrrationalRootsResult({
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

  factory IrrationalRootsResult.error({
    required int toolMode,
    required String message,
  }) {
    return IrrationalRootsResult(
      toolMode: toolMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const IrrationalRootsCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}