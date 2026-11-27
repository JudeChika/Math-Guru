/// Represents a single pedagogical step in the Quadratic Factorisation solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical line via Math.tex.
class Ss1QuadFactorStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const Ss1QuadFactorStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual data for the Interactive Splitting-Diamond / Cross Diagram Visualizer.
class QuadFactorCanvasData {
  final bool showDiamond;
  final String originalExprPlain;
  final String productAcPlain;
  final String targetSumPlain;
  final String splitLeftPlain;
  final String splitRightPlain;
  final String firstTermPlain;
  final String lastTermPlain;
  final String fourTermLinePlain;
  final String factoredLinePlain;

  final String headerLaTeX;
  final String subHeaderLaTeX;

  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;

  final String fallbackBoxLaTeX;
  final String bottomSummaryLaTeX;

  const QuadFactorCanvasData({
    this.showDiamond = true,
    this.originalExprPlain = '',
    this.productAcPlain = '',
    this.targetSumPlain = '',
    this.splitLeftPlain = '',
    this.splitRightPlain = '',
    this.firstTermPlain = '',
    this.lastTermPlain = '',
    this.fourTermLinePlain = '',
    this.factoredLinePlain = '',
    this.headerLaTeX = '',
    this.subHeaderLaTeX = '',
    this.card1Title = '',
    this.card1LaTeX = '',
    this.card2Title = '',
    this.card2LaTeX = '',
    this.card3Title = '',
    this.card3LaTeX = '',
    this.fallbackBoxLaTeX = '',
    this.bottomSummaryLaTeX = '',
  });
}

/// Pre-configured SS1 & WAEC examination preset for instant one-tap loading.
class QuadFactorPreset {
  final String chipLabel;
  final bool isEquation; // false: Factorise Expression, true: Solve Equation
  final int shapeType;
  // 0: Standard Trinomial (a·v² ± b·v ± c)
  // 1: Binomial Common Factor (a·v² ± b·v)
  // 2: Cubic / HCF First (a·v³ ± b·v² ± c·v)
  // 3: Two-Variable Homogeneous (a·v₁² ± b·v₁v₂ ± c·v₂²)
  // 4: Compound Product Variable (a·(v₁v₂)² ± b·(v₁v₂) ± c)
  final String var1;
  final String var2;
  final String coeffA;
  final String signB;
  final String coeffB;
  final String signC;
  final String coeffC;
  // Optional RHS terms when isEquation == true (e.g. 6t² = 25t + 9 or u² + 15u = 34)
  final String rhsVarCoeff;
  final String rhsConst;

  const QuadFactorPreset({
    required this.chipLabel,
    this.isEquation = false,
    this.shapeType = 0,
    this.var1 = 'x',
    this.var2 = 'y',
    required this.coeffA,
    this.signB = '+',
    required this.coeffB,
    this.signC = '+',
    this.coeffC = '0',
    this.rhsVarCoeff = '',
    this.rhsConst = '',
  });
}

/// Holds the complete evaluated results, line-by-line workings, steps, and visualizer state.
class QuadFactorResult {
  final bool isEquation;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<Ss1QuadFactorStep> steps;
  final QuadFactorCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const QuadFactorResult({
    required this.isEquation,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory QuadFactorResult.error({
    required bool isEquation,
    required String message,
  }) {
    return QuadFactorResult(
      isEquation: isEquation,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const QuadFactorCanvasData(showDiamond: false),
      valid: false,
      errorMessage: message,
    );
  }
}