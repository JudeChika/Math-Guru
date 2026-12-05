/// Represents a single zero-skipped-step pedagogical card in the SS1
/// Plane Shapes: Mensuration — Length of an Arc of a Circle solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class ArcLengthStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 formula/theorem recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const ArcLengthStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// Complete scene specification for the 1:1 Euclidean Circle & Arc Board.
class ArcLengthCanvasData {
  final int totalSteps;
  final double radiusVal;
  final double angleDeg;
  final double minorArcVal;
  final double majorArcVal;
  final double circumferenceVal;
  final String unit;
  final bool isDiameterGiven;

  /// Enables the live angle-sweep slider in Mode 3 (Proportional Arc Lab).
  final bool isInteractiveLab;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const ArcLengthCanvasData({
    this.totalSteps = 1,
    this.radiusVal = 7.0,
    this.angleDeg = 90.0,
    this.minorArcVal = 11.0,
    this.majorArcVal = 33.0,
    this.circumferenceVal = 44.0,
    this.unit = 'cm',
    this.isDiameterGiven = false,
    this.isInteractiveLab = false,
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

/// Pre-configured SS1 & WAEC Arc Length preset for instant 1-tap loading.
///
/// [arcMode] mapping:
/// - `0`: Forward Arc Length Calculator (`Find l` given `r` or `d` and `θ`)
/// - `1`: Reverse Angle Solver (`Find θ` given `l` and `r` or `d`)
/// - `2`: Reverse Radius Solver (`Find r & d` given `l` and `θ`)
/// - `3`: Proportional Arc & Circle Anatomy Lab (`l / 2πr = θ / 360°`)
class ArcLengthPreset {
  final String chipLabel;
  final int arcMode;
  final bool useDiameter;
  final int piMode; // 0 = 22/7, 1 = 3.142, 2 = Exact π
  final String unit;
  final String p1;
  final String p2;

  const ArcLengthPreset({
    required this.chipLabel,
    required this.arcMode,
    this.useDiameter = false,
    this.piMode = 0,
    this.unit = 'cm',
    this.p1 = '',
    this.p2 = '',
  });
}

/// Complete evaluated Arc Length result.
class ArcLengthResult {
  final int arcMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<ArcLengthStep> steps;
  final ArcLengthCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const ArcLengthResult({
    required this.arcMode,
    this.ruleRecallTitle = '',
    this.ruleRecallBody = '',
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory ArcLengthResult.error({
    required int arcMode,
    required String message,
  }) {
    return ArcLengthResult(
      arcMode: arcMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const ArcLengthCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}