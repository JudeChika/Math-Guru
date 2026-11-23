/// Represents a single pedagogical step in converting fractional numbers from other bases to Base 10.
class BaseFractionToBase10Step {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const BaseFractionToBase10Step({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual elements for the Interactive Radix-Point & Negative-Power Visualizer.
class BaseFractionCanvasData {
  final String headerLaTeX;
  final String subHeaderLaTeX;

  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;

  final String mainBoxLaTeX; // Place-Value Table with Negative Powers rendered via Math.tex
  final String bottomSummaryLaTeX;

  const BaseFractionCanvasData({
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

/// Pre-configured examination & practice preset for instant one-tap loading.
class BaseFractionPreset {
  final String chipLabel;
  final String numberInput;
  final String sourceBaseInput;

  const BaseFractionPreset({
    required this.chipLabel,
    required this.numberInput,
    required this.sourceBaseInput,
  });
}

/// Holds the complete evaluated results, line-by-line workings, steps, and visualizer state.
class BaseFractionToBase10Result {
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<BaseFractionToBase10Step> steps;
  final BaseFractionCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const BaseFractionToBase10Result({
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory BaseFractionToBase10Result.error({required String message}) {
    return BaseFractionToBase10Result(
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const BaseFractionCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}