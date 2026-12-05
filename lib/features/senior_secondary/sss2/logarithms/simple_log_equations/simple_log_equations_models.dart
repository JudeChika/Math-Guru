/// Represents a single zero-skipped-step pedagogical card in the SS2
/// Numerical Processes (1) — Solving Simple Logarithmic Equations solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class SimpleLogEqStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 rule/theorem recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const SimpleLogEqStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// Captures an authentic 4-Figure Table Lookup used in Mode 3
/// (`log₁₀ N = n` or `log₁₀ n = L`).
class LogEqFourFigTrace {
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
  final String finalResultLaTeX;
  final String finalResultPlain;

  const LogEqFourFigTrace({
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
    required this.finalResultLaTeX,
    required this.finalResultPlain,
  });
}

/// Visual board rendering family for the Index ↔ Logarithm Seesaw & Table Canvas.
enum SimpleLogEqVisualKind {
  indexLogBridgeBoard, // Modes 0, 1 & 2: Visual Seesaw mapping Base, Number & Exponent
  base10TableEqBoard, // Mode 3: 4-Figure Table Crosshair + Standard Form Bridge
}

/// Complete scene specification for the Pan & Zoom CustomPainter Board.
class SimpleLogEqCanvasData {
  final int totalSteps;
  final SimpleLogEqVisualKind visualKind;

  // Modes 0, 1 & 2: Index <-> Logarithm Seesaw Bridge parameters
  // Unknown role: 0 = Base x (log_x N = b), 1 = Number x (log_a x = b), 2 = Exponent x (log_a N = x)
  final int unknownRole;
  final String baseDisplayPlain;
  final String numberDisplayPlain;
  final String exponentDisplayPlain;
  final String logFormPlain; // e.g. "log_x(32) = 5"
  final String indexFormPlain; // e.g. "x⁵ = 32"
  final String bridgeActionPlain; // e.g. "Take 5th root: x = ⁵√32 = 2"
  final String solvedXPlain; // e.g. "x = 2"
  final String domainRulePlain; // e.g. "Valid Base: x > 0 and x ≠ 1 ✓"

  // Mode 3: 4-Figure Table Equation parameters
  final LogEqFourFigTrace? tableTrace;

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

  const SimpleLogEqCanvasData({
    this.totalSteps = 1,
    this.visualKind = SimpleLogEqVisualKind.indexLogBridgeBoard,
    this.unknownRole = 0,
    this.baseDisplayPlain = 'x',
    this.numberDisplayPlain = '32',
    this.exponentDisplayPlain = '5',
    this.logFormPlain = '',
    this.indexFormPlain = '',
    this.bridgeActionPlain = '',
    this.solvedXPlain = '',
    this.domainRulePlain = '',
    this.tableTrace,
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

/// Pre-configured SS2 & WAEC preset for Solving Simple Logarithmic Equations.
///
/// [eqMode] mapping:
/// - `0`: Find Unknown Base `x` (`log_x N = b → x^b = N`, `p1 = N`, `p2 = b`)
/// - `1`: Find Unknown Number / Argument `x` (`log_a x = b → x = a^b`, `p1 = a`, `p2 = b`)
/// - `2`: Evaluate Logarithm Value `x` (`log_a N = x → a^x = N`, `p1 = a`, `p2 = N`)
/// - `3`: Base-10 Log & Antilog Table Equations (`variant`: 0 = `log₁₀ N = n`, 1 = `log₁₀ n = L`)
class SimpleLogEqPreset {
  final String chipLabel;
  final int eqMode;
  final int variant;
  final String p1;
  final String p2;

  const SimpleLogEqPreset({
    required this.chipLabel,
    required this.eqMode,
    this.variant = 0,
    required this.p1,
    this.p2 = '',
  });
}

/// Complete evaluated Simple Logarithmic Equations result.
class SimpleLogEqResult {
  final int eqMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<SimpleLogEqStep> steps;
  final SimpleLogEqCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const SimpleLogEqResult({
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

  factory SimpleLogEqResult.error({
    required int eqMode,
    required String message,
  }) {
    return SimpleLogEqResult(
      eqMode: eqMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const SimpleLogEqCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}