/// Represents a single zero-skipped-step pedagogical card in the SS1
/// Statistics (1) — Graphical Representation of Data solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class GraphRepStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 rule/formula recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const GraphRepStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// A single discrete category/value bar or line-graph stem (Modes 0 & 1).
class DiscreteChartItem {
  final String label;
  final double? numericValue; // Non-null for numeric categories like % marks or ages
  final double frequency;
  final bool isModal;
  final bool isQueryMatch;

  const DiscreteChartItem({
    required this.label,
    this.numericValue,
    required this.frequency,
    this.isModal = false,
    this.isQueryMatch = false,
  });
}

/// A single continuous class bar for Equal-Width or Unequal-Width Histograms
/// (Modes 2 & 3).
class HistogramBinData {
  final String classLabel; // e.g. "45–49" or "20–39"
  final String boundaryLabel; // e.g. "44.5–49.5" or "19.5–39.5"
  final double lowerBound; // True lower class boundary L_b
  final double upperBound; // True upper class boundary U_b
  final double width; // Exact class width w = U_b - L_b
  final double midpoint; // Class mark x_m = (L_b + U_b) / 2
  final double frequency; // Exact frequency f
  final double frequencyDensity; // FD = f / w (bar height for unequal-width histograms)
  final bool isModal;
  final bool isQueryMatch;

  const HistogramBinData({
    required this.classLabel,
    required this.boundaryLabel,
    required this.lowerBound,
    required this.upperBound,
    required this.width,
    required this.midpoint,
    required this.frequency,
    required this.frequencyDensity,
    this.isModal = false,
    this.isQueryMatch = false,
  });
}

/// A single row in the overflow-safe Bar Chart vs. Histogram Comparison Table
/// (Mode 4 — Objective 5).
class ChartComparisonRow {
  final String feature;
  final String barChartRule;
  final String histogramRule;

  const ChartComparisonRow({
    required this.feature,
    required this.barChartRule,
    required this.histogramRule,
  });
}

/// Visual chart type rendered on the True-Scale Graph-Paper Board.
enum GraphRepVisualKind {
  verticalLineGraph, // Crisp vertical stems from 0 (optional connected trend line)
  horizontalLineGraph, // Crisp horizontal stems from 0
  verticalBarChart, // Equal-width discrete bars with equal gaps
  horizontalBarChart, // Horizontal discrete bars with equal gaps
  equalHistogram, // Touching bars on true class boundaries, height = frequency
  unequalHistogram, // Touching bars with proportional widths, height = frequency density
  barVsHistogramComparator, // Split-canvas visual comparison (Discrete vs. Continuous)
}

/// Complete scene specification for the Interactive Graph-Paper Chart Board.
class GraphRepCanvasData {
  final int totalSteps;
  final GraphRepVisualKind visualKind;
  final String xAxisTitle;
  final String yAxisTitle;
  final bool connectTrendLine; // Mode 0 option: connect line-graph tips
  final bool showMidpoints; // Mode 2/3 option: label class midpoints

  final List<DiscreteChartItem> discreteItems;
  final List<HistogramBinData> histogramBins;

  final double totalFrequency;
  final String queryLegendText;

  /// Step indices when specific layers spotlight in deep orange / green.
  final List<int> modalHighlightSteps;
  final List<int> queryHighlightSteps;
  final List<int> boundaryHighlightSteps;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const GraphRepCanvasData({
    this.totalSteps = 1,
    this.visualKind = GraphRepVisualKind.verticalBarChart,
    this.xAxisTitle = 'Category',
    this.yAxisTitle = 'Frequency',
    this.connectTrendLine = false,
    this.showMidpoints = false,
    this.discreteItems = const [],
    this.histogramBins = const [],
    this.totalFrequency = 0.0,
    this.queryLegendText = '',
    this.modalHighlightSteps = const [],
    this.queryHighlightSteps = const [],
    this.boundaryHighlightSteps = const [],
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

/// Pre-configured SS1, WAEC & JAMB Graphical Representation preset for 1-tap loading.
///
/// [chartMode] mapping:
/// - `0`: Vertical & Horizontal Line Graph Plotter
///        `variant`: 0 = Vertical Line Graph, 1 = Horizontal Line Graph
/// - `1`: Vertical & Horizontal Bar Chart Studio + WAEC Read-Off Analytics
///        `variant`: 0 = Vertical Bar Chart, 1 = Horizontal Bar Chart
/// - `2`: Equal-Width Histogram Plotter (True Class Boundaries)
///        `variant`: 0 = Pre-Grouped `Lo-Hi:Freq` Table, 1 = Raw Data + First Interval (`p1=L1, p2=U1`)
/// - `3`: Unequal-Width Frequency-Density Histogram Studio (Objective 4)
/// - `4`: Bar Chart vs. Histogram Visual Comparator (Objective 5)
class GraphRepPreset {
  final String chipLabel;
  final int chartMode;
  final int variant;
  final bool connectTrendLine;
  final String xLabel;
  final String yLabel;
  final String dataRaw;
  final String p1; // Mode 1/2: optional query (e.g. ">= 50" or "35-50" or "> 40"); Mode 2 raw: L1
  final String p2; // Mode 2 raw: U1; Mode 1: optional second query (e.g. "35-50")
  final String typoNote;

  const GraphRepPreset({
    required this.chipLabel,
    required this.chartMode,
    this.variant = 0,
    this.connectTrendLine = false,
    this.xLabel = 'Category',
    this.yLabel = 'Frequency',
    this.dataRaw = '',
    this.p1 = '',
    this.p2 = '',
    this.typoNote = '',
  });
}

/// Complete evaluated Graphical Representation result.
class GraphRepResult {
  final int chartMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final String typoNotice;
  final List<DiscreteChartItem> discreteTable;
  final List<HistogramBinData> histogramTable;
  final bool showFrequencyDensityCol;
  final List<ChartComparisonRow> comparisonRows;
  final double totalFrequency;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<GraphRepStep> steps;
  final GraphRepCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const GraphRepResult({
    required this.chartMode,
    this.ruleRecallTitle = '',
    this.ruleRecallBody = '',
    this.typoNotice = '',
    this.discreteTable = const [],
    this.histogramTable = const [],
    this.showFrequencyDensityCol = false,
    this.comparisonRows = const [],
    this.totalFrequency = 0.0,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory GraphRepResult.error({
    required int chartMode,
    required String message,
  }) {
    return GraphRepResult(
      chartMode: chartMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const GraphRepCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}