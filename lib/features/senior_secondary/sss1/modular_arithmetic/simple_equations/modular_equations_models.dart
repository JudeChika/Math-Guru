/// Represents a single pedagogical step in Simple Equations in Modular Arithmetic.
class ModularEqStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const ModularEqStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual elements for the Interactive Residue Verification Visualizer.
class ModularEqCanvasData {
  final String headerLaTeX;
  final String subHeaderLaTeX;

  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;

  final String mainBoxLaTeX; // Complete Residue Verification Table rendered via Math.tex
  final String bottomSummaryLaTeX;

  const ModularEqCanvasData({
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
class ModularEqPreset {
  final String chipLabel;
  final int mode;
  // 0: Linear & Bracketed Modular Equations (ax + b ≡ c mod m, k(x + d) ≡ c mod m)
  // 1: Quadratic Modular Equations (ax^2 + bx + c ≡ d mod m, e.g. x^2 ≡ 4 mod 6, m^2 ≡ 2m mod 5)
  final String coeffA;
  final String coeffB;
  final String coeffC;
  final String rhsD;
  final String modulus;
  final String varName;

  const ModularEqPreset({
    required this.chipLabel,
    required this.mode,
    required this.coeffA,
    this.coeffB = '0',
    this.coeffC = '0',
    required this.rhsD,
    required this.modulus,
    this.varName = 'x',
  });
}

/// Holds the complete evaluated results, line-by-line workings, steps, and visualizer state.
class ModularEqResult {
  final int mode;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<ModularEqStep> steps;
  final ModularEqCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const ModularEqResult({
    required this.mode,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory ModularEqResult.error({
    required int mode,
    required String message,
  }) {
    return ModularEqResult(
      mode: mode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const ModularEqCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}