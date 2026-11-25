/// Represents a single pedagogical step in the Basic Laws of Indices solver.
class BasicIndicesStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const BasicIndicesStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual elements for the Interactive Laws of Indices Visualizer.
class BasicIndicesCanvasData {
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

  const BasicIndicesCanvasData({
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

/// Pre-configured practice & examination preset for instant one-tap loading.
class BasicIndicesPreset {
  final String chipLabel;
  final int mode;
  // 0: Multiplication Law (b^x × b^y = b^(x+y)) — 2 or 3 terms, numeric or algebraic
  // 1: Division Law (b^x ÷ b^y = b^(x-y)) — numeric or multi-variable
  // 2: Zero, Negative & Bracketed Index Simplifier (n^0, 5x^-3 vs (5x)^-3, algebraic powers)
  final String term1;
  final String term2;
  final String term3;

  const BasicIndicesPreset({
    required this.chipLabel,
    required this.mode,
    required this.term1,
    this.term2 = '',
    this.term3 = '',
  });
}

/// Holds the complete evaluated results, line-by-line workings, steps, and visualizer state.
class BasicIndicesResult {
  final int mode;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<BasicIndicesStep> steps;
  final BasicIndicesCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const BasicIndicesResult({
    required this.mode,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory BasicIndicesResult.error({
    required int mode,
    required String message,
  }) {
    return BasicIndicesResult(
      mode: mode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const BasicIndicesCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}