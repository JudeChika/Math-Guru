/// Represents a single pedagogical step in the Difference of Two Squares solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical line via Math.tex.
class DiffSquaresStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const DiffSquaresStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual data for the Interactive Geometric Cut-and-Rearrange Area Tile Diagram
/// illustrating why A² − B² = (A − B)(A + B).
class DiffSquaresCanvasData {
  final bool showAreaDiagram;
  final String labelAPlain;
  final String labelBPlain;
  final String factoredPlain;

  final String headerLaTeX;
  final String subHeaderLaTeX;

  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;

  final String fallbackBoxLaTeX;
  final String bottomSummaryLaTeX;

  const DiffSquaresCanvasData({
    this.showAreaDiagram = true,
    this.labelAPlain = 'A',
    this.labelBPlain = 'B',
    this.factoredPlain = '(A − B)(A + B)',
    this.headerLaTeX = '',
    this.subHeaderLaTeX = '',
    this.card1Title = '',
    this.card1LaTeX = '',
    this.card2Title = '',
    this.card2LaTeX = '',
    this.card3Title = '',
    this.card3LaTeX = '',
    this.fallbackBoxLaTeX = '',
    this.bottomSummaryLaTeX = '',
  });
}

/// Pre-configured SS1 & WAEC examination preset for instant one-tap loading.
class DiffSquaresPreset {
  final String chipLabel;
  final bool isEquation; // false: Factorise, true: Solve Equation
  final int shapeType;
  // 0: Standard Term² − Term² (e.g. b² − 121, 36x² − 225, 3y² − 75, 4/25 u² − 1/9, 27p² − 3q², 121 − 25b²)
  // 1: Bracket First (e.g. (x + y)² − 9)
  // 2: Constant First − Bracket² (e.g. 100 − (2a − 3b)²)
  final String leftCoeff;
  final String leftVar; // e.g. "b", "x", "u", "pq", "" for pure constant
  final String midSign; // '-' (valid) or '+' (triggers Sum of Squares guardrail!)
  final String rightCoeff;
  final String rightVar; // e.g. "", "b", "q", "c", "pq"
  // For shapes 1 & 2 (Bracketed binomial: p·v1 ± q·v2)
  final String brP;
  final String brV1;
  final String brSign;
  final String brQ;
  final String brV2;
  // Optional equation display as LHS = RHS (e.g. 169 = a² or 4x² = 25)
  final bool isLhsEqualsRhs;

  const DiffSquaresPreset({
    required this.chipLabel,
    this.isEquation = false,
    this.shapeType = 0,
    this.leftCoeff = '1',
    this.leftVar = 'x',
    this.midSign = '-',
    this.rightCoeff = '1',
    this.rightVar = '',
    this.brP = '1',
    this.brV1 = 'x',
    this.brSign = '+',
    this.brQ = '1',
    this.brV2 = 'y',
    this.isLhsEqualsRhs = false,
  });
}

/// Holds the complete evaluated results, line-by-line workings, steps, and visualizer state.
class DiffSquaresResult {
  final bool isEquation;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<DiffSquaresStep> steps;
  final DiffSquaresCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const DiffSquaresResult({
    required this.isEquation,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory DiffSquaresResult.error({
    required bool isEquation,
    required String message,
  }) {
    return DiffSquaresResult(
      isEquation: isEquation,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const DiffSquaresCanvasData(showAreaDiagram: false),
      valid: false,
      errorMessage: message,
    );
  }
}