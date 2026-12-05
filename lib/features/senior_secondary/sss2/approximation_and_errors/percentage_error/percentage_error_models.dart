/// Data models for SS2 Chapter 4: Numerical Processes (2) — Approximation and
/// Errors, Subtopic 2: Percentage Error.
/// Covers Section 4.2, Fig. 4.1, Worked Examples 7–10, and all 10 exercises in
/// Exercise 4b (rounded measurement error, known true-value error, multi-precision
/// comparison, compound square/rectangle area error, and reverse percentage error)
/// with zero skipped steps.

/// Represents a single zero-skipped-step pedagogical card in the Percentage Error
/// module. Every element in [mathLinesLaTeX] is rendered on its own dedicated
/// vertical line via `Math.tex` and included in full inside Section 3
/// (Exam-Ready Solution Protocol).
class PercentageErrorStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 / formula recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const PercentageErrorStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// Visual board rendering family for the Percentage Error CustomPainter Canvas.
enum PercentageErrorVisualKind {
  fig41IntervalRulerBoard, // Mode 0 & Mode 4: Textbook Fig. 4.1 shaded range [Lower, Upper] around Measurement with ±error arrows
  trueVsMeasuredGaugeBoard, // Mode 1 & Mode 3: True Value vs. Measured Value bar comparison + signed/unsigned % error gauge
  compoundAreaErrorBoard, // Mode 2: True Square/Rectangle vs. Measured Square/Rectangle overlay showing side error & area error
}

/// Complete scene specification for the Pan & Zoom CustomPainter Board.
class PercentageErrorCanvasData {
  final int totalSteps;
  final PercentageErrorVisualKind visualKind;

  // Fig. 4.1 Interval Ruler fields (Modes 0 & 4)
  final String lowerBoundLabel; // e.g. "2.75 m"
  final String measurementLabel; // e.g. "2.8 m"
  final String upperBoundLabel; // e.g. "2.85 m"
  final String absErrorLabel; // e.g. "± 0.05 m"
  final String pctErrorBadge; // e.g. "Percentage Error = ± 1.79% (or ± 1 11/14 %)"
  final String unitLabel;

  // True vs. Measured / Reverse Error fields (Modes 1 & 3)
  final double trueNumeric;
  final double measuredNumeric;
  final String trueValueLabel; // e.g. "True: 1.75 m"
  final String measuredValueLabel; // e.g. "Measured: 1.80 m"
  final String signedErrorLabel; // e.g. "+0.05 m"
  final String pctExactAndDecLabel; // e.g. "+2 6/7 %  (≈ +2.86%)"
  final bool isOverestimate;

  // Compound Area Error fields (Mode 2)
  final double trueSide1;
  final double trueSide2;
  final double measSide1;
  final double measSide2;
  final String trueAreaLabel; // e.g. "Actual Area = 25 cm²"
  final String measAreaLabel; // e.g. "Calculated Area = 24.01 cm²"
  final String sidePctErrorLabel; // e.g. "Side % Error = −2%"
  final String areaPctErrorLabel; // e.g. "Area % Error = −3.96%"

  /// Step indices when specific layers glow deep orange during playback.
  final List<int> stage1HighlightSteps;
  final List<int> stage2HighlightSteps;
  final List<int> stage3HighlightSteps;

  // Top & Bottom LaTeX banners and 3 summary cards inside the visualizer board
  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const PercentageErrorCanvasData({
    this.totalSteps = 1,
    this.visualKind = PercentageErrorVisualKind.fig41IntervalRulerBoard,
    this.lowerBoundLabel = '',
    this.measurementLabel = '',
    this.upperBoundLabel = '',
    this.absErrorLabel = '',
    this.pctErrorBadge = '',
    this.unitLabel = '',
    this.trueNumeric = 1.0,
    this.measuredNumeric = 1.0,
    this.trueValueLabel = '',
    this.measuredValueLabel = '',
    this.signedErrorLabel = '',
    this.pctExactAndDecLabel = '',
    this.isOverestimate = true,
    this.trueSide1 = 5.0,
    this.trueSide2 = 5.0,
    this.measSide1 = 4.9,
    this.measSide2 = 4.9,
    this.trueAreaLabel = '',
    this.measAreaLabel = '',
    this.sidePctErrorLabel = '',
    this.areaPctErrorLabel = '',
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

/// Pre-configured SS2 & WAEC preset for Section 4.2: Percentage Error.
///
/// [toolMode] mapping:
/// - `0`: Rounded Measurement Error (Unknown True Value: `Error / Measurement × 100%`)
///   * `subOption = 0`: Single precision (`p1 = measurement`, `p2 = rounding unit u`)
///   * `subOption = 1`: Multi-precision comparison like Example 8 (`p1 = 400`, units `1, 10, 100`)
/// - `1`: Known True Value vs. Measured Value (`Error / True Value × 100%`, `p1 = true value`, `p2 = measured value`)
/// - `2`: Compound Area Percentage Error (Example 10 & Ex. 4b Q10: `subOption = 0` Square, `1` Rectangle)
/// - `3`: Reverse Percentage Error Solver (`subOption = 0` Given True & ±% Error → Two Measurements; `subOption = 1` Given Measured & Signed % Error → True Value)
/// - `4`: Formula Decision Guide (Measurement vs. True Value Denominator Rules)
class PercentageErrorPreset {
  final String chipLabel;
  final int toolMode;
  final int subOption;
  final String p1;
  final String p2;
  final String p3;
  final String p4;
  final String unit;

  const PercentageErrorPreset({
    required this.chipLabel,
    required this.toolMode,
    this.subOption = 0,
    this.p1 = '',
    this.p2 = '',
    this.p3 = '',
    this.p4 = '',
    this.unit = '',
  });
}

/// Complete evaluated result for Percentage Error.
class PercentageErrorResult {
  final int toolMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final List<String> givenSummaryItems;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<PercentageErrorStep> steps;
  final PercentageErrorCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const PercentageErrorResult({
    required this.toolMode,
    this.ruleRecallTitle = '',
    this.ruleRecallBody = '',
    this.givenSummaryItems = const [],
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory PercentageErrorResult.error({
    required int toolMode,
    required String message,
  }) {
    return PercentageErrorResult(
      toolMode: toolMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const PercentageErrorCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}