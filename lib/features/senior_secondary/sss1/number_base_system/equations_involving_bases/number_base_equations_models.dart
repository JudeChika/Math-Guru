/// Represents a single pedagogical step in solving Equations Involving Number Base Systems.
class NumberBaseEqStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const NumberBaseEqStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual elements for the Interactive Equation & Verification Visualizer.
class NumberBaseEqCanvasData {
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

  const NumberBaseEqCanvasData({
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

/// Pre-configured WAEC / NECO / JAMB style examination preset.
class NumberBaseEqPreset {
  final String chipLabel;
  final int mode;
  // 0: Find Unknown Base (x or n)
  // 1: Find Unknown Digit (x)
  // 2: Find Unknown Number in a Given Base (a*x_b + c_b = d_b)
  // 3: Simultaneous Number Base Equations
  final String input1;
  final String input2;
  final String input3;
  final String input4;

  const NumberBaseEqPreset({
    required this.chipLabel,
    required this.mode,
    required this.input1,
    this.input2 = '',
    this.input3 = '',
    this.input4 = '',
  });
}

/// Holds the complete evaluated results, line-by-line workings, steps, and visualizer state.
class NumberBaseEqResult {
  final int mode;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<NumberBaseEqStep> steps;
  final NumberBaseEqCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const NumberBaseEqResult({
    required this.mode,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory NumberBaseEqResult.error({
    required int mode,
    required String message,
  }) {
    return NumberBaseEqResult(
      mode: mode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const NumberBaseEqCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}