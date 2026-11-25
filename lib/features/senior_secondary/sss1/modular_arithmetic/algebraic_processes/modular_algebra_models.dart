/// Represents a single pedagogical step in Algebraic Processes Involving Modular Arithmetic.
class ModularAlgebraStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const ModularAlgebraStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual elements for the Interactive Modular Algebra & Cayley Table Visualizer.
class ModularAlgebraCanvasData {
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

  const ModularAlgebraCanvasData({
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

/// Pre-configured practice & examination preset.
class ModularAlgebraPreset {
  final String chipLabel;
  final int mode;
  // 0: Addition & Subtraction (Numeric & Algebraic)
  // 1: Multiplication (Numeric, Multi-Factor & Algebraic Expansion)
  // 2: Division (Both Methods, Powers & No-Solution Detection)
  // 3: Modular Operation Table Generator (+, -, ×, ÷)
  final String input1;
  final String input2;
  final String modulus;
  final String subOption;

  const ModularAlgebraPreset({
    required this.chipLabel,
    required this.mode,
    required this.input1,
    this.input2 = '',
    required this.modulus,
    this.subOption = '',
  });
}

/// Holds the complete evaluated results, line-by-line workings, steps, and visualizer state.
class ModularAlgebraResult {
  final int mode;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<ModularAlgebraStep> steps;
  final ModularAlgebraCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const ModularAlgebraResult({
    required this.mode,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory ModularAlgebraResult.error({
    required int mode,
    required String message,
  }) {
    return ModularAlgebraResult(
      mode: mode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const ModularAlgebraCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}