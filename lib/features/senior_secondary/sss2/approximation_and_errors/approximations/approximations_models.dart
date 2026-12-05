/// Data models for SS2 Chapter 4: Numerical Processes (2) — Approximation and
/// Errors, Subtopic 1: Approximations.
/// Covers Section 4.1, Worked Examples 1–6, and all 10 exercises in Exercise 4a
/// (decimal places, place-value rounding, significant figures, range of values /
/// bounds, and 1 s.f. rough estimation with order-of-magnitude verification)
/// with zero skipped steps.

/// Represents a single zero-skipped-step pedagogical card in the Approximations
/// module. Every element in [mathLinesLaTeX] is rendered on its own dedicated
/// vertical line via `Math.tex` and included in full inside Section 3
/// (Exam-Ready Solution Protocol).
class ApproximationStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 / rule recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const ApproximationStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// Classification of each character in a number for the interactive
/// Digit-Anatomy & Cutoff Highlighter CustomPainter board.
enum DigitTileRole {
  signChar, // Leading '+' or '-'
  leadingZero, // Leading '0' before first non-zero digit (NOT significant)
  keptDigit, // Kept digit before the cutoff position
  cutoffTarget, // The final kept digit right before the red cutoff bar (may +1)
  deciderDigit, // The digit immediately after the cutoff bar (0-4 down, 5-9 up)
  droppedOrPlaceholder, // Remaining digits dropped (after '.') or turned to 0 (before '.')
  decimalPoint, // The '.' separator
}

/// A single digit tile rendered on the Digit-Anatomy visual board.
class DigitAnatomyTile {
  final String char;
  final DigitTileRole role;
  final String topBadge; // e.g. "1st s.f.", "2nd d.p.", "Not s.f.", "Decider"
  final String bottomLabel; // e.g. "H", "T", "U", "1/10", "→ 0"
  final bool hasCutoffAfter; // Draws the bold red cutoff line after this tile

  const DigitAnatomyTile({
    required this.char,
    required this.role,
    this.topBadge = '',
    this.bottomLabel = '',
    this.hasCutoffAfter = false,
  });
}

/// Visual board rendering family for the Approximations CustomPainter Canvas.
enum ApproximationVisualKind {
  digitAnatomyBoard, // Modes 0, 1 & 4: Color-coded digit tiles, cutoff line, decider arrow & rounded output
  rangeNumberLineBoard, // Mode 2: Number line showing Lower Bound, Rounded Value, Upper Bound & ± half-unit
  estimationOrderBoard, // Mode 3: Side-by-side 1 s.f. Rough Estimate vs. Exact Calculator Value & Order-of-Magnitude meter
}

/// Complete scene specification for the Pan & Zoom CustomPainter Board.
class ApproximationCanvasData {
  final int totalSteps;
  final ApproximationVisualKind visualKind;

  // Digit-Anatomy fields (Modes 0, 1 & 4)
  final List<DigitAnatomyTile> digitTiles;
  final String originalDisplay;
  final String roundedDisplay;
  final String deciderSummaryText; // e.g. "Decider = 8 (≥ 5 → Round UP: +1)"
  final bool roundedUp;
  final bool hadCarryOver;

  // Range / Bounds Number-Line fields (Mode 2)
  final String lowerBoundLabel;
  final String centerValueLabel;
  final String upperBoundLabel;
  final String toleranceLabel; // e.g. "± 0.5 billion"
  final String rangeNoteLabel; // e.g. "12.5 billion ≤ Actual < 13.5 billion"

  // Estimation & Order-of-Magnitude fields (Mode 3)
  final String exactExprPlain;
  final String exactResultPlain;
  final String roughExprPlain;
  final String roughResultPlain;
  final String orderMatchBadge; // e.g. "Same Order of Magnitude (10⁻³) ✓"
  final bool orderMatches;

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

  const ApproximationCanvasData({
    this.totalSteps = 1,
    this.visualKind = ApproximationVisualKind.digitAnatomyBoard,
    this.digitTiles = const [],
    this.originalDisplay = '',
    this.roundedDisplay = '',
    this.deciderSummaryText = '',
    this.roundedUp = false,
    this.hadCarryOver = false,
    this.lowerBoundLabel = '',
    this.centerValueLabel = '',
    this.upperBoundLabel = '',
    this.toleranceLabel = '',
    this.rangeNoteLabel = '',
    this.exactExprPlain = '',
    this.exactResultPlain = '',
    this.roughExprPlain = '',
    this.roughResultPlain = '',
    this.orderMatchBadge = '',
    this.orderMatches = true,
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

/// Pre-configured SS2 & WAEC preset for Section 4.1: Approximations.
///
/// [toolMode] mapping:
/// - `0`: Decimal Places & Place-Value Rounding
///   * `subOption = 0`: Round to `p2` decimal places (e.g. `1`, `2`, `3`)
///   * `subOption = 1`: Round to nearest place value (`placeValueIndex`: 0=whole, 1=10, 2=100, 3=1000, 4=10000, 5=100000, 6=1000000, 7=1000000000)
/// - `1`: Significant Figures Rounding (`p1 = number`, `p2 = sig figs count 1..6`)
/// - `2`: Range of Values / Bounds (`p1 = rounded number`, `p2 = rounding unit e.g. 1, 0.1, 10, 1000`, `unit = optional suffix like "billion"`)
/// - `3`: 1 s.f. Rough Estimation & Order-of-Magnitude Check
///   * `subOption = 0`: Quotient `(p1 × p2) ÷ p3` (Example 6)
///   * `subOption = 1`: Product `p1 × p2` (Intro, Ex. 4a Q6, Q10)
///   * `subOption = 2`: Sum of comma-separated values `p1` rounded to `p2` (Ex. 4a Q9 Table 4.2)
/// - `4`: Rounding Rules & Significant Zeros Concept Guide
class ApproximationPreset {
  final String chipLabel;
  final int toolMode;
  final int subOption;
  final int placeValueIndex;
  final String p1;
  final String p2;
  final String p3;
  final String unit;

  const ApproximationPreset({
    required this.chipLabel,
    required this.toolMode,
    this.subOption = 0,
    this.placeValueIndex = 0,
    this.p1 = '',
    this.p2 = '',
    this.p3 = '',
    this.unit = '',
  });
}

/// Complete evaluated result for Approximations.
class ApproximationResult {
  final int toolMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final List<String> givenSummaryItems;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<ApproximationStep> steps;
  final ApproximationCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const ApproximationResult({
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

  factory ApproximationResult.error({
    required int toolMode,
    required String message,
  }) {
    return ApproximationResult(
      toolMode: toolMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const ApproximationCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}