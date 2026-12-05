/// Represents a single zero-skipped-step pedagogical card in the SS2
/// Numerical Processes (1) — Powers and Roots of Numbers Less Than 1 solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class PowersRootsLtOneStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 rule/concept recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const PowersRootsLtOneStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// Exact representation of a base-10 logarithm in Bar Notation:
/// `characteristic` (signed integer, e.g. `-4` for `\bar{4}`, `+2` for `2`)
/// plus `mantissaInt` (`0..9999` representing positive `.0000` to `.9999`).
class BarLog {
  final int characteristic;
  final int mantissaInt; // 0..9999

  const BarLog({
    required this.characteristic,
    required this.mantissaInt,
  });

  double get mantissaDecimal => mantissaInt / 10000.0;
  double get exactSignedValue => characteristic + mantissaDecimal;
  String get mantissa4Digits => mantissaInt.toString().padLeft(4, '0');

  /// LaTeX bar notation (e.g. `\bar{4}.7000` or `2.4512`).
  String toLaTeX() {
    if (characteristic < 0) {
      return '\\bar{${characteristic.abs()}}.$mantissa4Digits';
    }
    return '$characteristic.$mantissa4Digits';
  }

  /// Plain-text bar notation using Unicode combining overline (e.g. `4̄.7000`)
  /// for canvas custom painters and compact table cells.
  String toPlain() {
    if (characteristic < 0) {
      final String barred = characteristic
          .abs()
          .toString()
          .split('')
          .map((d) => '$d\u0304')
          .join();
      return '$barred.$mantissa4Digits';
    }
    return '$characteristic.$mantissa4Digits';
  }

  /// Explicit split representation: `(-4) + 0.7000`.
  String toSplitLaTeX() {
    final String cPart =
    characteristic < 0 ? '($characteristic)' : '$characteristic';
    return '$cPart + 0.$mantissa4Digits';
  }
}

/// Captures the exact algebraic & visual breakdown of multiplying or dividing
/// a Bar-Notation Logarithm (`c̄.m × k` or `c̄.m ÷ r`), including the
/// characteristic-splitting step whenever `c` is not divisible by `r`!
class BarMulDivBreakdown {
  final bool isDivision;
  final BarLog inputLog;
  final int factor; // Multiplier k (if !isDivision) or Root divisor r (if isDivision)
  final BarLog resultLog;

  // Multiplication fields
  final int mantissaCarry; // Whole units carried from mantissa * k into characteristic
  final String mantissaProductPlain;
  final String charProductPlain;

  // Division (Characteristic Splitting) fields
  final bool neededCharSplit;
  final int splitMultipleChar; // Closest multiple of r <= characteristic (e.g. -6 for -4 ÷ 3)
  final int remainderChar; // Positive remainder added to mantissa (e.g. +2)
  final String splitExpressionLaTeX; // e.g. "(\\bar{6} + 2.7000) \\div 3"
  final String splitExpressionPlain; // e.g. "(6̄ + 2.7000) ÷ 3"

  const BarMulDivBreakdown({
    required this.isDivision,
    required this.inputLog,
    required this.factor,
    required this.resultLog,
    this.mantissaCarry = 0,
    this.mantissaProductPlain = '',
    this.charProductPlain = '',
    this.neededCharSplit = false,
    this.splitMultipleChar = 0,
    this.remainderChar = 0,
    this.splitExpressionLaTeX = '',
    this.splitExpressionPlain = '',
  });
}

/// Captures an authentic 4-Figure Logarithm or Antilogarithm Table Lookup.
class PowerRootFourFigTrace {
  final bool isAntilog;
  final String inputDisplay;
  final String fourSigDigits;
  final String rowKey;
  final String colDigit;
  final String diffDigit;
  final String mainEntry;
  final int meanDiffAdd;
  final String combinedFourDigits;
  final int characteristic;
  final String standardFormLaTeX;
  final String standardFormPlain;
  final String finalDecimalPlain;

  const PowerRootFourFigTrace({
    required this.isAntilog,
    required this.inputDisplay,
    required this.fourSigDigits,
    required this.rowKey,
    required this.colDigit,
    required this.diffDigit,
    required this.mainEntry,
    required this.meanDiffAdd,
    required this.combinedFourDigits,
    required this.characteristic,
    required this.standardFormLaTeX,
    required this.standardFormPlain,
    required this.finalDecimalPlain,
  });
}

/// A single row in the WAEC two-column `Number | Bar Log` workings table.
class PowerRootTableRow {
  final String numberLaTeX;
  final String standardFormLaTeX;
  final String logLaTeX;
  final String operationNote;
  final bool isDenominator;
  final bool isSummaryRow;

  const PowerRootTableRow({
    required this.numberLaTeX,
    this.standardFormLaTeX = '',
    required this.logLaTeX,
    this.operationNote = '',
    this.isDenominator = false,
    this.isSummaryRow = false,
  });
}

/// Visual board rendering family for the Powers & Roots (< 1) Canvas.
enum PowersRootsVisualKind {
  barMulDivSplitBoard, // Mode 0: Visual Characteristic-Split & Carry Bridge Board
  powerOrRootPipelineBoard, // Modes 1 & 2: Input Log → ×k / ÷r Split → Antilog & Standard Form
  compoundRootBoard, // Mode 3: Inner Fraction Log → Outer Root Split → Final Antilog
}

/// Complete scene specification for the Pan & Zoom CustomPainter Board.
class PowersRootsCanvasData {
  final int totalSteps;
  final PowersRootsVisualKind visualKind;
  final BarMulDivBreakdown? mulDivBreakdown;
  final PowerRootFourFigTrace? antilogTrace;

  final String innerLogPlain;
  final String finalLogPlain;
  final String standardFormPlain;
  final String ordinaryDecimalPlain;
  final String rounded3SfPlain;
  final String roughCheckPlain;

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

  const PowersRootsCanvasData({
    this.totalSteps = 1,
    this.visualKind = PowersRootsVisualKind.barMulDivSplitBoard,
    this.mulDivBreakdown,
    this.antilogTrace,
    this.innerLogPlain = '',
    this.finalLogPlain = '',
    this.standardFormPlain = '',
    this.ordinaryDecimalPlain = '',
    this.rounded3SfPlain = '',
    this.roughCheckPlain = '',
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

/// Pre-configured SS2 & WAEC preset for Powers & Roots of Numbers Less Than 1.
///
/// [prMode] mapping:
/// - `0`: Bar-Notation Multiplication & Division Drill Studio (`variant`: 0 = Multiply `× k`, 1 = Divide `÷ r`)
/// - `1`: Powers of Numbers Less Than 1 (`a^k` — supports decimals `0.085` & scientific `5.375e-6`)
/// - `2`: Roots & Fractional Powers of Numbers Less Than 1 (`variant`: 0 = Root `ⁿ√a`, 1 = Fractional `a^(p/r)`)
/// - `3`: WAEC Compound Fractional Powers & Roots (`ⁿ√[(a × b) ÷ (c × d)]` or `[(a × b) ÷ (c × d)]^p`)
class PowersRootsPreset {
  final String chipLabel;
  final int prMode;
  final int variant;
  final String p1;
  final String p2;
  final String p3;
  final String p4;
  final String outerExp; // Root index r (or power p) in Mode 3

  const PowersRootsPreset({
    required this.chipLabel,
    required this.prMode,
    this.variant = 0,
    this.p1 = '',
    this.p2 = '',
    this.p3 = '',
    this.p4 = '',
    this.outerExp = '2',
  });
}

/// Complete evaluated Powers & Roots of Numbers Less Than 1 result.
class PowersRootsLtOneResult {
  final int prMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final List<PowerRootTableRow> numberLogRows;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<PowersRootsLtOneStep> steps;
  final PowersRootsCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const PowersRootsLtOneResult({
    required this.prMode,
    this.ruleRecallTitle = '',
    this.ruleRecallBody = '',
    this.numberLogRows = const [],
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory PowersRootsLtOneResult.error({
    required int prMode,
    required String message,
  }) {
    return PowersRootsLtOneResult(
      prMode: prMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const PowersRootsCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}