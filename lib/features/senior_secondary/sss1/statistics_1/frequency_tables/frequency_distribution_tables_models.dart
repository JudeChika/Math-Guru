/// Represents a single zero-skipped-step pedagogical card in the SS1
/// Statistics (1) — Frequency Tables solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class FreqTableStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 rule/formula recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const FreqTableStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// A single row inside an Ungrouped or Grouped Frequency Table.
class FreqTableRowData {
  final String label; // Outcome "4" or Class Interval "45–49"
  final String boundaryLabel; // True Class Boundary "44.5–49.5" (empty if ungrouped)
  final double midpoint; // Value x (ungrouped) or Class Mark x_m (grouped)
  final int frequency; // Exact integer frequency f (used for authentic 5-bundle tallies!)
  final String rawFreqExpr; // Original expression e.g. "2x", "k", or "7"
  final int cumulativeFreq; // Running cumulative frequency
  final double fxProduct; // f * x (or f * x_m)
  final bool isModal; // Highest frequency row
  final bool isSolvedUnknown; // Row containing solved algebraic unknown x or k
  final bool isQueryMatch; // Row matching threshold / pass / fail query

  const FreqTableRowData({
    required this.label,
    this.boundaryLabel = '',
    required this.midpoint,
    required this.frequency,
    this.rawFreqExpr = '',
    required this.cumulativeFreq,
    required this.fxProduct,
    this.isModal = false,
    this.isSolvedUnknown = false,
    this.isQueryMatch = false,
  });
}

/// Visual board style rendered on the Interactive Frequency Table Canvas.
enum FreqTableVisualKind {
  ungroupedOverview, // Discrete vertical stems/bars with modal spotlight
  groupedOverview, // Touching class-boundary bars with boundary ticks & midpoints
  algebraicMissing, // Highlights the solved unknown frequency bar(s) in deep orange
  thresholdAnalytics, // Highlights qualifying pass/fail/probability bars in emerald green
}

/// Complete scene specification for the Interactive Frequency Distribution Board.
class FreqTableCanvasData {
  final int totalSteps;
  final FreqTableVisualKind visualKind;
  final String dataLabel;
  final bool isGrouped;
  final List<FreqTableRowData> rows;
  final int totalFrequency;
  final double sumFx;
  final double meanVal;
  final String queryLegendText;

  /// Step indices when specific layers glow deep orange during playback.
  final List<int> modalHighlightSteps;
  final List<int> unknownHighlightSteps;
  final List<int> queryHighlightSteps;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const FreqTableCanvasData({
    this.totalSteps = 1,
    this.visualKind = FreqTableVisualKind.ungroupedOverview,
    this.dataLabel = 'Scores',
    this.isGrouped = false,
    this.rows = const [],
    this.totalFrequency = 0,
    this.sumFx = 0.0,
    this.meanVal = 0.0,
    this.queryLegendText = '',
    this.modalHighlightSteps = const [],
    this.unknownHighlightSteps = const [],
    this.queryHighlightSteps = const [],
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

/// Pre-configured SS1, WAEC & JAMB Frequency Table preset for 1-tap loading.
///
/// [tableMode] mapping:
/// - `0`: Ungrouped Tally & Frequency Table Builder (Raw Data → Tallies, f, Mode, Median, Mean)
/// - `1`: Grouped Frequency Table, Class Boundaries & Midpoints Builder (Raw Data + First Interval L1, U1)
/// - `2`: Algebraic Missing-Frequency Solver — Given Total Σf (e.g. 20, 2x, 60, 40, x, 50; N = 260)
/// - `3`: Algebraic Missing-Frequency Solver — Given Mean x̄ (e.g. Table 19.13 with k at score 5; Mean = 6)
/// - `4`: Frequency Table Analytics Calculator (Pre-built Score:Freq pairs + Pass/Fail & Mean/Median/Mode)
class FreqTablePreset {
  final String chipLabel;
  final int tableMode;
  final String dataLabel;
  final String rawOrPairs;
  final String p1; // Mode 1: lower limit L1; Mode 2: total N; Mode 3: given mean; Mode 4: pass mark
  final String p2; // Mode 1: upper limit U1; Mode 2/3: query threshold (e.g. ">=4" or "<6")
  final String typoNote;

  const FreqTablePreset({
    required this.chipLabel,
    required this.tableMode,
    this.dataLabel = 'Scores',
    this.rawOrPairs = '',
    this.p1 = '',
    this.p2 = '',
    this.typoNote = '',
  });
}

/// Complete evaluated Frequency Tables result.
class FreqTableResult {
  final int tableMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final String typoNotice;
  final bool isGrouped;
  final bool showTallies;
  final List<FreqTableRowData> tableRows;
  final int totalFrequency;
  final double sumFx;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<FreqTableStep> steps;
  final FreqTableCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const FreqTableResult({
    required this.tableMode,
    this.ruleRecallTitle = '',
    this.ruleRecallBody = '',
    this.typoNotice = '',
    this.isGrouped = false,
    this.showTallies = true,
    this.tableRows = const [],
    this.totalFrequency = 0,
    this.sumFx = 0.0,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory FreqTableResult.error({
    required int tableMode,
    required String message,
  }) {
    return FreqTableResult(
      tableMode: tableMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const FreqTableCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}