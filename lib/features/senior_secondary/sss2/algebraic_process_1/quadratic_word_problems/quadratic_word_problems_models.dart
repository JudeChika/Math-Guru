/// Data models for SS2 Chapter 3: Algebraic Processes (1) — Quadratic Equations,
/// Subtopic 6: Word Problems Leading to Quadratic Equations & Chapter 3 Summary.
/// Covers Section 3.6, Worked Examples 12 & 13, all 20 problems in Exercise 3g
/// (numbers, consecutive integers, ages, rectangles, two square rooms, triangles,
/// and constant-width paths/strips), and the Chapter 3 Master Summary (p. 41)
/// with zero skipped steps.

/// Represents a single zero-skipped-step pedagogical card in the Quadratic Word
/// Problems module. Every element in [mathLinesLaTeX] is rendered on its own
/// dedicated vertical line via `Math.tex` and included in full inside Section 3
/// (Exam-Ready Solution Protocol).
class QuadraticWordProblemStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 / theorem / rule recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const QuadraticWordProblemStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// Visual board rendering family for the Quadratic Word Problems CustomPainter.
enum WordProblemVisualKind {
  translationAndRootFilterBoard, // Mode 0 & Mode 4: Phrase → Equation → Roots (Valid vs. Rejected check)
  ageTimelineBoard, // Mode 1: Present ages vs. Past / Future shift timeline + Product check
  geometryShapeBoard, // Mode 2: Proportional Rectangle, Two Square Rooms, or Right/Base-Height Triangle
  borderPathStripBoard, // Mode 3: Proportional L × W Plot with added path (+x) or cut strip (−x) along one side & one end
}

/// Complete scene specification for the Pan & Zoom CustomPainter Board.
class WordProblemCanvasData {
  final int totalSteps;
  final WordProblemVisualKind visualKind;

  // Generic labels for translation / root-filter / summary boards
  final String scenarioTitle;
  final String letVarText; // e.g. "Let smaller number = x"
  final String expressionText; // e.g. "Larger = x + 5"
  final String formedEquationText; // e.g. "x² + 5x − 266 = 0"
  final String root1BadgeText; // e.g. "x = 14  ✓ Valid"
  final String root2BadgeText; // e.g. "x = −19  ✓ Valid" or "x = −15/4  ✗ Rejected"
  final bool root1Accepted;
  final bool root2Accepted;

  // Age timeline fields (Mode 1)
  final String person1Name;
  final String person2Name;
  final String presentAgesText;
  final String shiftedAgesText;
  final String timeShiftLabel; // e.g. "5 years ago (−5)" or "In 5 years (+5)"

  // Geometry / Border-Path proportional drawing fields (Modes 2 & 3)
  final String shapeSubKind; // "rectangle", "twoSquares", "triangle", "addedPath", "cutStrip"
  final double primaryDim1; // Length L or Square 1 side or Triangle base
  final double primaryDim2; // Width W or Square 2 side or Triangle height
  final double stripWidth; // Constant path/strip width x
  final String dim1Label;
  final String dim2Label;
  final String stripLabel;
  final String areaLabel;
  final String unitLabel; // e.g. "m" or "cm"

  /// Step indices when specific layers glow deep orange during playback.
  final List<int> translateHighlightSteps;
  final List<int> equationHighlightSteps;
  final List<int> solveAndFilterHighlightSteps;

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

  const WordProblemCanvasData({
    this.totalSteps = 1,
    this.visualKind = WordProblemVisualKind.translationAndRootFilterBoard,
    this.scenarioTitle = '',
    this.letVarText = '',
    this.expressionText = '',
    this.formedEquationText = '',
    this.root1BadgeText = '',
    this.root2BadgeText = '',
    this.root1Accepted = true,
    this.root2Accepted = true,
    this.person1Name = 'Child',
    this.person2Name = 'Mother',
    this.presentAgesText = '',
    this.shiftedAgesText = '',
    this.timeShiftLabel = '',
    this.shapeSubKind = 'rectangle',
    this.primaryDim1 = 12.0,
    this.primaryDim2 = 5.0,
    this.stripWidth = 3.0,
    this.dim1Label = '',
    this.dim2Label = '',
    this.stripLabel = '',
    this.areaLabel = '',
    this.unitLabel = 'm',
    this.translateHighlightSteps = const [],
    this.equationHighlightSteps = const [],
    this.solveAndFilterHighlightSteps = const [],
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

/// Pre-configured SS2 & WAEC preset for Word Problems Leading to Quadratic Equations.
///
/// [toolMode] mapping:
/// - `0`: Number & Consecutive Integer Problems
///   * `subOption = 0`: Two numbers differ by `p1` with product `p2` (Ex. 12, Ex. 3g Q1, Q14, Q15, Q16)
///   * `subOption = 1`: Two numbers differ by `p1` with sum of squares `p2` (Ex. 3g Q3)
///   * `subOption = 2`: Number square & linear relation `p1*x² + p2*x = p3` (Ex. 3g Q7, Q8, Q17, Q19)
///   * `subOption = 3`: Number subtracted from `p1` and `p2` gives product `p3` (Ex. 3g Q13)
/// - `1`: Age Word Problems
///   * `subOption = 0`: Multiple ages (`p1` times as old), `p2` years ago/ahead (negative = ago, positive = future), product = `p3` (Ex. 13, Ex. 3g Q18)
///   * `subOption = 1`: Two people differ in age by `p1`, product of present ages = `p2` (Ex. 3g Q5)
///   * `subOption = 2`: Present ages `p1` and `p2`: when is product of ages = `p3`? (Ex. 3g Q6 future, Q12 past)
/// - `2`: Area & Geometry Word Problems
///   * `subOption = 0`: Rectangle: length is `p1` more than width, Area = `p2`, unit = `p3` (Ex. 3g Q2, Q9)
///   * `subOption = 1`: Two square rooms: side difference = `p1`, total area = `p2`, unit = `p3` (Ex. 3g Q4)
///   * `subOption = 2`: Triangle: base is `p1` longer than height, Area = `p2`, unit = `p3` (Ex. 3g Q20)
/// - `3`: Path / Border / Strip of Constant Width
///   * `subOption = 0`: Path added along one side & one end of `p1` by `p2` plot, new total area = `p3` (Ex. 3g Q10)
///   * `subOption = 1`: Equal strips cut off one side & one end of `p1` by `p2` cardboard, remaining area = `p3` (Ex. 3g Q11)
/// - `4`: Chapter 3 Master Summary Reference (p. 41)
class QuadraticWordProblemPreset {
  final String chipLabel;
  final int toolMode;
  final int subOption;
  final bool positiveOnly;
  final String p1;
  final String p2;
  final String p3;
  final String unit;

  const QuadraticWordProblemPreset({
    required this.chipLabel,
    required this.toolMode,
    this.subOption = 0,
    this.positiveOnly = false,
    this.p1 = '',
    this.p2 = '',
    this.p3 = '',
    this.unit = 'm',
  });
}

/// Complete evaluated result for Word Problems Leading to Quadratic Equations.
class QuadraticWordProblemResult {
  final int toolMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final List<String> givenSummaryItems;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<QuadraticWordProblemStep> steps;
  final WordProblemCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const QuadraticWordProblemResult({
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

  factory QuadraticWordProblemResult.error({
    required int toolMode,
    required String message,
  }) {
    return QuadraticWordProblemResult(
      toolMode: toolMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const WordProblemCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}