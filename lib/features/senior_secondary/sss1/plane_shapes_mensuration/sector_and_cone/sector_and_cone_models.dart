/// Represents a single zero-skipped-step pedagogical card in the SS1
/// Plane Shapes: Mensuration — Relationship Between the Sector of a Circle
/// and the Surface Area of a Cone solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class SectorConeStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 formula/theorem recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const SectorConeStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// Visual mode category for the Split-Canvas 2D Sector ↔ 3D Cone Board.
enum SectorConeVisualKind {
  foldingProof, // Split 2D sector (left) ↔ 3D cone (right) with live θ slider
  sectorToCone, // Flat sector folded into cone (finding r, h, β, CSA, TSA)
  coneDimensions, // 3D cone with r, h, l, β and corresponding unfolded sector θ
  lightBeamCone, // Horizontal/tilted conical security beam from source S to wall patch
}

/// Complete scene specification for the 2D Sector ↔ 3D Cone Board.
class SectorConeCanvasData {
  final int totalSteps;
  final SectorConeVisualKind visualKind;
  final double sectorRadiusL; // Slant height l (= sector radius)
  final double sectorAngleDeg; // Sector central angle θ (0 < θ < 360)
  final double baseRadiusR; // Cone base radius r
  final double heightH; // Perpendicular height h (0 if unreal l <= r)
  final double verticalAngleDeg; // Cone apex/vertical angle β = 2 sin⁻¹(r/l)
  final double csaVal; // Curved surface area πrl
  final double tsaVal; // Total surface area πr(l + r)
  final String unit;
  final bool isValidCone; // True when l > r so real perpendicular height h exists

  /// Step indices when specific elements glow deep orange during playback.
  final List<int> arcRimHighlightSteps; // Curved arc XY ↔ base circumference 2πr
  final List<int> slantHighlightSteps; // Sector radius l ↔ cone slant height l
  final List<int> heightHighlightSteps; // Perpendicular height h & right triangle
  final List<int> angleHighlightSteps; // Vertical/divergent angle β

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const SectorConeCanvasData({
    this.totalSteps = 1,
    this.visualKind = SectorConeVisualKind.sectorToCone,
    this.sectorRadiusL = 8.0,
    this.sectorAngleDeg = 270.0,
    this.baseRadiusR = 6.0,
    this.heightH = 5.29,
    this.verticalAngleDeg = 97.18,
    this.csaVal = 150.86,
    this.tsaVal = 264.0,
    this.unit = 'cm',
    this.isValidCone = true,
    this.arcRimHighlightSteps = const [],
    this.slantHighlightSteps = const [],
    this.heightHighlightSteps = const [],
    this.angleHighlightSteps = const [],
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

/// Pre-configured SS1 & WAEC Sector-to-Cone preset for instant 1-tap loading.
///
/// [coneMode] mapping:
/// - `0`: Interactive Sector-to-Cone Folding Proof Studio (live θ slider!)
/// - `1`: Fold Sector Into Cone Solver
///        `variant`: 0 = Given Sector Radius l & Sector Angle θ,
///                   1 = Given Cone Base Radius r & Sector Angle θ
/// - `2`: Cone Dimensions & Surface Area Calculator
///        `variant`: 0 = Given Base Radius/Diameter & Height h,
///                   1 = Given Base Radius/Diameter & Slant Height l
/// - `3`: Reverse Curved Surface Area Solver
///        `variant`: 0 = Find r given CSA & Slant Height l,
///                   1 = Find l given CSA & Base Radius r
///        `csaIsMultipleOfPi`: true if user enters `k` for `kπ` (e.g. `50` for `50π`)
/// - `4`: Conical Light Beam & Divergent Angle Solver (`r` or `d` on wall + distance `h`)
class SectorConePreset {
  final String chipLabel;
  final int coneMode;
  final int variant;
  final bool useDiameter;
  final bool csaIsMultipleOfPi;
  final int piMode; // 0 = 22/7, 1 = 3.142, 2 = Exact π
  final String unit;
  final String p1;
  final String p2;
  final String typoNote;

  const SectorConePreset({
    required this.chipLabel,
    required this.coneMode,
    this.variant = 0,
    this.useDiameter = false,
    this.csaIsMultipleOfPi = false,
    this.piMode = 0,
    this.unit = 'cm',
    this.p1 = '',
    this.p2 = '',
    this.typoNote = '',
  });
}

/// Complete evaluated Sector-to-Cone result.
class SectorConeResult {
  final int coneMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final String typoNotice;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<SectorConeStep> steps;
  final SectorConeCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const SectorConeResult({
    required this.coneMode,
    this.ruleRecallTitle = '',
    this.ruleRecallBody = '',
    this.typoNotice = '',
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory SectorConeResult.error({
    required int coneMode,
    required String message,
  }) {
    return SectorConeResult(
      coneMode: coneMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const SectorConeCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}