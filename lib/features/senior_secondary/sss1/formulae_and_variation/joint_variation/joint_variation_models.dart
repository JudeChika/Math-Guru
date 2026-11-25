/// Represents a single pedagogical step in the Joint / Combined Variation solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical line via Math.tex.
class JointVarStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const JointVarStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual data for the Interactive Joint Variation Formula & Percentage-Change Visualizer.
class JointVarCanvasData {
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

  const JointVarCanvasData({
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

/// Pre-configured practice & WAEC/JAMB examination preset for instant one-tap loading.
class JointVarPreset {
  final String chipLabel;
  final int mode;
  // 0: Combined / Joint Variation Solver (y = k * x1^p1 * x2^p2, where p1, p2 can be + or −, incl. ±1/2)
  // 1: Percentage Change in Joint Variation (WAEC Standard — e.g. R = E*d²/k, both E & d +3%)
  final String varY;
  final String varX1;
  final String varX2;
  final String pow1; // '1', '2', '3', '1/2', '-1', '-2', '-3', '-1/2'
  final String pow2; // '1', '2', '3', '1/2', '-1', '-2', '-3', '-1/2'

  final String y1;
  final String x1Init;
  final String x2Init;

  // Query values (Mode 0: leave ONE blank or 'x' to solve for it! Mode 1: % change in x1 and x2!)
  final String qY;
  final String qX1;
  final String qX2;

  const JointVarPreset({
    required this.chipLabel,
    required this.mode,
    this.varY = 'y',
    this.varX1 = 'x',
    this.varX2 = 'z',
    this.pow1 = '1',
    this.pow2 = '1',
    this.y1 = '',
    this.x1Init = '',
    this.x2Init = '',
    this.qY = '',
    this.qX1 = '',
    this.qX2 = '',
  });
}

/// Holds the complete evaluated results, line-by-line workings, steps, and visualizer state.
class JointVarResult {
  final int mode;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<JointVarStep> steps;
  final JointVarCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const JointVarResult({
    required this.mode,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory JointVarResult.error({
    required int mode,
    required String message,
  }) {
    return JointVarResult(
      mode: mode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const JointVarCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}