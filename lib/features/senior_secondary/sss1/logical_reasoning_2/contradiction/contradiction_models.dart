/// Represents a single pedagogical step in the Contradiction verifier.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical line via Math.tex.
class ContradictionStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const ContradictionStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual data for the Colour-Coded Contradiction Proof Truth Table Matrix.
class ContradictionCanvasData {
  final List<String> colHeadersLaTeX;
  final List<String> colHeadersPlain;
  final List<List<bool>> rows;
  final List<String> rowScenarios;
  final bool isContradiction;
  final String classificationTag; // 'CONTRADICTION', 'CONTINGENCY', 'TAUTOLOGY'
  final List<int> breakingRowIndices; // Rows where final column == T (empty when Contradiction!)

  final String headerLaTeX;
  final String subHeaderLaTeX;

  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;

  final String bottomSummaryLaTeX;

  const ContradictionCanvasData({
    this.colHeadersLaTeX = const [],
    this.colHeadersPlain = const [],
    this.rows = const [],
    this.rowScenarios = const [],
    this.isContradiction = false,
    this.classificationTag = 'CONTINGENCY',
    this.breakingRowIndices = const [],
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

/// Pre-configured SS1 & WAEC Contradiction preset for instant one-tap loading.
class ContradictionPreset {
  final String chipLabel;
  final String exprRaw;
  final String plainEnglishHint;

  const ContradictionPreset({
    required this.chipLabel,
    required this.exprRaw,
    this.plainEnglishHint = '',
  });
}

/// Holds the complete contradiction proof result, exam-ready table, steps, and visualizer state.
class ContradictionResult {
  final bool isContradiction;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<ContradictionStep> steps;
  final ContradictionCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const ContradictionResult({
    required this.isContradiction,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory ContradictionResult.error({required String message}) {
    return ContradictionResult(
      isContradiction: false,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const ContradictionCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}