/// Represents a single zero-skipped-step pedagogical card in the SS1
/// Number Base Systems — Decimal Fractions from Other Bases to Base 10 solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class BaseFractionToBase10Step {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 rule/theorem recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const BaseFractionToBase10Step({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// A single digit column around the radix point (either whole part with power
/// `>= 0` or fractional part with negative power `< 0`).
class RadixPlaceColumn {
  final String digitSymbol;
  final int digitValue;
  final int base;
  final int powerIndex; // >= 0 left of radix point; < 0 right of radix point
  final bool isFractional;
  final String powerLaTeX; // e.g. "2^{2}" or "2^{-1}"
  final String placeValueLaTeX; // e.g. "4" or "\\frac{1}{2}"
  final String placeValuePlain; // e.g. "4" or "1/2"
  final String termFractionLaTeX; // e.g. "4" or "\\frac{1}{2}"
  final String termPlain; // e.g. "4" or "1/2"
  final String decimalPreview; // e.g. "4" or "0.5" or "0.3333…"

  const RadixPlaceColumn({
    required this.digitSymbol,
    required this.digitValue,
    required this.base,
    required this.powerIndex,
    required this.isFractional,
    required this.powerLaTeX,
    required this.placeValueLaTeX,
    required this.placeValuePlain,
    required this.termFractionLaTeX,
    required this.termPlain,
    required this.decimalPreview,
  });
}

/// A single rung of the Stage 2 whole-number division ladder (Mode 1 bridge).
class FracBridgeDivisionRow {
  final int stepIndex;
  final int divisorBase;
  final String dividendText;
  final String quotientText;
  final String remainderSymbol;

  const FracBridgeDivisionRow({
    required this.stepIndex,
    required this.divisorBase,
    required this.dividendText,
    required this.quotientText,
    required this.remainderSymbol,
  });
}

/// A single row of Stage 2 fractional multiplication (Mode 1 bridge).
class FracBridgeMultiplyRow {
  final int stepIndex;
  final String inputFracText;
  final int multiplierBase;
  final String productText;
  final String carrySymbol;
  final String remainingFracText;
  final bool isCycleMember;

  const FracBridgeMultiplyRow({
    required this.stepIndex,
    required this.inputFracText,
    required this.multiplierBase,
    required this.productText,
    required this.carrySymbol,
    required this.remainingFracText,
    this.isCycleMember = false,
  });
}

/// Visual board rendering style for the Interactive Radix-Point Canvas.
enum BaseFractionVisualKind {
  radixPowerBoard, // Mode 0: Superscript positive/negative power tiles around glowing '.'
  fractionalBridgeBoard, // Mode 1: Top Stage 1 expansion | Bottom Stage 2 Ladder ↑ & Mult ↓
}

/// Complete scene specification for the Pan & Zoom CustomPainter Board.
class BaseFractionCanvasData {
  final int totalSteps;
  final BaseFractionVisualKind visualKind;
  final String cleanInputDigits;
  final int sourceBase;
  final int targetBase; // 10 for Mode 0, b2 for Mode 1

  final List<RadixPlaceColumn> wholeColumns;
  final List<RadixPlaceColumn> fracColumns;
  final List<FracBridgeDivisionRow> bridgeLadderRows;
  final List<FracBridgeMultiplyRow> bridgeMultRows;
  final bool bridgeFractionRecurring;

  final String wholeSumText;
  final String fracSumPlainText;
  final String totalBase10PlainText;
  final String finalTargetPlainText;

  /// Step indices when specific regions spotlight in deep orange during playback.
  final List<int> wholeHighlightSteps;
  final List<int> radixPointHighlightSteps;
  final List<int> negPowerHighlightSteps;
  final List<int> bridgeStage2HighlightSteps;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const BaseFractionCanvasData({
    this.totalSteps = 1,
    this.visualKind = BaseFractionVisualKind.radixPowerBoard,
    this.cleanInputDigits = '',
    this.sourceBase = 2,
    this.targetBase = 10,
    this.wholeColumns = const [],
    this.fracColumns = const [],
    this.bridgeLadderRows = const [],
    this.bridgeMultRows = const [],
    this.bridgeFractionRecurring = false,
    this.wholeSumText = '',
    this.fracSumPlainText = '',
    this.totalBase10PlainText = '',
    this.finalTargetPlainText = '',
    this.wholeHighlightSteps = const [],
    this.radixPointHighlightSteps = const [],
    this.negPowerHighlightSteps = const [],
    this.bridgeStage2HighlightSteps = const [],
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

/// Pre-configured SS1, WAEC & NECO fractional base conversion preset.
///
/// [convMode] mapping:
/// - `0`: Base Fraction to Base 10 (`numberInput` in `sourceBase` → Exact Fraction & Exact Decimal in Base 10)
/// - `1`: Fractional Base-to-Base Bridge (`sourceBase → Base 10 → targetBase`)
class BaseFractionPreset {
  final String chipLabel;
  final int convMode;
  final String numberInput;
  final int sourceBase;
  final int targetBase;
  final bool useBase12TE;

  const BaseFractionPreset({
    required this.chipLabel,
    this.convMode = 0,
    required this.numberInput,
    required this.sourceBase,
    this.targetBase = 10,
    this.useBase12TE = false,
  });
}

/// Complete evaluated Base Fraction conversion result.
class BaseFractionToBase10Result {
  final int convMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final String digitKeyNote;
  final bool isRecurringBase10Decimal;
  final List<RadixPlaceColumn> wholeColumns;
  final List<RadixPlaceColumn> fracColumns;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<BaseFractionToBase10Step> steps;
  final BaseFractionCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const BaseFractionToBase10Result({
    this.convMode = 0,
    this.ruleRecallTitle = '',
    this.ruleRecallBody = '',
    this.digitKeyNote = '',
    this.isRecurringBase10Decimal = false,
    this.wholeColumns = const [],
    this.fracColumns = const [],
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory BaseFractionToBase10Result.error({
    int convMode = 0,
    required String message,
  }) {
    return BaseFractionToBase10Result(
      convMode: convMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const BaseFractionCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}