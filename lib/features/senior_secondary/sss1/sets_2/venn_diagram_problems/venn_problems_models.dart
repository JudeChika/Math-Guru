/// Represents a single pedagogical step in solving Venn Diagram Word Problems.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical line via Math.tex.
class VennProblemStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const VennProblemStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates all algebraic & numeric region labels for the Interactive 2-Set & 3-Set Venn Painters.
class VennProblemCanvasData {
  final int mode; // 0: 2-Set Survey Venn, 1: 3-Set Survey Venn
  final String totalLabel; // e.g. "μ = 500" or "μ = 100%"
  final String unitSuffix; // "" or "%"

  final String set1Label;
  final String set2Label;
  final String set3Label;

  // 2-Set / 3-Set Region Strings (showing algebraic + solved numeric value, e.g. "350 - x\n= 210")
  final String regOnly1;
  final String regOnly2;
  final String regOnly3;
  final String reg12Only; // In 2-set mode, this is A ∩ B
  final String reg13Only;
  final String reg23Only;
  final String regAll3;
  final String regOutside;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const VennProblemCanvasData({
    this.mode = 0,
    this.totalLabel = '',
    this.unitSuffix = '',
    this.set1Label = 'A',
    this.set2Label = 'B',
    this.set3Label = 'C',
    this.regOnly1 = '',
    this.regOnly2 = '',
    this.regOnly3 = '',
    this.reg12Only = '',
    this.reg13Only = '',
    this.reg23Only = '',
    this.regAll3 = '',
    this.regOutside = '',
    this.headerLaTeX = '',
    this.subHeaderLaTeX = '',
    this.card1Title = '',
    this.card1LaTeX = '',
    this.card2Title = '',
    this.card2LaTeX = '',
    this.card3Title = '',
    this.card3LaTeX = '',
    this.bottomSummaryLaTeX = '',
  });
}

/// Pre-configured practice & WAEC examination preset for instant one-tap loading.
class VennProblemPreset {
  final String chipLabel;
  final int mode; // 0: 2-Set Word Problem, 1: 3-Set Word Problem
  final bool isPercentage;

  // Labels
  final String nameA;
  final String nameB;
  final String nameC;

  // Values (leave ONE field blank or "x" to solve for that unknown!)
  final String totalU;
  final String nA;
  final String nB;
  final String nC;
  final String nAB;
  final String nAC;
  final String nBC;
  final String nABC;
  final String neither;

  const VennProblemPreset({
    required this.chipLabel,
    required this.mode,
    this.isPercentage = false,
    required this.nameA,
    required this.nameB,
    this.nameC = '',
    this.totalU = '',
    this.nA = '',
    this.nB = '',
    this.nC = '',
    this.nAB = '',
    this.nAC = '',
    this.nBC = '',
    this.nABC = '',
    this.neither = '0',
  });
}

/// Holds the complete evaluated results, line-by-line workings, steps, and Venn visualizer state.
class VennProblemResult {
  final int mode;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<VennProblemStep> steps;
  final VennProblemCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const VennProblemResult({
    required this.mode,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory VennProblemResult.error({
    required int mode,
    required String message,
  }) {
    return VennProblemResult(
      mode: mode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const VennProblemCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}