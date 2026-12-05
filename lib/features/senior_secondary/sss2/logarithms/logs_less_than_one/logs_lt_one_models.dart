/// Represents a single zero-skipped-step pedagogical card in the SS2
/// Numerical Processes (1) — Logarithms of Numbers Less Than 1 solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class LogsLtOneStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 rule/theorem recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const LogsLtOneStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// Represents a base-10 logarithm stored cleanly in Bar Notation:
/// `characteristic` (signed integer, e.g. `-3` for `\bar{3}`, `+2` for `2`)
/// plus `mantissaInt` (always non-negative `0..9999` representing `.0000` to `.9999`).
class BarLogValue {
  final int characteristic;
  final int mantissaInt; // 0..9999 representing 0.0000..0.9999

  const BarLogValue({
    required this.characteristic,
    required this.mantissaInt,
  });

  double get mantissaDecimal => mantissaInt / 10000.0;
  double get exactValue => characteristic + mantissaDecimal;

  String get mantissa4Digits => mantissaInt.toString().padLeft(4, '0');

  /// LaTeX representation with proper overline bar notation (e.g. `\bar{3}.7643`).
  String toLaTeX() {
    final String cPart = characteristic < 0
        ? '\\bar{${characteristic.abs()}}'
        : '$characteristic';
    return '$cPart.$mantissa4Digits';
  }

  /// Plain-text representation using combining overline (e.g. `3̄.7643`) for
  /// `CustomPainter` labels and tables.
  String toPlain() {
    if (characteristic < 0) {
      final String digits = characteristic.abs().toString();
      final String barred = digits.split('').map((d) => '$d\u0304').join();
      return '$barred.$mantissa4Digits';
    }
    return '$characteristic.$mantissa4Digits';
  }

  /// Explicit split form showing directed integer + positive mantissa,
  /// e.g. `(-3) + 0.7643`.
  String toSplitLaTeX() {
    final String cPart = characteristic < 0 ? '($characteristic)' : '$characteristic';
    return '$cPart + 0.$mantissa4Digits';
  }
}

/// Captures an authentic 4-Figure Logarithm or Antilogarithm Lookup Trace
/// (Row, Main Column, Mean-Difference `+D` & Bar Characteristic).
class BarFourFigureLookup {
  final bool isAntilog;
  final String inputDisplay;
  final String fourSigDigits;
  final String rowKey;
  final String colDigit;
  final String diffDigit;
  final String mainEntry;
  final int meanDiffAdd;
  final String combinedFourDigits;
  final int characteristic; // Signed integer (negative for numbers < 1)
  final String standardFormLaTeX;
  final String finalResultLaTeX;
  final String finalResultPlain;

  const BarFourFigureLookup({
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
    required this.finalResultLaTeX,
    required this.finalResultPlain,
  });
}

/// A single row in the classic WAEC two-column `Number | Log` workings table
/// supporting both positive and bar-notation characteristics.
class BarNumberLogRow {
  final String numberLaTeX;
  final String standardFormLaTeX;
  final String logLaTeX;
  final String logPlain;
  final String operationNote;
  final bool isDenominator;
  final bool isSummaryRow;

  const BarNumberLogRow({
    required this.numberLaTeX,
    this.standardFormLaTeX = '',
    required this.logLaTeX,
    required this.logPlain,
    this.operationNote = '',
    this.isDenominator = false,
    this.isSummaryRow = false,
  });
}

/// Structured anatomy of a Bar-Notation Addition or Subtraction step for
/// visual rendering on the Carry / Borrow CustomPainter Board (Mode 1).
class BarArithmeticBreakdown {
  final bool isSubtraction;
  final List<BarLogValue> operands;
  final BarLogValue result;
  final int carryOrBorrow; // +k carry for addition; -1 borrow for subtraction; 0 if none
  final String charWorkPlain; // e.g. "(-3) + (-5) + 1(carry) = -7 (7̄)"
  final String mantWorkPlain; // e.g. "0.7000 + 0.8000 = 1.5000 → write .5000, carry +1"

  const BarArithmeticBreakdown({
    required this.isSubtraction,
    required this.operands,
    required this.result,
    required this.carryOrBorrow,
    required this.charWorkPlain,
    required this.mantWorkPlain,
  });
}

/// Visual board rendering family for the Interactive Bar-Logarithm Canvas.
enum LogsLtOneVisualKind {
  barLookupBoard, // Mode 0: Standard Form A×10^-n + Bar Characteristic + 4-Fig Crosshair
  barArithmeticBoard, // Mode 1: Split Characteristic vs Positive Mantissa + Carry/Borrow Bridge
  barPipelineBoard, // Modes 2–3: Number|Log Antilog Crosshair + 1 s.f. Rough Check
}

/// Complete scene specification for the Pan & Zoom CustomPainter Board.
class LogsLtOneCanvasData {
  final int totalSteps;
  final LogsLtOneVisualKind visualKind;
  final BarFourFigureLookup? primaryLookup;
  final BarArithmeticBreakdown? arithmeticBreakdown;
  final List<BarNumberLogRow> pipelineRows;

  final String roughEstimatePlain;
  final String tableResultPlain;
  final String rounded3SfPlain;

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

  const LogsLtOneCanvasData({
    this.totalSteps = 1,
    this.visualKind = LogsLtOneVisualKind.barLookupBoard,
    this.primaryLookup,
    this.arithmeticBreakdown,
    this.pipelineRows = const [],
    this.roughEstimatePlain = '',
    this.tableResultPlain = '',
    this.rounded3SfPlain = '',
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

/// Pre-configured SS2 & WAEC preset for Logarithms of Numbers Less Than 1.
///
/// [ltMode] mapping:
/// - `0`: Log & Antilog of Numbers `< 1` (`variant`: 0 = Find log₁₀(N), 1 = Find Antilog(n̄.m))
/// - `1`: Bar-Notation Addition & Subtraction Drill
///        (`variant`: 0 = Add 2 Logs, 1 = Subtract 2 Logs, 2 = Add 3 Logs)
/// - `2`: Multiplication & Division With Numbers `< 1`
///        (`variant`: 0 = Product a × b [× c], 1 = Quotient a ÷ b)
/// - `3`: Combined Fractions With Numbers `< 1` (`(a × b) ÷ (c × d)`)
class LogsLtOnePreset {
  final String chipLabel;
  final int ltMode;
  final int variant;
  final String p1;
  final String p2;
  final String p3;
  final String p4;

  const LogsLtOnePreset({
    required this.chipLabel,
    required this.ltMode,
    this.variant = 0,
    this.p1 = '',
    this.p2 = '',
    this.p3 = '',
    this.p4 = '',
  });
}

/// Complete evaluated Logarithms of Numbers Less Than 1 result.
class LogsLtOneResult {
  final int ltMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final BarFourFigureLookup? lookupTrace;
  final BarFourFigureLookup? antilogTrace;
  final List<BarNumberLogRow> numberLogRows;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<LogsLtOneStep> steps;
  final LogsLtOneCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const LogsLtOneResult({
    required this.ltMode,
    this.ruleRecallTitle = '',
    this.ruleRecallBody = '',
    this.lookupTrace,
    this.antilogTrace,
    this.numberLogRows = const [],
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory LogsLtOneResult.error({
    required int ltMode,
    required String message,
  }) {
    return LogsLtOneResult(
      ltMode: ltMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const LogsLtOneCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}