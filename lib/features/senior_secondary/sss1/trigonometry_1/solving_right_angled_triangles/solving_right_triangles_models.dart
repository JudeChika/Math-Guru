/// Represents a single pedagogical step in the SS1 Solving Problems on
/// Right-Angled Triangles solver (Single Triangle SOH-CAH-TOA, Altitude-Split
/// & Stacked Triangles, Double Elevation Triangles, Ladders/Hills, and
/// Angles of Elevation/Depression with Eye-Height Guardrails).
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class RightTriStep {
  final int stepNumber;
  final String ruleUsed; // e.g. "SOH-CAH-TOA Decision Tree", "Z-Shape Alternate ∠", "Add Eye Height!"
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 rule/strategy recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const RightTriStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// Semantic layer roles for colour-coding right-triangle application diagrams.
enum RightTriLayerRole {
  oppositeSide, // Vertical wall / pole / OPP side (crimson red)
  adjacentSide, // Horizontal ground / shadow / ADJ side (teal)
  hypotenuseSide, // Ladder / slope / line-of-sight / HYP side (deep purple)
  auxiliaryLine, // Altitude drop, observer eye-level line, Z-shape horizontal (indigo)
  targetResult, // Solved unknown distance, height, or angle (emerald green)
  guideline, // Ground line, sun rays, reference extensions (blue-grey)
}

/// A labelled point (vertex, foot of pole, observer eye E, etc.) in Cartesian coords.
class RightTriPoint {
  final double x;
  final double y;
  final String label;
  final int stepIndex; // 1-based step when this point appears
  final double labelDx;
  final double labelDy;
  final bool isHighlight;

  const RightTriPoint({
    required this.x,
    required this.y,
    required this.label,
    required this.stepIndex,
    this.labelDx = 0,
    this.labelDy = -16,
    this.isHighlight = false,
  });
}

/// A straight line segment, ladder, pole, ground rail, or line-of-sight ray.
class RightTriLine {
  final double x1;
  final double y1;
  final double x2;
  final double y2;
  final int stepIndex;
  final RightTriLayerRole role;
  final bool isDashed;
  final bool arrowStart;
  final bool arrowEnd;

  /// Optional parallel chevrons (`0` = none, `1` = `>`) for Z-shape depression proofs.
  final int parallelChevrons;

  final String midLabel;
  final double labelOffsetX;
  final double labelOffsetY;
  final List<int> activeOnSteps;

  const RightTriLine({
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
    required this.stepIndex,
    this.role = RightTriLayerRole.hypotenuseSide,
    this.isDashed = false,
    this.arrowStart = false,
    this.arrowEnd = false,
    this.parallelChevrons = 0,
    this.midLabel = '',
    this.labelOffsetX = 0.0,
    this.labelOffsetY = -12.0,
    this.activeOnSteps = const [],
  });
}

/// A circular angle arc (with optional translucent filled wedge) in CCW radians.
class RightTriArc {
  final double cx;
  final double cy;
  final double radius;
  final double startAngleRad;
  final double sweepAngleRad;
  final int stepIndex;
  final RightTriLayerRole role;
  final bool fillSector;
  final int arcCount; // 1 or 2 concentric arcs
  final String label;
  final double labelRadiusOffset;
  final List<int> activeOnSteps;

  const RightTriArc({
    required this.cx,
    required this.cy,
    required this.radius,
    required this.startAngleRad,
    required this.sweepAngleRad,
    required this.stepIndex,
    this.role = RightTriLayerRole.targetResult,
    this.fillSector = true,
    this.arcCount = 1,
    this.label = '',
    this.labelRadiusOffset = 0.52,
    this.activeOnSteps = const [],
  });
}

/// A crisp 90° square right-angle corner marker at vertex (vx, vy).
class RightTriRightAngle {
  final double vx;
  final double vy;
  final double angle1Rad;
  final double angle2Rad;
  final double sizeWorld;
  final int stepIndex;
  final List<int> activeOnSteps;

  const RightTriRightAngle({
    required this.vx,
    required this.vy,
    required this.angle1Rad,
    required this.angle2Rad,
    this.sizeWorld = 0.42,
    required this.stepIndex,
    this.activeOnSteps = const [],
  });
}

/// Optional soft translucent triangle fill for clear visual separation of sub-triangles.
class RightTriFilledRegion {
  final List<({double x, double y})> vertices;
  final int stepIndex;
  final RightTriLayerRole role;
  final List<int> activeOnSteps;

  const RightTriFilledRegion({
    required this.vertices,
    required this.stepIndex,
    this.role = RightTriLayerRole.adjacentSide,
    this.activeOnSteps = const [],
  });
}

/// Encapsulates the complete interactive Euclidean right-triangle problem scene.
class RightTriCanvasData {
  final int totalSteps;
  final List<RightTriFilledRegion> fills;
  final List<RightTriPoint> points;
  final List<RightTriLine> lines;
  final List<RightTriArc> arcs;
  final List<RightTriRightAngle> rightAngles;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const RightTriCanvasData({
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

/// Pre-configured SS1, WAEC, NECO & JAMB Right-Angled Triangle preset for 1-tap loading.
///
/// [solveMode] mapping:
/// - `0`: Complete Single Right-Triangle Solver (1 Side + 1 Acute Angle)
///        `variant`: 0 = OPP known, 1 = ADJ known, 2 = HYP known; p1 = known side, p2 = acute angle θ
/// - `1`: Altitude-Split & Stacked Right Triangles
///        `variant 0`: Altitude Dropped From 90° Apex (Example 3: p1=|XY|, p2=∠Y)
///        `variant 1`: Stacked Right Triangles Sharing Base (Example 20 WAEC: p1=Base |AB|, p2=Outer Hyp |AD|, p3=Inner ∠ACB)
/// - `2`: Double Right Triangles With Two Elevation / Base Angles
///        `variant 0`: Full Base |PQ| + Outer ∠P + Inner ∠S (Example 19: p1=|PQ|, p2=∠P, p3=∠S)
///        `variant 1`: Shared Height h + Outer ∠ + Inner ∠ (Ex. 15.3 #6b: p1=Height, p2=Outer ∠, p3=Inner ∠)
///        `variant 2`: Observer Separation |AB| + Outer ∠ + Inner ∠ (Ex. 15.2 #6: p1=|AB|, p2=Outer ∠, p3=Inner ∠)
///        `variant 3`: Back-to-Back Right Triangles (Ex. 15.3 #6c: p1=Left Hyp, p2=Left ∠, p3=Right ∠)
/// - `3`: Ladders, Walls, Sloping Hills & JAMB Tangent-Ladder
///        `variant 0`: Ladder With GROUND Angle (p1=Ladder L, p2=Ground ∠)
///        `variant 1`: Ladder With VERTICAL WALL Angle Trap! (WAEC: p1=Wall Height H, p2=Wall ∠)
///        `variant 2`: Sloping Hill Walk (p1=Slope Distance D, p2=Slope ∠)
///        `variant 3`: JAMB Tangent-Ladder Combo (p1=tan θ, p2=Foot Distance)
/// - `4`: Angle of Elevation, Depression, Shadows & Eye-Height Guardrail
///        `variant 0`: Angle of Depression / Elevation (p1=Vertical Height, p2=Horizontal Distance)
///        `variant 1`: Sun Altitude & Pole Shadow (NECO: p1=Pole Height, p2=Sun Altitude ∠)
///        `variant 2`: Observer With Eye Height (WAEC: p1=Eye Height e, p2=Horiz Distance d, p3=Elevation ∠)
class RightTriPreset {
  final String chipLabel;
  final int solveMode;
  final int variant;
  final String p1;
  final String p2;
  final String p3;
  final String unit;

  const RightTriPreset({
    required this.chipLabel,
    required this.solveMode,
    this.variant = 0,
    this.p1 = '',
    this.p2 = '',
    this.p3 = '',
    this.unit = 'cm',
  });
}

/// Complete evaluated Solving Right-Angled Triangles result.
class RightTriResult {
  final int solveMode;
  final int variant;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<RightTriStep> steps;
  final RightTriCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const RightTriResult({
    required this.solveMode,
    this.variant = 0,
    this.ruleRecallTitle = '',
    this.ruleRecallBody = '',
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory RightTriResult.error({
    required int solveMode,
    int variant = 0,
    required String message,
  }) {
    return RightTriResult(
      solveMode: solveMode,
      variant: variant,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const RightTriCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}