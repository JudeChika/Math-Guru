/// Represents a single zero-skipped-step pedagogical card in the SS2
/// Numerical Processes (1) — Expressing Numbers Less Than 1 in Standard Form
/// module. Every element in [mathLinesLaTeX] is rendered on its own dedicated
/// vertical line via `Math.tex`.
class StandardFormLtOneStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 rule/concept recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const StandardFormLtOneStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// A single decimal-hop step when converting a decimal `< 1` into standard form
/// `A × 10^-n` (e.g. `0.005812` -> hop 1 (`00.5812`), hop 2 (`005.812`), hop 3 (`0058.12`)).
class DecimalHopStep {
  final int hopNumber;
  final String passedDigit;
  final String shiftedView;
  final String negativePowerLaTeX; // e.g. "10^{-1}", "10^{-2}", "10^{-3}"

  const DecimalHopStep({
    required this.hopNumber,
    required this.passedDigit,
    required this.shiftedView,
    required this.negativePowerLaTeX,
  });
}

/// A single place-value column for numbers `< 1` (`10^-1 = 1/10 = 0.1`, etc.).
class SmallPlaceValueRow {
  final int negativePower; // -1, -2, -3, ...
  final String powerLaTeX; // e.g. "10^{-3}"
  final String fractionLaTeX; // e.g. "\\frac{1}{1\\,000}"
  final String decimalPlace; // e.g. "0.001"
  final String digitSymbol; // Digit at this position
  final String termContributionLaTeX; // e.g. "5 \\times 10^{-3} = 0.005"

  const SmallPlaceValueRow({
    required this.negativePower,
    required this.powerLaTeX,
    required this.fractionLaTeX,
    required this.decimalPlace,
    required this.digitSymbol,
    required this.termContributionLaTeX,
  });
}

/// Entry for comparing multiple small numbers in standard form (Mode 3).
class ComparedSmallNumber {
  final String label;
  final String originalDisplay;
  final String significandA;
  final int exponentN; // Negative integer, e.g. -3 or -5
  final String standardLaTeX; // e.g. "5.812 \\times 10^{-3}"
  final String standardPlain; // e.g. "5.812 × 10⁻³"
  final double numericValue;

  const ComparedSmallNumber({
    required this.label,
    required this.originalDisplay,
    required this.significandA,
    required this.exponentN,
    required this.standardLaTeX,
    required this.standardPlain,
    required this.numericValue,
  });
}

/// Visual board rendering family for the Standard Form (< 1) Canvas.
enum StandardFormLtOneVisualKind {
  hopAnimatorBoard, // Mode 0: Rightward decimal-point hops + bar characteristic preview
  reverseShiftBoard, // Mode 1: Leftward decimal-point shift from A × 10^-n to ordinary decimal
  fractionBridgeBoard, // Mode 2: Fraction p/q -> Exact Decimal -> Standard Form A × 10^-n
  comparisonBoard, // Mode 3: Ranked small numbers in standard form (-n power & A comparison)
}

/// Complete scene specification for the Pan & Zoom CustomPainter Board.
class StandardFormLtOneCanvasData {
  final int totalSteps;
  final StandardFormLtOneVisualKind visualKind;

  final String inputDisplay;
  final String significandText;
  final int exponentN; // Positive magnitude n for 10^-n (so power is -n)
  final String standardFormPlain; // e.g. "5.812 × 10⁻³"
  final String standardFormLaTeX; // e.g. "5.812 \\times 10^{-3}"
  final String barCharLaTeX; // e.g. "\\bar{3}"

  final List<DecimalHopStep> hopSteps;
  final List<SmallPlaceValueRow> placeRows;
  final List<ComparedSmallNumber> comparedItems;

  /// Step indices when specific layers glow deep orange during playback.
  final List<int> stage1HighlightSteps;
  final List<int> stage2HighlightSteps;
  final List<int> stage3HighlightSteps;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const StandardFormLtOneCanvasData({
    this.totalSteps = 1,
    this.visualKind = StandardFormLtOneVisualKind.hopAnimatorBoard,
    this.inputDisplay = '',
    this.significandText = '',
    this.exponentN = 1,
    this.standardFormPlain = '',
    this.standardFormLaTeX = '',
    this.barCharLaTeX = '',
    this.hopSteps = const [],
    this.placeRows = const [],
    this.comparedItems = const [],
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

/// Pre-configured SS2 & WAEC preset for Expressing Numbers Less Than 1 in
/// Standard Form.
///
/// [sfMode] mapping:
/// - `0`: Decimal `< 1` → Standard Form `A × 10⁻ⁿ` (with hop count & bar characteristic)
/// - `1`: Standard Form `A × 10⁻ⁿ` → Ordinary Decimal (`p1 = significand A`, `p2 = n` for `10^-n`)
/// - `2`: Common Fraction `a/b` → Decimal → Standard Form `A × 10⁻ⁿ` (`p1 = numerator a`, `p2 = denom b`)
/// - `3`: Compare & Order Small Numbers in Standard Form (`p1 = comma-separated numbers < 1`)
class StandardFormLtOnePreset {
  final String chipLabel;
  final int sfMode;
  final String p1;
  final String p2;

  const StandardFormLtOnePreset({
    required this.chipLabel,
    required this.sfMode,
    required this.p1,
    this.p2 = '',
  });
}

/// Complete evaluated result for Expressing Numbers Less Than 1 in Standard Form.
class StandardFormLtOneResult {
  final int sfMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final List<DecimalHopStep> hopSteps;
  final List<SmallPlaceValueRow> placeRows;
  final List<ComparedSmallNumber> comparedItems;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<StandardFormLtOneStep> steps;
  final StandardFormLtOneCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const StandardFormLtOneResult({
    required this.sfMode,
    this.ruleRecallTitle = '',
    this.ruleRecallBody = '',
    this.hopSteps = const [],
    this.placeRows = const [],
    this.comparedItems = const [],
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory StandardFormLtOneResult.error({
    required int sfMode,
    required String message,
  }) {
    return StandardFormLtOneResult(
      sfMode: sfMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const StandardFormLtOneCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}