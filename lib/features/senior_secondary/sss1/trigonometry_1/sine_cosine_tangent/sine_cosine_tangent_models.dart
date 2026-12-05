/// Represents a single pedagogical step in the SS1 Sine, Cosine & Tangent solver
/// (SOH-CAH-TOA, Activity 15.1 Similarity Table, 4-Figure Tables, Obtuse Bridge,
/// Inverse Trig, Smallest-Angle Rule & Given-Ratio Expression Evaluator).
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class TrigRatioStep {
  final int stepNumber;
  final String ruleUsed; // e.g. "SOH-CAH-TOA", "4-Figure Table Lookup", "Quadrant II Supplement"
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 rule/formula recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const TrigRatioStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// A single row in the live Activity 15.1 Similar Triangles Ratio Table
/// (△ABP, △ACQ, △ADR, △AES) demonstrating that sin θ, cos θ, tan θ stay constant.
class SimilarTriTableRow {
  final String triangleName;
  final String baseAdj;
  final String oppHeight;
  final String hypLength;
  final String sinVal;
  final String cosVal;
  final String tanVal;
  final int stepIndex;

  const SimilarTriTableRow({
    required this.triangleName,
    required this.baseAdj,
    required this.oppHeight,
    required this.hypLength,
    required this.sinVal,
    required this.cosVal,
    required this.tanVal,
    required this.stepIndex,
  });
}

/// Semantic layer roles for colour-coding right-triangle SOH-CAH-TOA & Quadrant II boards.
enum TrigLayerRole {
  oppositeSide, // OPP side relative to reference angle θ (crimson red)
  adjacentSide, // ADJ side relative to reference angle θ (teal)
  hypotenuseSide, // HYP side opposite 90° (deep purple)
  auxiliaryLine, // Coordinate axes, nested triangle vertical drops, reference line (indigo)
  targetResult, // Solved angle arc, target value, or active triangle (emerald green)
  guideline, // Faint reference segments (blue-grey)
}

/// A labelled point (vertex or origin) in Euclidean Cartesian coordinates.
class TrigGeomPoint {
  final double x;
  final double y;
  final String label;
  final int stepIndex; // 1-based step when this point appears
  final double labelDx;
  final double labelDy;
  final bool isHighlight;

  const TrigGeomPoint({
    required this.x,
    required this.y,
    required this.label,
    required this.stepIndex,
    this.labelDx = 0,
    this.labelDy = -16,
    this.isHighlight = false,
  });
}

/// A straight line segment, triangle side, or coordinate axis in Cartesian coords.
class TrigGeomLine {
  final double x1;
  final double y1;
  final double x2;
  final double y2;
  final int stepIndex;
  final TrigLayerRole role;
  final bool isDashed;
  final bool arrowStart;
  final bool arrowEnd;

  /// Optional role pill drawn near the midpoint (e.g. "OPP = 6 cm", "ADJ = 8 cm", "HYP = 10 cm").
  final String midLabel;
  final double labelOffsetX;
  final double labelOffsetY;
  final List<int> activeOnSteps;

  const TrigGeomLine({
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
    required this.stepIndex,
    this.role = TrigLayerRole.hypotenuseSide,
    this.isDashed = false,
    this.arrowStart = false,
    this.arrowEnd = false,
    this.midLabel = '',
    this.labelOffsetX = 0.0,
    this.labelOffsetY = -12.0,
    this.activeOnSteps = const [],
  });
}

/// A circular angle arc (with optional translucent sector fill) in CCW radians.
class TrigGeomArc {
  final double cx;
  final double cy;
  final double radius;
  final double startAngleRad;
  final double sweepAngleRad;
  final int stepIndex;
  final TrigLayerRole role;
  final bool fillSector;
  final int arcCount; // 1 or 2 concentric arcs
  final String label;
  final double labelRadiusOffset;
  final List<int> activeOnSteps;

  const TrigGeomArc({
    required this.cx,
    required this.cy,
    required this.radius,
    required this.startAngleRad,
    required this.sweepAngleRad,
    required this.stepIndex,
    this.role = TrigLayerRole.targetResult,
    this.fillSector = true,
    this.arcCount = 1,
    this.label = '',
    this.labelRadiusOffset = 0.50,
    this.activeOnSteps = const [],
  });
}

/// A crisp 90° square right-angle corner marker at vertex (vx, vy).
class TrigGeomRightAngle {
  final double vx;
  final double vy;
  final double angle1Rad;
  final double angle2Rad;
  final double sizeWorld;
  final int stepIndex;
  final List<int> activeOnSteps;

  const TrigGeomRightAngle({
    required this.vx,
    required this.vy,
    required this.angle1Rad,
    required this.angle2Rad,
    this.sizeWorld = 0.42,
    required this.stepIndex,
    this.activeOnSteps = const [],
  });
}

/// Optional translucent shaded triangle region for visual clarity.
class TrigFilledRegion {
  final List<({double x, double y})> vertices;
  final int stepIndex;
  final TrigLayerRole role;
  final List<int> activeOnSteps;

  const TrigFilledRegion({
    required this.vertices,
    required this.stepIndex,
    this.role = TrigLayerRole.adjacentSide,
    this.activeOnSteps = const [],
  });
}

/// Encapsulates the complete interactive Euclidean trigonometry board scene.
class TrigCanvasData {
  final int totalSteps;
  final List<TrigFilledRegion> fills;
  final List<TrigGeomPoint> points;
  final List<TrigGeomLine> lines;
  final List<TrigGeomArc> arcs;
  final List<TrigGeomRightAngle> rightAngles;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const TrigCanvasData({
    this.totalSteps = 1,
    this.fills = const [],
    this.points = const [],
    this.lines = const [],
    this.arcs = const [],
    this.rightAngles = const [],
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

/// Pre-configured SS1 & WAEC Sine, Cosine & Tangent preset for instant 1-tap loading.
///
/// [sctMode] mapping:
/// - `0`: SOH-CAH-TOA Labeller & Similarity Explorer
///        (`variant 0` = Interactive Right-Triangle Labeller [p1=Vertical Leg AC, p2=Base Leg AB, p3=Hyp BC (opt), refCorner: 0=∠B, 1=∠C],
///         `variant 1` = Nested Similar Triangles Scale Demo [p1=Base AB, p2=Height BP])
/// - `1`: 4-Figure Trig Table & Calculator Evaluator (Acute & Obtuse Quadrant II)
///        p1 = angle θ in degrees (0 < θ < 180)
/// - `2`: Inverse Trig Angle Finder (sin⁻¹, cos⁻¹, tan⁻¹ & Complementary 3rd Angle)
///        `variant`: 0 = All 3 Simultaneously, 1 = sin⁻¹ only, 2 = cos⁻¹ only, 3 = tan⁻¹ only; p1 = decimal/fraction value
/// - `3`: Find Remaining Acute Angles From Sides (Smallest-Angle Rule!)
///        p1 = Leg a, p2 = Leg b, p3 = Hypotenuse c (enter 2 or 3 sides)
/// - `4`: Given One Trig Ratio → Unlock All Ratios & Evaluate Expressions
///        `variant`: 0 = Given sin θ, 1 = Given cos θ, 2 = Given tan θ
///        `exprPreset`: 0 = All 3 Ratios Only, 1 = (cos x + sin x)/(2sin x + cos x),
///                      2 = 2cos x + 3sin x, 3 = (sin θ + cos θ)/(cos θ(1 - cos θ)),
///                      4 = (sin θ - 1)/(cos θ(1 - cos θ)), 5 = Custom p·sin + q·cos + r·tan
class TrigRatioPreset {
  final String chipLabel;
  final int sctMode;
  final int variant;
  final int refCorner; // Mode 0 Variant 0: 0 = ∠B (bottom-right), 1 = ∠C (top-left)
  final int exprPreset; // Mode 4 expression selector (0..5)
  final String p1;
  final String p2;
  final String p3;
  final String p4; // Custom linear coeff p (Mode 4 exprPreset 5)
  final String p5; // Custom linear coeff q
  final String p6; // Custom linear coeff r

  const TrigRatioPreset({
    required this.chipLabel,
    required this.sctMode,
    this.variant = 0,
    this.refCorner = 0,
    this.exprPreset = 0,
    this.p1 = '',
    this.p2 = '',
    this.p3 = '',
    this.p4 = '',
    this.p5 = '',
    this.p6 = '',
  });
}

/// Complete evaluated Sine, Cosine & Tangent result with rule recall,
/// optional similarity table, verified answers, protocol, steps, and board scene.
class TrigRatioResult {
  final int sctMode;
  final int variant;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final List<SimilarTriTableRow> similarityTableRows;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<TrigRatioStep> steps;
  final TrigCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const TrigRatioResult({
    required this.sctMode,
    this.variant = 0,
    this.ruleRecallTitle = '',
    this.ruleRecallBody = '',
    this.similarityTableRows = const [],
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory TrigRatioResult.error({
    required int sctMode,
    int variant = 0,
    required String message,
  }) {
    return TrigRatioResult(
      sctMode: sctMode,
      variant: variant,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const TrigCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}