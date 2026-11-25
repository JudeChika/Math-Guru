/// Represents a single pedagogical step in the Standard Form solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical line via Math.tex.
class StandardFormStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const StandardFormStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual elements for the Interactive Decimal-Point Shift & Standard Form Visualizer.
class StandardFormCanvasData {
  final String headerLaTeX;
  final String subHeaderLaTeX;

  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;

  final String mainBoxLaTeX; // Decimal-point jump table or powers-of-10 breakdown via Math.tex
  final String bottomSummaryLaTeX;

  const StandardFormCanvasData({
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
class StandardFormPreset {
  final String chipLabel;
  final int mode;
  // 0: Ordinary Form -> Standard Form (A × 10^n)
  // 1: Standard Form -> Ordinary Form
  // 2: Operations in Standard Form (×, ÷, +, −)
  final String input1;
  final String input2;
  final String input3;
  final String input4;
  final String operation;

  const StandardFormPreset({
    required this.chipLabel,
    required this.mode,
    required this.input1,
    this.input2 = '',
    this.input3 = '',
    this.input4 = '',
    this.operation = '×',
  });
}

/// Holds the complete evaluated results, line-by-line workings, steps, and visualizer state.
class StandardFormResult {
  final int mode;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<StandardFormStep> steps;
  final StandardFormCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const StandardFormResult({
    required this.mode,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory StandardFormResult.error({
    required int mode,
    required String message,
  }) {
    return StandardFormResult(
      mode: mode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const StandardFormCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}