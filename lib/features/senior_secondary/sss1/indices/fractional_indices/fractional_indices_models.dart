/// Represents a single pedagogical step in the Fractional Indices solver.
class FractionalIndicesStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const FractionalIndicesStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual elements for the Interactive Fractional Index & Root Visualizer.
class FractionalIndicesCanvasData {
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

  const FractionalIndicesCanvasData({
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
class FractionalIndicesPreset {
  final String chipLabel;
  final int mode;
  // 0: Evaluate Base^(±p/q) — Whole, Fraction, or Decimal Base & Fractional/Decimal Exponent
  // 1: Compound Fractional Index & Nested Radical Expressions (e.g. 49^(1/2) × 3^0 × 4^(3/2), ∛(8^-6))
  // 2: Interactive Roots ↔ Fractional Index Converter & n-th Root Reference Table
  final String input1;
  final String input2;
  final String input3;

  const FractionalIndicesPreset({
    required this.chipLabel,
    required this.mode,
    required this.input1,
    this.input2 = '',
    this.input3 = '',
  });
}

/// Holds the complete evaluated results, line-by-line workings, steps, and visualizer state.
class FractionalIndicesResult {
  final int mode;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<FractionalIndicesStep> steps;
  final FractionalIndicesCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const FractionalIndicesResult({
    required this.mode,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory FractionalIndicesResult.error({
    required int mode,
    required String message,
  }) {
    return FractionalIndicesResult(
      mode: mode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const FractionalIndicesCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}