/// Represents a single zero-skipped-step pedagogical card in the SS1
/// Statistics (2) — Frequency Polygons solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class FreqPolygonStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 rule/formula recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const FreqPolygonStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// A single grouped class interval row with true boundaries, exact class mark
/// (midpoint), primary frequency (and optional secondary frequency for Dual
/// Comparison), and coordinate pair.
class PolygonBinRow {
  final String classLabel; // e.g. "0–9"
  final String boundaryLabel; // e.g. "−0.5–9.5" or "0–10"
  final double lowerBound; // True lower class boundary L_b
  final double upperBound; // True upper class boundary U_b
  final double width; // Exact class width w = U_b - L_b
  final double midpoint; // Exact class mark x_m = (L_b + U_b) / 2
  final double frequency1; // Series 1 frequency f1
  final double? frequency2; // Series 2 frequency f2 (Dual Comparator only)
  final double fx1; // f1 * x_m
  final double? fx2; // f2 * x_m
  final bool isModal1;
  final bool isModal2;

  const PolygonBinRow({
    required this.classLabel,
    required this.boundaryLabel,
    required this.lowerBound,
    required this.upperBound,
    required this.width,
    required this.midpoint,
    required this.frequency1,
    this.frequency2,
    required this.fx1,
    this.fx2,
    this.isModal1 = false,
    this.isModal2 = false,
  });
}

/// A plotted vertex `(x, y)` of a closed Frequency Polygon, including zero-
/// frequency closure anchors on the horizontal axis.
class PolygonVertex {
  final double x;
  final double y;
  final String coordLabel;
  final bool isAnchor; // True for zero-frequency closure points on the x-axis
  final bool isModal;

  const PolygonVertex({
    required this.x,
    required this.y,
    required this.coordLabel,
    this.isAnchor = false,
    this.isModal = false,
  });
}

/// Complete scene specification for the Interactive True-Scale Frequency
/// Polygon & Histogram Overlay Board.
class FreqPolygonCanvasData {
  final int totalSteps;
  final bool isDualSeries;
  final bool defaultShowHistogram;
  final String xAxisTitle;
  final String yAxisTitle;
  final String series1Name;
  final String series2Name;
  final double classWidth;

  final List<PolygonBinRow> bins;
  final List<PolygonVertex> series1Vertices;
  final List<PolygonVertex> series2Vertices;

  /// Step indices when specific layers spotlight during playback.
  final List<int> histogramHighlightSteps;
  final List<int> midpointHighlightSteps;
  final List<int> anchorHighlightSteps;
  final List<int> polygonHighlightSteps;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const FreqPolygonCanvasData({
    this.totalSteps = 1,
    this.isDualSeries = false,
    this.defaultShowHistogram = true,
    this.xAxisTitle = 'Class Midpoints',
    this.yAxisTitle = 'Frequency',
    this.series1Name = 'Series 1',
    this.series2Name = 'Series 2',
    this.classWidth = 10.0,
    this.bins = const [],
    this.series1Vertices = const [],
    this.series2Vertices = const [],
    this.histogramHighlightSteps = const [],
    this.midpointHighlightSteps = const [],
    this.anchorHighlightSteps = const [],
    this.polygonHighlightSteps = const [],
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

/// Pre-configured SS1 & WAEC Frequency Polygon preset for 1-tap loading.
///
/// [polyMode] mapping:
/// - `0`: Method 1 — Histogram + Frequency Polygon Overlay (`Lo-Hi:Freq` pairs)
/// - `1`: Method 2 — Direct Midpoint Coordinate Plotter (`Lo-Hi:Freq` pairs, no histogram backdrop)
/// - `2`: Raw Data → Grouped Tally Table → Frequency Polygon Pipeline (`raw numbers`, `p1=L1`, `p2=U1`)
/// - `3`: Dual Frequency Polygon Comparator (`Lo-Hi:f1:f2` pairs, `p1=Series1 Name`, `p2=Series2 Name`)
class FreqPolygonPreset {
  final String chipLabel;
  final int polyMode;
  final bool showHistogramDefault;
  final String xLabel;
  final String yLabel;
  final String dataRaw;
  final String p1;
  final String p2;
  final String typoNote;

  const FreqPolygonPreset({
    required this.chipLabel,
    required this.polyMode,
    this.showHistogramDefault = true,
    this.xLabel = 'Class Midpoint',
    this.yLabel = 'Frequency',
    this.dataRaw = '',
    this.p1 = '',
    this.p2 = '',
    this.typoNote = '',
  });
}

/// Complete evaluated Frequency Polygon result.
class FreqPolygonResult {
  final int polyMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final String typoNotice;
  final bool isDualSeries;
  final bool showTallies;
  final String series1Name;
  final String series2Name;
  final List<PolygonBinRow> bins;
  final double totalFreq1;
  final double totalFreq2;
  final double sumFx1;
  final double sumFx2;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<FreqPolygonStep> steps;
  final FreqPolygonCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const FreqPolygonResult({
    required this.polyMode,
    this.ruleRecallTitle = '',
    this.ruleRecallBody = '',
    this.typoNotice = '',
    this.isDualSeries = false,
    this.showTallies = false,
    this.series1Name = 'Series 1',
    this.series2Name = 'Series 2',
    this.bins = const [],
    this.totalFreq1 = 0.0,
    this.totalFreq2 = 0.0,
    this.sumFx1 = 0.0,
    this.sumFx2 = 0.0,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory FreqPolygonResult.error({
    required int polyMode,
    required String message,
  }) {
    return FreqPolygonResult(
      polyMode: polyMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const FreqPolygonCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}