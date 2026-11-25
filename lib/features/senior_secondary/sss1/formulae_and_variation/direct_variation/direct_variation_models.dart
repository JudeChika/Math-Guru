/// Represents a single pedagogical step in the Direct Variation solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical line via Math.tex.
class DirectVarStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const DirectVarStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual data for the Interactive Direct Variation Graph Painter (y = k * x^p).
class DirectVarCanvasData {
  final String varY;
  final String varX;
  final double kVal;
  final double powerP;
  final double shiftC; // For shifted direct variation (y + shiftC) = k * x^p -> y = k*x^p - shiftC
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

  final String bottomSummaryLaTeX;

  const DirectVarCanvasData({
    this.varY = 'y',
    this.varX = 'x',
    this.kVal = 1.0,
    this.powerP = 1.0,
    this.shiftC = 0.0,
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
    this.bottomSummaryLaTeX = '',
  });
}

/// Pre-configured practice & WAEC/JAMB examination preset for instant one-tap loading.
class DirectVarPreset {
  final String chipLabel;
  final int mode;
  // 0: Standard & Power Direct Variation (y ∝ x^p, p ∈ {1, 2, 3, 1/2, 1/3})
  // 1: Shifted Direct Variation (JAMB Standard: (y + c0) ∝ x^p)
  final String varY;
  final String varX;
  final String powerKey; // '1', '2', '3', '1/2', '1/3'
  final String shiftC; // e.g. '-3' for (x - 3) ∝ y²
  final String y1;
  final String x1;
  final String queryX;
  final String queryY;

  const DirectVarPreset({
    required this.chipLabel,
    required this.mode,
    this.varY = 'y',
    this.varX = 'x',
    this.powerKey = '1',
    this.shiftC = '0',
    required this.y1,
    required this.x1,
    this.queryX = '',
    this.queryY = '',
  });
}

/// Holds the complete evaluated results, line-by-line workings, steps, and graph plotting state.
class DirectVarResult {
  final int mode;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<DirectVarStep> steps;
  final DirectVarCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const DirectVarResult({
    required this.mode,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory DirectVarResult.error({
    required int mode,
    required String message,
  }) {
    return DirectVarResult(
      mode: mode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const DirectVarCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}