/// Represents a single pedagogical step in the True & False Statements evaluator.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical line via Math.tex.
class TrueFalseStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const TrueFalseStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual data for the Interactive Truth Verification Visualizer:
/// - diagramMode 0: LHS vs RHS Comparison Scale (CustomPainter)
/// - diagramMode 1: Right-Angled Trigonometry Proof Triangle (CustomPainter)
/// - diagramMode 2: Structured Evidence & Verdict Table (Math.tex)
class TrueFalseCanvasData {
  final int diagramMode; // 0: Comparison Scale, 1: Trig Triangle, 2: Proof Box
  final bool isTrue;

  // Comparison Scale data (diagramMode == 0)
  final String lhsLabel;
  final String lhsVal;
  final String rhsLabel;
  final String rhsVal;
  final String relSymbol;

  // Trig Triangle data (diagramMode == 1)
  final String oppLabel;
  final String adjLabel;
  final String hypLabel;
  final String givenRatioLabel;
  final String claimedRatioLabel;
  final String actualRatioLabel;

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

  const TrueFalseCanvasData({
    this.diagramMode = 2,
    this.isTrue = true,
    this.lhsLabel = '',
    this.lhsVal = '',
    this.rhsLabel = '',
    this.rhsVal = '',
    this.relSymbol = '=',
    this.oppLabel = '',
    this.adjLabel = '',
    this.hypLabel = '',
    this.givenRatioLabel = '',
    this.claimedRatioLabel = '',
    this.actualRatioLabel = '',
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
class TrueFalsePreset {
  final String chipLabel;
  final int shapeType;
  // 0: Arithmetic / Inequality (e.g. 3 × 7 = 20, 34 > 5 × 7, 2 + 5 ≥ 7)
  // 1: Number Property (Prime, Multiple, Factor, Even, Odd, Perfect Square)
  // 2: Roman Numerals (e.g. 1974 is MCMLXXIV)
  // 3: Set Membership (e.g. 3 ∈ {2, 4, 6, 8})
  // 4: Trig Ratio (If tan θ = a/b, then sin θ = c/d)
  // 5: Simple Compound AND / OR (e.g. Accra is in Ghana AND Lagos is in Nigeria)
  // 6: Geometry, Algebra & Knowledge Facts
  final String f1;
  final String f2;
  final String f3;
  final String f4;
  final String opKey;

  const TrueFalsePreset({
    required this.chipLabel,
    required this.shapeType,
    this.f1 = '',
    this.f2 = '',
    this.f3 = '',
    this.f4 = '',
    this.opKey = '',
  });
}

/// Holds the complete evaluated truth value, proof workings, steps, and visualizer state.
class TrueFalseResult {
  final int shapeType;
  final bool isTrue;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<TrueFalseStep> steps;
  final TrueFalseCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const TrueFalseResult({
    required this.shapeType,
    required this.isTrue,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory TrueFalseResult.error({
    required int shapeType,
    required String message,
  }) {
    return TrueFalseResult(
      shapeType: shapeType,
      isTrue: false,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const TrueFalseCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}