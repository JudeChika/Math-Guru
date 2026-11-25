/// Represents a single pedagogical step in the Partial Variation solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical line via Math.tex.
class PartialVarStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const PartialVarStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual data for the Interactive Partial Variation Curve Painter.
class PartialVarCanvasData {
  final int modelType;
  // 0: y = a + b*x
  // 1: y = a + b*x^2
  // 2: y = a + b/x
  // 3: y = a*x + b*x^2
  final String varY;
  final String varX;
  final double aVal;
  final double bVal;
  final double x1;
  final double y1;
  final double x2;
  final double y2;
  final double? x3;
  final double? y3;

  final String headerLaTeX;
  final String subHeaderLaTeX;

  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;

  final String bottomSummaryLaTeX;

  const PartialVarCanvasData({
    this.modelType = 0,
    this.varY = 'y',
    this.varX = 'x',
    this.aVal = 0.0,
    this.bVal = 1.0,
    this.x1 = 1.0,
    this.y1 = 1.0,
    this.x2 = 2.0,
    this.y2 = 2.0,
    this.x3,
    this.y3,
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

/// Pre-configured practice & WAEC examination preset for instant one-tap loading.
class PartialVarPreset {
  final String chipLabel;
  final int modelType;
  // 0: y = a + bx
  // 1: y = a + bx²
  // 2: y = a + b/x
  // 3: y = ax + bx²
  final String varY;
  final String varX;
  final String x1;
  final String y1;
  final String x2;
  final String y2;
  final String queryX;
  final String queryY;
  final String breakEvenFee; // Optional unit revenue/fee for Break-Even Inequality (Mode 0)

  const PartialVarPreset({
    required this.chipLabel,
    required this.modelType,
    this.varY = 'y',
    this.varX = 'x',
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
    this.queryX = '',
    this.queryY = '',
    this.breakEvenFee = '',
  });
}

/// Holds the complete evaluated results, line-by-line workings, steps, and curve visualizer state.
class PartialVarResult {
  final int modelType;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<PartialVarStep> steps;
  final PartialVarCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const PartialVarResult({
    required this.modelType,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory PartialVarResult.error({
    required int modelType,
    required String message,
  }) {
    return PartialVarResult(
      modelType: modelType,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const PartialVarCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}