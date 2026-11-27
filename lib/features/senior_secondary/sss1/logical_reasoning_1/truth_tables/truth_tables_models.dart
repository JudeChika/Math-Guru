/// Represents a single pedagogical step in the Truth Tables builder.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical line via Math.tex.
class TruthTableStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const TruthTableStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual data for the Colour-Coded Interactive Truth Table Matrix.
class TruthTableCanvasData {
  final List<String> columnHeadersLaTeX;
  final List<String> columnHeadersPlain;
  final List<List<bool>> rows; // rows[r][c] == true -> 'T', false -> 'F'
  final List<String> rowScenarios; // plain-English scenario description per row

  final String headerLaTeX;
  final String subHeaderLaTeX;

  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;

  final String bottomSummaryLaTeX;

  const TruthTableCanvasData({
    this.columnHeadersLaTeX = const [],
    this.columnHeadersPlain = const [],
    this.rows = const [],
    this.rowScenarios = const [],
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

/// Pre-configured SS1 & WAEC Truth Table preset for instant one-tap loading.
class TruthTablePreset {
  final String chipLabel;
  final int varCount; // 1 (P only) or 2 (P and Q)
  final String pText;
  final String qText;
  final List<String> selectedColKeys;
  // Available keys:
  // 1-var: 'notP', 'doubleNotP'
  // 2-var: 'notP', 'notQ', 'and', 'or', 'notAnd', 'notOr', 'notP_and_notQ', 'notP_or_notQ'

  const TruthTablePreset({
    required this.chipLabel,
    required this.varCount,
    required this.pText,
    this.qText = '',
    required this.selectedColKeys,
  });
}

/// Holds the complete truth table matrix, LaTeX array, steps, and equivalence discoveries.
class TruthTableResult {
  final int varCount;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<TruthTableStep> steps;
  final TruthTableCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const TruthTableResult({
    required this.varCount,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory TruthTableResult.error({
    required int varCount,
    required String message,
  }) {
    return TruthTableResult(
      varCount: varCount,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const TruthTableCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}