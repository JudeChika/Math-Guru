/// Represents a single zero-skipped-step pedagogical card in the SS1
/// Number Base Systems — Number Base Equations solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class BaseEquationStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 rule/theorem recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const BaseEquationStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// A single digit slot used to visualize Mode 1 (Missing Digit Inside Numeral)
/// and Mode 0 (Superscript x-Power Expansion).
class EquationDigitSlot {
  final String symbol; // e.g. "2", "x", "3"
  final int? numericValue; // null if unknown digit x before solving
  final int? solvedValue; // resolved digit value for x
  final int powerIndex; // 0 on rightmost digit
  final bool isUnknown;
  final String placeValueText; // e.g. "x^2" or "25"

  const EquationDigitSlot({
    required this.symbol,
    this.numericValue,
    this.solvedValue,
    required this.powerIndex,
    this.isUnknown = false,
    required this.placeValueText,
  });
}

/// Visual board rendering style for the Interactive Number Base Equations Canvas.
enum BaseEquationVisualKind {
  unknownBaseValidityBoard, // Mode 0: Equation + Root Validity Number Line (x > maxDigit)
  missingDigitSlotBoard, // Mode 1: Place-value slot tiles + Valid Digit Window [minD..b-1]
  linearBalanceBoard, // Mode 2: Base b → Base 10 Balance → Solved x (Base 10 & Base b)
  simultaneousCheckBoard, // Mode 3: 2x2 Base System + (x, y) Base-10/Base-b Checkboard
}

/// Complete scene specification for the Pan & Zoom CustomPainter Board.
class BaseEquationCanvasData {
  final int totalSteps;
  final BaseEquationVisualKind visualKind;
  final int workBase;
  final List<EquationDigitSlot> digitSlots;

  // Mode 0 (Unknown Base x) validity number-line parameters
  final int maxDigitFound;
  final int minAllowedBase;
  final int? solvedBaseX;
  final double? rejectedRoot;
  final String equationPlainText;

  // Mode 1 (Missing Digit) window parameters
  final int minAllowedDigit; // 1 if x is leading digit, 0 otherwise
  final int maxAllowedDigit; // workBase - 1
  final int? solvedDigitX;

  // Mode 2 & 3 balance & checkboard summaries
  final String lhsEquationLine1;
  final String lhsEquationLine2;
  final String base10SummaryLine;
  final String baseBSummaryLine;
  final String verificationLine;

  /// Step indices when specific layers spotlight in deep orange during playback.
  final List<int> setupHighlightSteps;
  final List<int> solveHighlightSteps;
  final List<int> validityHighlightSteps;
  final List<int> verifyHighlightSteps;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const BaseEquationCanvasData({
    this.totalSteps = 1,
    this.visualKind = BaseEquationVisualKind.unknownBaseValidityBoard,
    this.workBase = 10,
    this.digitSlots = const [],
    this.maxDigitFound = 1,
    this.minAllowedBase = 2,
    this.solvedBaseX,
    this.rejectedRoot,
    this.equationPlainText = '',
    this.minAllowedDigit = 0,
    this.maxAllowedDigit = 9,
    this.solvedDigitX,
    this.lhsEquationLine1 = '',
    this.lhsEquationLine2 = '',
    this.base10SummaryLine = '',
    this.baseBSummaryLine = '',
    this.verificationLine = '',
    this.setupHighlightSteps = const [],
    this.solveHighlightSteps = const [],
    this.validityHighlightSteps = const [],
    this.verifyHighlightSteps = const [],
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

/// Pre-configured SS1, WAEC & JAMB Number Base Equation preset for 1-tap loading.
///
/// [eqMode] mapping:
/// - `0`: Unknown Base `x` Equation (`lhs1_x [± lhs2_x] = rhs_{rhsBase}`)
///        Supports Linear, Quadratic, and Cubic/Higher-Degree base equations!
/// - `1`: Missing Digit `x` Inside a Numeral (`lhsPattern_{base1} = rhs_{base2}`)
///        Enforces `0 <= x < base1` AND `x != 0` when `x` is the leading digit!
/// - `2`: Linear Equation in Base `b` (`a · x ± c = d`, solved in Base 10 & Base `b`)
/// - `3`: Simultaneous Equations in Number Bases (`a1·x + b1·y = c1`, `a2·x + b2·y = c2`)
class BaseEquationPreset {
  final String chipLabel;
  final int eqMode;
  final int base1; // Mode 0: unused/10; Mode 1: LHS base; Mode 2/3: equation base b
  final int base2; // Mode 0/1: RHS base (default 10)
  final bool coeffsInBaseB; // Mode 2/3: false = coeffs in Base 10, RHS/const in Base b; true = all in Base b
  final String p1;
  final String p2;
  final String p3;
  final String p4;
  final String p5;
  final String p6;
  final bool isSubtractOp; // Mode 0: optional 2nd term sign; Mode 2: ± sign

  const BaseEquationPreset({
    required this.chipLabel,
    required this.eqMode,
    this.base1 = 5,
    this.base2 = 10,
    this.coeffsInBaseB = false,
    this.p1 = '',
    this.p2 = '',
    this.p3 = '',
    this.p4 = '',
    this.p5 = '',
    this.p6 = '',
    this.isSubtractOp = false,
  });
}

/// Complete evaluated Number Base Equations result.
class BaseEquationResult {
  final int eqMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<BaseEquationStep> steps;
  final BaseEquationCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const BaseEquationResult({
    required this.eqMode,
    this.ruleRecallTitle = '',
    this.ruleRecallBody = '',
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory BaseEquationResult.error({
    required int eqMode,
    required String message,
  }) {
    return BaseEquationResult(
      eqMode: eqMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const BaseEquationCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}