/// Represents a single zero-skipped-step pedagogical card in the SS1
/// Statistics (2) — Pie Chart solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class PieChartStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 rule/formula recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const PieChartStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// A single sector slice in a Pie Chart, storing its frequency/percentage,
/// algebraic expression (if any), exact central angle, cumulative protractor
/// boundary angles, and real-world quantity/monetary value.
class PieSectorData {
  final int index;
  final String label;
  final String rawInputExpr; // e.g. "34", "25%", "2x - 24", "x", "Ratio 2"
  final double? frequencyOrAmount; // Real count or monetary value (if applicable)
  final double percentage; // Exact percentage out of 100%
  final double angleDeg; // Exact central angle in degrees
  final double startAngleDeg; // Cumulative protractor start angle [0, 360)
  final double endAngleDeg; // Cumulative protractor end angle (0, 360]
  final String workingLaTeX; // Step-by-step calculation LaTeX for this slice
  final bool isHighlight; // Spotlighted slice (unknown, target, or modal)

  const PieSectorData({
    required this.index,
    required this.label,
    required this.rawInputExpr,
    this.frequencyOrAmount,
    required this.percentage,
    required this.angleDeg,
    required this.startAngleDeg,
    required this.endAngleDeg,
    required this.workingLaTeX,
    this.isHighlight = false,
  });
}

/// Complete scene specification for the Interactive 1:1 Protractor-Rim Pie Chart Board.
class PieChartCanvasData {
  final int totalSteps;
  final String chartTitle;
  final List<PieSectorData> sectors;
  final double? grandTotalAmount;
  final String amountPrefix; // e.g. "₦" or ""
  final bool showValuesInSlices;

  /// Default highlighted sector index (-1 = none exploded unless tapped).
  final int defaultExplodedIndex;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const PieChartCanvasData({
    this.totalSteps = 1,
    this.chartTitle = 'Pie Chart',
    this.sectors = const [],
    this.grandTotalAmount,
    this.amountPrefix = '',
    this.showValuesInSlices = false,
    this.defaultExplodedIndex = -1,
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

/// Pre-configured SS1, WAEC & JAMB Pie Chart preset for instant 1-tap loading.
///
/// [pieMode] mapping:
/// - `0`: Frequency-to-Pie-Chart Builder (`Category:Freq` pairs + optional highlight label)
/// - `1`: Percentage-to-Pie-Chart & Real-Value Expenditure Solver (`Item:%` pairs + optional Total Amount)
/// - `2`: Reverse Pie-Chart Interpreter (Angles → Exact Counts & Percentages)
///        `variant`: 0 = Given Total Quantity T + Sector Angles (one optional missing `x`),
///                   1 = Given One Known Slice Count n_k + Sector Angles
/// - `3`: Algebraic Linear-Angle Pie-Chart Solver (`Label:ax+b` expressions + optional Total T)
/// - `4`: Remaining-Angles Ratio Pie-Chart Solver (Known Angles + Remaining Ratio e.g. `2:1`)
class PieChartPreset {
  final String chipLabel;
  final int pieMode;
  final int variant;
  final String chartTitle;
  final String dataRaw;
  final String p1; // Mode 0: optional highlight cat; Mode 1/2/3: Total T; Mode 4: Ratio e.g. "2:1"
  final String p2; // Mode 1: currency prefix; Mode 2 v1: known slice label; Mode 3: target label
  final String p3; // Mode 2 v1: known slice count
  final String typoNote;

  const PieChartPreset({
    required this.chipLabel,
    required this.pieMode,
    this.variant = 0,
    this.chartTitle = 'Pie Chart',
    this.dataRaw = '',
    this.p1 = '',
    this.p2 = '',
    this.p3 = '',
    this.typoNote = '',
  });
}

/// Complete evaluated Pie Chart result.
class PieChartResult {
  final int pieMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final String typoNotice;
  final List<PieSectorData> sectors;
  final bool showAmountColumn;
  final String amountPrefix;
  final double? grandTotalAmount;
  final double sumAnglesDeg;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<PieChartStep> steps;
  final PieChartCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const PieChartResult({
    required this.pieMode,
    this.ruleRecallTitle = '',
    this.ruleRecallBody = '',
    this.typoNotice = '',
    this.sectors = const [],
    this.showAmountColumn = false,
    this.amountPrefix = '',
    this.grandTotalAmount,
    this.sumAnglesDeg = 360.0,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory PieChartResult.error({
    required int pieMode,
    required String message,
  }) {
    return PieChartResult(
      pieMode: pieMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const PieChartCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}