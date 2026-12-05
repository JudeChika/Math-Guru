/// Represents a single zero-skipped-step pedagogical card in the SS1
/// Number Base Systems — Other Bases to Base 10 & Base-to-Base Bridge solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class OtherToBase10Step {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 rule/theorem recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const OtherToBase10Step({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// A single digit column in the Textbook Superscript Place-Value Expansion
/// (Method 1), storing the digit symbol, numeric value, superscript power index,
/// evaluated place value (b^k), and term product (d × b^k).
class PlaceValueColumnData {
  final int positionFromLeft;
  final String digitSymbol;
  final int digitValue;
  final int base;
  final int powerIndex; // 0 on rightmost digit, increasing right-to-left
  final String placeValueText; // Exact BigInt b^k
  final String productText; // Exact BigInt d * b^k

  const PlaceValueColumnData({
    required this.positionFromLeft,
    required this.digitSymbol,
    required this.digitValue,
    required this.base,
    required this.powerIndex,
    required this.placeValueText,
    required this.productText,
  });
}

/// A single step in Method 2 (Repeated Multiplication / Horner's Method).
class HornerStepData {
  final int stepIndex;
  final String incomingDigitSymbol;
  final int incomingDigitValue;
  final String prevAccText;
  final int base;
  final String multipliedText; // prevAcc * base
  final String newAccText; // prevAcc * base + incomingDigitValue
  final String expressionText; // e.g. "(3 × 2) + 0 = 6"

  const HornerStepData({
    required this.stepIndex,
    required this.incomingDigitSymbol,
    required this.incomingDigitValue,
    required this.prevAccText,
    required this.base,
    required this.multipliedText,
    required this.newAccText,
    required this.expressionText,
  });
}

/// A single rung of the Stage 2 Vertical Repeated-Division Ladder used in
/// Mode 1 (Base-to-Base Bridge: b₁ → 10 → b₂).
class BridgeDivisionRow {
  final int stepIndex;
  final int divisorBase;
  final String dividendText;
  final String quotientText;
  final int remainderValue;
  final String remainderSymbol;

  const BridgeDivisionRow({
    required this.stepIndex,
    required this.divisorBase,
    required this.dividendText,
    required this.quotientText,
    required this.remainderValue,
    required this.remainderSymbol,
  });
}

/// Visual board rendering style for the Interactive Other-to-Base-10 Canvas.
enum OtherToBase10VisualKind {
  expansionBoard, // Method 1: Superscript power-tag tiles + value breakdown
  hornerChainBoard, // Method 2: Repeated multiplication running accumulator chain
  dualMethodBoard, // Top: Superscript Expansion | Bottom: Horner Chain
  twoStageBridgeBoard, // Left: Stage 1 Expansion (b1→10) | Right: Stage 2 Ladder (10→b2 ↑)
  unknownBaseBoard, // Mode 2: x-power tag tiles + equation + root validity check
}

/// Complete scene specification for the Pan & Zoom CustomPainter Board.
class OtherToBase10CanvasData {
  final int totalSteps;
  final OtherToBase10VisualKind visualKind;
  final String inputDigits;
  final int sourceBase;
  final int targetBase; // 10 for Mode 0; b2 for Mode 1; solved x for Mode 2
  final String base10ValueText;
  final String finalResultDigits;

  final List<PlaceValueColumnData> placeColumns;
  final List<HornerStepData> hornerSteps;
  final List<BridgeDivisionRow> bridgeLadderRows;

  // Mode 2 (Unknown Base x) visual annotations
  final String equationPlainText;
  final String rhsBase10Text;
  final int minAllowedBase;
  final int? solvedBaseX;
  final String rejectedRootNote;

  /// Step indices when specific layers glow deep orange during playback.
  final List<int> powerTagHighlightSteps;
  final List<int> productHighlightSteps;
  final List<int> hornerHighlightSteps;
  final List<int> ladderHighlightSteps;
  final List<int> arrowHighlightSteps;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const OtherToBase10CanvasData({
    this.totalSteps = 1,
    this.visualKind = OtherToBase10VisualKind.expansionBoard,
    this.inputDigits = '',
    this.sourceBase = 2,
    this.targetBase = 10,
    this.base10ValueText = '',
    this.finalResultDigits = '',
    this.placeColumns = const [],
    this.hornerSteps = const [],
    this.bridgeLadderRows = const [],
    this.equationPlainText = '',
    this.rhsBase10Text = '',
    this.minAllowedBase = 2,
    this.solvedBaseX,
    this.rejectedRootNote = '',
    this.powerTagHighlightSteps = const [],
    this.productHighlightSteps = const [],
    this.hornerHighlightSteps = const [],
    this.ladderHighlightSteps = const [],
    this.arrowHighlightSteps = const [],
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

/// Pre-configured SS1, WAEC & JAMB Other-to-Base-10 preset for 1-tap loading.
///
/// [convMode] mapping:
/// - `0`: Other Base to Base 10 (`methodChoice`: 0=Expansion, 1=Horner's, 2=Both)
/// - `1`: Two-Stage Base-to-Base Bridge (`sourceBase → 10 → targetBase`)
/// - `2`: Find Unknown Base `x` (`lhsInput_x = rhsInput_{rhsBase}`)
class OtherToBase10Preset {
  final String chipLabel;
  final int convMode;
  final int methodChoice;
  final String numberInput;
  final int sourceBase;
  final int targetBase; // Mode 1 target base OR Mode 2 RHS base (default 10)
  final String rhsInput; // Mode 2 RHS numeral
  final bool useBase12TE;

  const OtherToBase10Preset({
    required this.chipLabel,
    required this.convMode,
    this.methodChoice = 2,
    required this.numberInput,
    this.sourceBase = 2,
    this.targetBase = 10,
    this.rhsInput = '',
    this.useBase12TE = false,
  });
}

/// Complete evaluated Other Bases to Base 10 / Bridge / Unknown Base result.
class OtherToBase10Result {
  final int convMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final String digitKeyNote;
  final String shortcutNote;
  final List<PlaceValueColumnData> placeColumns;
  final List<HornerStepData> hornerSteps;
  final List<BridgeDivisionRow> bridgeLadderRows;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<OtherToBase10Step> steps;
  final OtherToBase10CanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const OtherToBase10Result({
    required this.convMode,
    this.ruleRecallTitle = '',
    this.ruleRecallBody = '',
    this.digitKeyNote = '',
    this.shortcutNote = '',
    this.placeColumns = const [],
    this.hornerSteps = const [],
    this.bridgeLadderRows = const [],
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory OtherToBase10Result.error({
    required int convMode,
    required String message,
  }) {
    return OtherToBase10Result(
      convMode: convMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const OtherToBase10CanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}