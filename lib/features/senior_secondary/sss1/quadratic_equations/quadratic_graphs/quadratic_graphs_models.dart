/// Represents a single pedagogical step in the Graphs of Quadratic Equations solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical line via Math.tex.
class QuadGraphStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const QuadGraphStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates all curve, table, vertex, root, related-line, and inequality data
/// for the Interactive Millimetre Graph Paper Painter.
class QuadGraphCanvasData {
  final double a;
  final double b;
  final double c;
  final double xMin;
  final double xMax;
  final List<({double x, double y})> tablePoints;

  final double axisOfSymmetry;
  final double vertexY;
  final List<double> roots; // 0, 1 (coincident), or 2 distinct real roots

  // Optional y = queryY horizontal readout
  final double? queryY;
  final List<double> queryYIntersections;

  // Optional Related Equation line: y = relLineM * x + relLineK
  final bool hasRelatedLine;
  final double relLineM;
  final double relLineK;
  final String relLineLabelPlain;
  final List<({double x, double y})> relIntersections;

  // Optional Inequality highlight: 0 = none, 1 = y > 0, 2 = y < 0
  final int inequalityMode;

  final String recommendedScaleNote;
  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const QuadGraphCanvasData({
    this.a = 1.0,
    this.b = 0.0,
    this.c = 0.0,
    this.xMin = -3.0,
    this.xMax = 3.0,
    this.tablePoints = const [],
    this.axisOfSymmetry = 0.0,
    this.vertexY = 0.0,
    this.roots = const [],
    this.queryY,
    this.queryYIntersections = const [],
    this.hasRelatedLine = false,
    this.relLineM = 0.0,
    this.relLineK = 0.0,
    this.relLineLabelPlain = '',
    this.relIntersections = const [],
    this.inequalityMode = 0,
    this.recommendedScaleNote = '',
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

/// Pre-configured SS1 & WAEC graph examination preset for instant one-tap loading.
class QuadGraphPreset {
  final String chipLabel;
  final String a;
  final String signB;
  final String b;
  final String signC;
  final String c;
  // Optional WAEC rearranged form: y + yShift = ... (e.g. y - 1 = 4x - x² -> yShift: "-1")
  final String yShift;
  final String xFrom;
  final String xTo;
  final String stepSize; // "1" or "0.5"
  final String queryY;
  // Optional related equation: relA*x² + relB*x + relC = 0
  final String relA;
  final String relSignB;
  final String relB;
  final String relSignC;
  final String relC;
  final int inequalityMode; // 0: None, 1: y > 0, 2: y < 0

  const QuadGraphPreset({
    required this.chipLabel,
    required this.a,
    this.signB = '+',
    required this.b,
    this.signC = '+',
    required this.c,
    this.yShift = '',
    required this.xFrom,
    required this.xTo,
    this.stepSize = '1',
    this.queryY = '',
    this.relA = '',
    this.relSignB = '+',
    this.relB = '',
    this.relSignC = '+',
    this.relC = '',
    this.inequalityMode = 0,
  });
}

/// Holds the complete evaluated results, table of values, line-by-line workings, steps, and graph data.
class QuadGraphResult {
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<QuadGraphStep> steps;
  final QuadGraphCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const QuadGraphResult({
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory QuadGraphResult.error({required String message}) {
    return QuadGraphResult(
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const QuadGraphCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}