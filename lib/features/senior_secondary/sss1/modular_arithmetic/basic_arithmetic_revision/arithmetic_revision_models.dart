/// Represents a single pedagogical step in the Basic Arithmetic Revision solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical line via Math.tex.
class ArithmeticRevStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const ArithmeticRevStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual elements for the Interactive Vertical Working & Formula Visualizer.
class ArithmeticRevCanvasData {
  final String headerLaTeX;
  final String subHeaderLaTeX;

  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;

  final String mainBoxLaTeX; // Column Addition/Subtraction/Multiplication/Division rendered via Math.tex
  final String bottomSummaryLaTeX;

  const ArithmeticRevCanvasData({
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
class ArithmeticRevPreset {
  final String chipLabel;
  final int mode;
  // 0: Addition (+): Whole & Decimal Numbers (2 or more terms)
  // 1: Subtraction (−) & Combined (+ / −): Whole & Decimal Numbers
  // 2: Long Multiplication (×): Whole & Decimal Numbers
  // 3: Long Division (÷): Exact & Rounded to 2 d.p.
  // 4: Compound Expressions, Difference of Two Squares & Averages
  final String input1;
  final String input2;
  final String input3;
  final String subOption;

  const ArithmeticRevPreset({
    required this.chipLabel,
    required this.mode,
    required this.input1,
    this.input2 = '',
    this.input3 = '',
    this.subOption = '',
  });
}

/// Holds the complete evaluated results, line-by-line workings, steps, and visualizer state.
class ArithmeticRevResult {
  final int mode;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<ArithmeticRevStep> steps;
  final ArithmeticRevCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const ArithmeticRevResult({
    required this.mode,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory ArithmeticRevResult.error({
    required int mode,
    required String message,
  }) {
    return ArithmeticRevResult(
      mode: mode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const ArithmeticRevCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}