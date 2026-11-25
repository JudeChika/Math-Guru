/// Represents a single pedagogical step in the Indicial Equations solver.
class IndicialEqStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const IndicialEqStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual elements for the Interactive Indicial Equation Visualizer.
class IndicialEqCanvasData {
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

  const IndicialEqCanvasData({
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

/// Pre-configured practice & WAEC/JAMB examination preset.
class IndicialEqPreset {
  final String chipLabel;
  final int mode;
  // 0: Unknown in Base (k1 * x^(p1) = k2 * x^(p2), e.g. y^(1/2) = 3, 2r^(3/2) = 54, 5x = 40x^(-1/2))
  // 1: Unknown in Exponent — Two-Side Common Base (A^(px+q) = B^(rx+s))
  // 2: Multi-Term / Fractional Indicial Equations (WAEC & JAMB Standard)
  final String input1;
  final String input2;
  final String input3;
  final String input4;
  final String varName;

  const IndicialEqPreset({
    required this.chipLabel,
    required this.mode,
    required this.input1,
    this.input2 = '',
    this.input3 = '',
    this.input4 = '',
    this.varName = 'x',
  });
}

/// Holds the complete evaluated results, line-by-line workings, steps, and visualizer state.
class IndicialEqResult {
  final int mode;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<IndicialEqStep> steps;
  final IndicialEqCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const IndicialEqResult({
    required this.mode,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory IndicialEqResult.error({
    required int mode,
    required String message,
  }) {
    return IndicialEqResult(
      mode: mode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const IndicialEqCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}