/// Represents a single pedagogical step in the Inverse Variation solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical line via Math.tex.
class InverseVarStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const InverseVarStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual data for the Interactive Inverse Variation Hyperbola Painter (y = k / x^p)
/// or Ratio-Change Summary Table.
class InverseVarCanvasData {
  final bool showGraph;
  final String varY;
  final String varX;
  final double kVal;
  final double powerP;
  final double x1;
  final double y1;
  final double? x2;
  final double? y2;

  final String headerLaTeX;
  final String subHeaderLaTeX;

  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;

  final String mainBoxLaTeX;
  final String bottomSummaryLaTeX;

  const InverseVarCanvasData({
    this.showGraph = true,
    this.varY = 'y',
    this.varX = 'x',
    this.kVal = 1.0,
    this.powerP = 1.0,
    this.x1 = 1.0,
    this.y1 = 1.0,
    this.x2,
    this.y2,
    this.headerLaTeX = '',
    this.subHeaderLaTeX = '',
    this.card1Title = '',
    this.card1LaTeX = '',
    this.card2Title = '',
    this.card2LaTeX = '',
    this.card3Title = '',
    this.card3LaTeX = '',
    this.mainBoxLaTeX = '',
    this.bottomSummaryLaTeX = '',
  });
}

/// Pre-configured practice & WAEC/JAMB examination preset for instant one-tap loading.
class InverseVarPreset {
  final String chipLabel;
  final int mode;
  // 0: Standard & Power Inverse Variation (y ∝ 1 / x^p, p ∈ {1, 2, 3, 1/2})
  // 1: Ratio Change in Inverse Variation (e.g. y ∝ 1/x², x changes in ratio a : b)
  final String varY;
  final String varX;
  final String powerKey; // '1', '2', '3', '1/2'
  final String y1;
  final String x1;
  final String queryX;
  final String queryY;

  const InverseVarPreset({
    required this.chipLabel,
    required this.mode,
    this.varY = 'y',
    this.varX = 'x',
    this.powerKey = '1',
    required this.y1,
    required this.x1,
    this.queryX = '',
    this.queryY = '',
  });
}

/// Holds the complete evaluated results, line-by-line workings, steps, and visualizer state.
class InverseVarResult {
  final int mode;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<InverseVarStep> steps;
  final InverseVarCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const InverseVarResult({
    required this.mode,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory InverseVarResult.error({
    required int mode,
    required String message,
  }) {
    return InverseVarResult(
      mode: mode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const InverseVarCanvasData(showGraph: false),
      valid: false,
      errorMessage: message,
    );
  }
}