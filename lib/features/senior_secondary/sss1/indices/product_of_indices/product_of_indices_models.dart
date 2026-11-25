/// Represents a single pedagogical step in the Product of Indices (Power of a Power) solver.
class ProductOfIndicesStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const ProductOfIndicesStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual elements for the Interactive Product-of-Indices Visualizer.
class ProductOfIndicesCanvasData {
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

  const ProductOfIndicesCanvasData({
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
class ProductOfIndicesPreset {
  final String chipLabel;
  final int mode;
  // 0: Power of a Monomial: k * (c * vars)^n
  // 1: Compound Product / Quotient with Powers (Numerator ÷ Denominator)
  final String input1;
  final String input2;
  final String input3;

  const ProductOfIndicesPreset({
    required this.chipLabel,
    required this.mode,
    required this.input1,
    this.input2 = '',
    this.input3 = '',
  });
}

/// Holds the complete evaluated results, line-by-line workings, steps, and visualizer state.
class ProductOfIndicesResult {
  final int mode;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<ProductOfIndicesStep> steps;
  final ProductOfIndicesCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const ProductOfIndicesResult({
    required this.mode,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory ProductOfIndicesResult.error({
    required int mode,
    required String message,
  }) {
    return ProductOfIndicesResult(
      mode: mode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const ProductOfIndicesCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}