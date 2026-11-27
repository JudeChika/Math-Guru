/// Represents a single pedagogical step in the Construction of Quadratic Equations solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical line via Math.tex.
class QuadConstructStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const QuadConstructStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual data for the Side-by-Side Two-Method Comparison Visualizer
/// (Method 1: Reverse Factorisation vs. Method 2: Sum & Product Formula).
class QuadConstructCanvasData {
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

  const QuadConstructCanvasData({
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

/// Pre-configured SS1 & WAEC examination preset for instant one-tap loading.
class QuadConstructPreset {
  final String chipLabel;
  final int mode;
  // 0: Rational Roots (Integers, Fractions, Mixed Numbers, Zero, Repeated)
  // 1: Surd / Conjugate Roots (a ± b√d)
  final String varLetter;
  // Mode 0 fields
  final String root1;
  final String root2;
  final bool isRepeated;
  // Mode 1 fields (Root 1 = w1 ± c1√r1, Root 2 = w2 ± c2√r2)
  final String w1;
  final String s1; // '+' or '-'
  final String c1;
  final String rad1;
  final String w2;
  final String s2; // '+' or '-'
  final String c2;
  final String rad2;

  const QuadConstructPreset({
    required this.chipLabel,
    this.mode = 0,
    this.varLetter = 'x',
    this.root1 = '',
    this.root2 = '',
    this.isRepeated = false,
    this.w1 = '0',
    this.s1 = '+',
    this.c1 = '1',
    this.rad1 = '2',
    this.w2 = '0',
    this.s2 = '-',
    this.c2 = '1',
    this.rad2 = '2',
  });
}

/// Holds the complete evaluated results, line-by-line workings, steps, and visualizer state.
class QuadConstructResult {
  final int mode;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<QuadConstructStep> steps;
  final QuadConstructCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const QuadConstructResult({
    required this.mode,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory QuadConstructResult.error({
    required int mode,
    required String message,
  }) {
    return QuadConstructResult(
      mode: mode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const QuadConstructCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}