/// Represents a single zero-skipped-step pedagogical card in the SS1
/// Number Base Systems — Base 10 to Other Bases converter.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class Base10ConversionStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 rule/concept recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const Base10ConversionStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// A single rung of the authentic Nigerian/WAEC vertical repeated-division
/// ladder for whole-number conversion (e.g. `2 | 45 -> 22 R 1`).
class DivisionLadderRow {
  final int stepIndex;
  final int divisorBase;
  final String dividendText;
  final String quotientText;
  final int remainderValue;
  final String remainderSymbol; // e.g. "1", "A", "T"

  const DivisionLadderRow({
    required this.stepIndex,
    required this.divisorBase,
    required this.dividendText,
    required this.quotientText,
    required this.remainderValue,
    required this.remainderSymbol,
  });
}

/// A single row of repeated multiplication for converting a Base-10 fractional
/// part into another base (reading integer carries top-to-bottom `↓`).
class FractionMultiplyRow {
  final int stepIndex;
  final String inputFracText; // Decimal preview of current fraction, e.g. "0.625"
  final String inputRationalText; // Exact reduced rational, e.g. "5/8"
  final int multiplierBase;
  final String productText; // e.g. "1.25"
  final int integerCarry;
  final String carrySymbol; // e.g. "1", "A", "T"
  final String remainingFracText; // e.g. "0.25"
  final bool isCycleMember; // True if this digit lies inside a recurring block

  const FractionMultiplyRow({
    required this.stepIndex,
    required this.inputFracText,
    required this.inputRationalText,
    required this.multiplierBase,
    required this.productText,
    required this.integerCarry,
    required this.carrySymbol,
    required this.remainingFracText,
    this.isCycleMember = false,
  });
}

/// A single entry in the Multi-Base Side-by-Side Comparison Matrix (Mode 2).
class MultiBaseComparisonRow {
  final int base;
  final String baseName;
  final String resultDigits;
  final String resultLaTeX;
  final int digitCount;
  final String digitKeyNote;

  const MultiBaseComparisonRow({
    required this.base,
    required this.baseName,
    required this.resultDigits,
    required this.resultLaTeX,
    required this.digitCount,
    required this.digitKeyNote,
  });
}

/// Visual board rendering style for the Base-10-to-Other Interactive Canvas.
enum Base10VisualKind {
  wholeLadder, // Single vertical WAEC division ladder with terminal 0 & upward ↑ arrow
  decimalSplitBoard, // Left: Whole division ladder ↑ | Right: Fraction multiplication strip ↓
  multiBaseSpotlight, // Spotlight division ladder paired with multi-base summary
}

/// Complete scene specification for the Pan & Zoom CustomPainter Board.
class Base10CanvasData {
  final int totalSteps;
  final Base10VisualKind visualKind;
  final String inputDisplay;
  final int targetBase;
  final bool useBase12TE;
  final List<DivisionLadderRow> ladderRows;
  final List<FractionMultiplyRow> fractionRows;
  final bool isRecurringFraction;
  final int recurringStartIndex; // 0-based index in fractionRows where cycle begins

  final String wholeResultDigits;
  final String exactResultLaTeX;

  /// Step indices when specific visual components glow deep orange during playback.
  final List<int> ladderHighlightSteps;
  final List<int> upwardArrowHighlightSteps;
  final List<int> fractionHighlightSteps;
  final List<int> downwardArrowHighlightSteps;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const Base10CanvasData({
    this.totalSteps = 1,
    this.visualKind = Base10VisualKind.wholeLadder,
    this.inputDisplay = '',
    this.targetBase = 2,
    this.useBase12TE = false,
    this.ladderRows = const [],
    this.fractionRows = const [],
    this.isRecurringFraction = false,
    this.recurringStartIndex = -1,
    this.wholeResultDigits = '',
    this.exactResultLaTeX = '',
    this.ladderHighlightSteps = const [],
    this.upwardArrowHighlightSteps = const [],
    this.fractionHighlightSteps = const [],
    this.downwardArrowHighlightSteps = const [],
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

/// Pre-configured SS1 & WAEC Base-10-to-Other preset for instant 1-tap loading.
///
/// [convMode] mapping:
/// - `0`: Whole Numbers (Authentic Vertical Division Ladder `↑`)
/// - `1`: Decimals & Common Fractions (Split Ladder `↑` + Multiplication `↓` + Exact Cycle Overline)
/// - `2`: Multi-Base Comparator (Simultaneous Base 2, 5, 8, 12 & 16 Table)
class Base10ToOtherPreset {
  final String chipLabel;
  final int convMode;
  final String decimalInput;
  final int targetBase;
  final bool useBase12TE;

  const Base10ToOtherPreset({
    required this.chipLabel,
    required this.convMode,
    required this.decimalInput,
    this.targetBase = 2,
    this.useBase12TE = false,
  });
}

/// Complete evaluated Base 10 to Other Bases conversion result.
class Base10ConversionResult {
  final int convMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final String digitKeyNote;
  final List<DivisionLadderRow> ladderRows;
  final List<FractionMultiplyRow> fractionRows;
  final List<MultiBaseComparisonRow> multiBaseRows;
  final bool isRecurringFraction;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<Base10ConversionStep> steps;
  final Base10CanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const Base10ConversionResult({
    required this.convMode,
    this.ruleRecallTitle = '',
    this.ruleRecallBody = '',
    this.digitKeyNote = '',
    this.ladderRows = const [],
    this.fractionRows = const [],
    this.multiBaseRows = const [],
    this.isRecurringFraction = false,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory Base10ConversionResult.error({
    required int convMode,
    required String message,
  }) {
    return Base10ConversionResult(
      convMode: convMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const Base10CanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}