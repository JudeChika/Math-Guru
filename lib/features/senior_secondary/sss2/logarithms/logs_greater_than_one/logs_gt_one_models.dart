/// Represents a single zero-skipped-step pedagogical card in the SS2
/// Numerical Processes (1) — Logarithms of Numbers Greater Than 1 solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class LogsGtOneStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 rule/theorem recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const LogsGtOneStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// Captures an authentic 4-Figure Table Lookup (Logarithm or Antilogarithm)
/// showing the exact Row, Main Column, and Mean-Difference (+D) addition.
class FourFigureLookupTrace {
  final bool isAntilog;
  final String inputDisplay; // e.g. "76.7" or "0.4684"
  final String fourSigDigits; // e.g. "7670" or "4684"
  final String rowKey; // First 2 digits e.g. "76" or ".46"
  final String colDigit; // 3rd digit e.g. "7" or "8"
  final String diffDigit; // 4th digit e.g. "0" or "4"
  final String mainEntry; // 4-digit table entry e.g. "8848" or "2938"
  final int meanDiffAdd; // Mean difference value added e.g. 0 or 3
  final String combinedFourDigits; // e.g. "8848" or "2941"
  final int characteristic; // Integer characteristic n >= 0
  final String standardFormLaTeX; // e.g. "7.67 \\times 10^{1}"
  final String finalResultLaTeX; // e.g. "1.8848" or "2941"

  const FourFigureLookupTrace({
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
  });
}

/// A single row in the classic WAEC two-column `Number | Log` workings table.
class NumberLogTableRow {
  final String numberLaTeX; // e.g. "76.7" or "\\sqrt[5]{40\\,000}"
  final String standardFormLaTeX; // e.g. "7.67 \\times 10^{1}"
  final String baseLogText; // e.g. "1.8848"
  final String operationNote; // e.g. "× 1", "× 3", "÷ 5", "Numerator Sum"
  final String resultingLogText; // e.g. "1.8848" or "0.9204"
  final bool isDenominator;
  final bool isSummaryRow;

  const NumberLogTableRow({
    required this.numberLaTeX,
    this.standardFormLaTeX = '',
    required this.baseLogText,
    this.operationNote = '',
    required this.resultingLogText,
    this.isDenominator = false,
    this.isSummaryRow = false,
  });
}

/// Visual board rendering family for the Interactive Logarithm Canvas.
enum LogsGtOneVisualKind {
  lookupAnatomyBoard, // Mode 0: Characteristic + 4-Figure Table Crosshair (Row, Col, +Diff)
  numberLogPipelineBoard, // Modes 1–3: Visual Number|Log Pipeline + 1 s.f. Rough-Check Scale
}

/// Complete scene specification for the Pan & Zoom CustomPainter Board.
class LogsGtOneCanvasData {
  final int totalSteps;
  final LogsGtOneVisualKind visualKind;
  final FourFigureLookupTrace? primaryLookup;
  final List<NumberLogTableRow> pipelineRows;

  // Rough estimation sanity check (1 s.f.) vs 4-figure table result
  final String roughEstimateLaTeX;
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

  const LogsGtOneCanvasData({
    this.totalSteps = 1,
    this.visualKind = LogsGtOneVisualKind.lookupAnatomyBoard,
    this.primaryLookup,
    this.pipelineRows = const [],
    this.roughEstimateLaTeX = '',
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

/// Pre-configured SS2 & WAEC Logarithm preset for instant 1-tap loading.
///
/// [logMode] mapping:
/// - `0`: Single Number Log & Antilog Explorer (`variant`: 0 = Find log₁₀ N, 1 = Find Antilog L)
/// - `1`: Multiplication & Division Using Log Tables
///        (`variant`: 0 = Product a × b, 1 = Quotient a ÷ b, 2 = Combined (a × b) ÷ c)
/// - `2`: Powers & Roots Using Log Tables
///        (`variant`: 0 = Power a^p, 1 = Root ⁿ√a, 2 = Fractional Power a^(p/r))
/// - `3`: Compound Powers, Roots, Multiplication & Division Evaluator
///        `((a^p1 × b^p2) ÷ (c^p3 × d^p4))`
class LogsGtOnePreset {
  final String chipLabel;
  final int logMode;
  final int variant;
  final String p1;
  final String p2;
  final String p3;
  final String p4;
  final String e1;
  final String e2;
  final String e3;
  final String e4;

  const LogsGtOnePreset({
    required this.chipLabel,
    required this.logMode,
    this.variant = 0,
    this.p1 = '',
    this.p2 = '',
    this.p3 = '',
    this.p4 = '',
    this.e1 = '1',
    this.e2 = '1',
    this.e3 = '1',
    this.e4 = '1',
  });
}

/// Complete evaluated Logarithms of Numbers Greater Than 1 result.
class LogsGtOneResult {
  final int logMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final FourFigureLookupTrace? lookupTrace;
  final FourFigureLookupTrace? antilogTrace;
  final List<NumberLogTableRow> numberLogRows;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<LogsGtOneStep> steps;
  final LogsGtOneCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const LogsGtOneResult({
    required this.logMode,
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

  factory LogsGtOneResult.error({
    required int logMode,
    required String message,
  }) {
    return LogsGtOneResult(
      logMode: logMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const LogsGtOneCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}