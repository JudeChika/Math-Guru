/// Represents a single pedagogical step in the Tautology verifier.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical line via Math.tex.
class TautologyStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const TautologyStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual data for the Colour-Coded Tautology Proof Truth Table Matrix.
class TautologyCanvasData {
  final List<String> colHeadersLaTeX;
  final List<String> colHeadersPlain;
  final List<List<bool>> rows;
  final List<String> rowScenarios;
  final bool isTautology;
  final String classificationTag; // 'TAUTOLOGY', 'CONTINGENCY', 'CONTRADICTION'
  final List<int> failingRowIndices; // Rows where final column == F (empty when Tautology!)

  final String headerLaTeX;
  final String subHeaderLaTeX;

  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;

  final String bottomSummaryLaTeX;

  const TautologyCanvasData({
    this.colHeadersLaTeX = const [],
    this.colHeadersPlain = const [],
    this.rows = const [],
    this.rowScenarios = const [],
    this.isTautology = false,
    this.classificationTag = 'CONTINGENCY',
    this.failingRowIndices = const [],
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

/// Pre-configured SS1 & WAEC Tautology preset for instant one-tap loading.
class TautologyPreset {
  final String chipLabel;
  final String exprRaw;
  final String plainEnglishHint;

  const TautologyPreset({
    required this.chipLabel,
    required this.exprRaw,
    this.plainEnglishHint = '',
  });
}

/// Holds the complete tautology proof result, exam-ready table, steps, and visualizer state.
class TautologyResult {
  final bool isTautology;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<TautologyStep> steps;
  final TautologyCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const TautologyResult({
    required this.isTautology,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory TautologyResult.error({required String message}) {
    return TautologyResult(
      isTautology: false,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const TautologyCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}