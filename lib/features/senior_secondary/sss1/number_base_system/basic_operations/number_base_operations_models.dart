/// Represents a single zero-skipped-step pedagogical card in the SS1
/// Number Base Systems — Basic Operations (+, −, ×, ÷ & Base Tables) solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class NumberBaseOpStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 rule/theorem recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const NumberBaseOpStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// Captures exact column-by-column borrowing details for Subtraction (Mode 1)
/// so the `CustomPainter` can show crossed-out digits and `+b` regrouping!
class SubtractionColumnState {
  final int colFromLeft;
  final String originalTopSym;
  final int originalTopVal;
  final int effectiveTopVal; // Value after lending/borrowing (e.g. 0 + 5 = 5, or 4 - 1 = 3)
  final bool wasLender; // True if this column lent 1 to the right
  final bool receivedBorrow; // True if this column borrowed +base from the left
  final String bottomSym;
  final String resultSym;

  const SubtractionColumnState({
    required this.colFromLeft,
    required this.originalTopSym,
    required this.originalTopVal,
    required this.effectiveTopVal,
    required this.wasLender,
    required this.receivedBorrow,
    required this.bottomSym,
    required this.resultSym,
  });
}

/// Captures a single step of Base-b Long Division (Mode 3) for drawing the
/// authentic Long-Division Bracket (`divisor ) dividend` with subtraction cascades).
class LongDivisionCascadeStep {
  final int stepIndex;
  final String broughtDownDigit;
  final String workingValueBaseB;
  final String quotientDigitSym;
  final String multipleSubtractedBaseB;
  final String remainderAfterBaseB;
  final int dividendCharIndex; // 0-based index of brought-down digit in dividend

  const LongDivisionCascadeStep({
    required this.stepIndex,
    required this.broughtDownDigit,
    required this.workingValueBaseB,
    required this.quotientDigitSym,
    required this.multipleSubtractedBaseB,
    required this.remainderAfterBaseB,
    required this.dividendCharIndex,
  });
}

/// A single entry in the Divisor Multiple Reference Table (Mode 3).
class DivisorMultipleEntry {
  final int multiplierVal;
  final String multiplierSym;
  final String productBaseB;
  final String productBase10;

  const DivisorMultipleEntry({
    required this.multiplierVal,
    required this.multiplierSym,
    required this.productBaseB,
    required this.productBase10,
  });
}

/// Visual board rendering style for the Interactive Operations Canvas.
enum NumberBaseOpVisualKind {
  additionColumnBoard, // Mode 0: Aligned columns with accurately shifted carries above col+1
  subtractionBorrowBoard, // Mode 1: Aligned columns with crossed-out digits & +b borrow bubbles
  multiplicationCascadeBoard, // Mode 2: Long multiplication with shifted partial products
  longDivisionBracketBoard, // Mode 3: Authentic `divisor ) dividend` bracket & subtraction cascade
  cayleyTableSpotlight, // Mode 4: Visual cell-calculation spotlight for Base-b + / × tables
}

/// Complete scene specification for the Pan & Zoom CustomPainter Board.
class NumberBaseOpCanvasData {
  final int totalSteps;
  final NumberBaseOpVisualKind visualKind;
  final int base;
  final String operatorSym;

  // Mode 0 (Addition) column alignment data
  final List<String> addendRows;
  final List<int> carryAboveCols; // Indexed left-to-right across totalCols!
  final String resultDigits;

  // Mode 1 (Subtraction) borrow visualization data
  final List<SubtractionColumnState> subColumns;
  final bool isNegativeResult;

  // Mode 2 (Multiplication) partial products
  final String multTop;
  final String multBot;
  final List<String> partialRows;

  // Mode 3 (Division) authentic long-division bracket data
  final String dividendDigits;
  final String divisorDigits;
  final String quotientDigits;
  final String remainderDigits;
  final List<LongDivisionCascadeStep> divisionSteps;

  // Mode 4 (Base-b Cayley Table) spotlighted cell
  final bool isMultTable;
  final int spotlightRow;
  final int spotlightCol;
  final String spotlightExplainLine;

  /// Step indices when specific layers glow deep orange during playback.
  final List<int> setupHighlightSteps;
  final List<int> workHighlightSteps;
  final List<int> resultHighlightSteps;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const NumberBaseOpCanvasData({
    this.totalSteps = 1,
    this.visualKind = NumberBaseOpVisualKind.additionColumnBoard,
    this.base = 2,
    this.operatorSym = '+',
    this.addendRows = const [],
    this.carryAboveCols = const [],
    this.resultDigits = '',
    this.subColumns = const [],
    this.isNegativeResult = false,
    this.multTop = '',
    this.multBot = '',
    this.partialRows = const [],
    this.dividendDigits = '',
    this.divisorDigits = '',
    this.quotientDigits = '',
    this.remainderDigits = '',
    this.divisionSteps = const [],
    this.isMultTable = false,
    this.spotlightRow = 1,
    this.spotlightCol = 1,
    this.spotlightExplainLine = '',
    this.setupHighlightSteps = const [],
    this.workHighlightSteps = const [],
    this.resultHighlightSteps = const [],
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

/// Pre-configured SS1 & WAEC Number Base Operation preset for 1-tap loading.
///
/// [mode] mapping:
/// - `0`: Addition (`+`, 2 or 3 terms)
/// - `1`: Subtraction (`−`, handles both `a >= b` and negative `a < b`)
/// - `2`: Multiplication (`×`, full partial products + carry details)
/// - `3`: Division (`÷`, full divisor table + authentic long-division bracket)
/// - `4`: Base-$b$ Addition & Multiplication Tables (`isMultTable`: false = `+`, true = `×`)
class NumberBaseOpPreset {
  final String chipLabel;
  final int mode;
  final String operand1;
  final String operand2;
  final String operand3;
  final int base;
  final bool isMultTable;

  const NumberBaseOpPreset({
    required this.chipLabel,
    required this.mode,
    this.operand1 = '',
    this.operand2 = '',
    this.operand3 = '',
    required this.base,
    this.isMultTable = false,
  });
}

/// Complete evaluated Number Base Operations result.
class NumberBaseOpResult {
  final int mode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final String digitKeyNote;
  final List<DivisorMultipleEntry> divisorMultiples;
  final List<List<String>> cayleyGrid; // Populated in Mode 4 (Base-b + / × Table)
  final int cayleyBase;
  final bool cayleyIsMult;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<NumberBaseOpStep> steps;
  final NumberBaseOpCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const NumberBaseOpResult({
    required this.mode,
    this.ruleRecallTitle = '',
    this.ruleRecallBody = '',
    this.digitKeyNote = '',
    this.divisorMultiples = const [],
    this.cayleyGrid = const [],
    this.cayleyBase = 5,
    this.cayleyIsMult = false,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory NumberBaseOpResult.error({
    required int mode,
    required String message,
  }) {
    return NumberBaseOpResult(
      mode: mode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const NumberBaseOpCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}