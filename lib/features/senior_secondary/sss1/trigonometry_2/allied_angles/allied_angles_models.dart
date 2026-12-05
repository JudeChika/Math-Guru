/// Represents a single zero-skipped-step pedagogical card in the SS1
/// Trigonometry (2) — Trigonometric Ratios of Allied Angles solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class AlliedAngleStep {
  final int stepNumber;
  final String ruleUsed; // e.g. "Rule 1: ASTC Sign", "Rule 2: Keep vs. Swap", "Divide by cos θ"
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 rule/theorem recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const AlliedAngleStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// A single row in the overflow-safe 4-Quadrant Allied-Angle Reference Matrix.
/// Each cell stores the target [anchorIndex] and [fnIndex] so tapping ANY cell
/// immediately launches its live 4-step proof on the unit circle!
class AlliedMatrixRow {
  final int fnIndex; // 0=sin, 1=cos, 2=tan, 3=cosec, 4=sec, 5=cot
  final String fnLabel;
  final List<({int anchorIndex, String exprLaTeX, String resultLaTeX})> cells;

  const AlliedMatrixRow({
    required this.fnIndex,
    required this.fnLabel,
    required this.cells,
  });
}

/// Semantic layer roles for colour-coding the Allied-Angle Unit Circle board.
enum AlliedLayerRole {
  axisLine, // Ox / Oy axes (blue-grey)
  unitCircle, // Unit circle circumference (deep purple)
  referenceRay, // Base acute angle θ in Q1 (teal)
  alliedRay, // Primary allied / first solution ray OP₁ (crimson red)
  secondRay, // Second solution ray OP₂ in 0° ≤ θ ≤ 360° (indigo)
  anchorAxis, // Highlighted horizontal (180°/360° KEEP) or vertical (90°/270° SWAP) axis (deep orange)
  angleArc, // Rotation spiral / acute α arc (emerald green)
  guideline, // Dashed perpendicular projection drops (blue-grey)
}

/// A labelled point (O, P, P₁, P₂, or projection foot) in Cartesian coordinates.
class AlliedGeomPoint {
  final double x;
  final double y;
  final String label;
  final int stepIndex; // 1-based step when this point appears
  final double labelDx;
  final double labelDy;
  final bool isHighlight;

  const AlliedGeomPoint({
    required this.x,
    required this.y,
    required this.label,
    required this.stepIndex,
    this.labelDx = 0,
    this.labelDy = -16,
    this.isHighlight = false,
  });
}

/// A straight line segment, terminal ray, highlighted anchor axis, or projection drop.
class AlliedGeomLine {
  final double x1;
  final double y1;
  final double x2;
  final double y2;
  final int stepIndex;
  final AlliedLayerRole role;
  final bool isDashed;
  final bool arrowEnd;
  final String midLabel;
  final double labelOffsetX;
  final double labelOffsetY;
  final List<int> activeOnSteps;

  const AlliedGeomLine({
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
    required this.stepIndex,
    this.role = AlliedLayerRole.alliedRay,
    this.isDashed = false,
    this.arrowEnd = false,
    this.midLabel = '',
    this.labelOffsetX = 0.0,
    this.labelOffsetY = -12.0,
    this.activeOnSteps = const [],
  });
}

/// A general rotation arc or multi-turn spiral starting from +Ox (0°).
class AlliedGeomSpiral {
  final double startRadius;
  final double endRadius;
  final double totalSweepDeg; // Positive = CCW, Negative = CW
  final int stepIndex;
  final AlliedLayerRole role;
  final String label;
  final List<int> activeOnSteps;

  const AlliedGeomSpiral({
    this.startRadius = 0.22,
    this.endRadius = 0.42,
    required this.totalSweepDeg,
    required this.stepIndex,
    required this.role,
    this.label = '',
    this.activeOnSteps = const [],
  });
}

/// An acute reference-angle arc marker in CCW radians.
class AlliedGeomArc {
  final double cx;
  final double cy;
  final double radius;
  final double startAngleRad;
  final double sweepAngleRad;
  final int stepIndex;
  final AlliedLayerRole role;
  final bool fillSector;
  final String label;
  final double labelRadiusOffset;
  final List<int> activeOnSteps;

  const AlliedGeomArc({
    required this.cx,
    required this.cy,
    required this.radius,
    required this.startAngleRad,
    required this.sweepAngleRad,
    required this.stepIndex,
    this.role = AlliedLayerRole.angleArc,
    this.fillSector = true,
    this.label = '',
    this.labelRadiusOffset = 0.24,
    this.activeOnSteps = const [],
  });
}

/// A crisp 90° square corner marker at the projection foot on the x-axis.
class AlliedGeomRightAngle {
  final double vx;
  final double vy;
  final double angle1Rad;
  final double angle2Rad;
  final double sizeWorld;
  final int stepIndex;

  const AlliedGeomRightAngle({
    required this.vx,
    required this.vy,
    required this.angle1Rad,
    required this.angle2Rad,
    this.sizeWorld = 0.13,
    required this.stepIndex,
  });
}

/// Optional shaded reference triangle region on the unit circle.
class AlliedFilledRegion {
  final List<({double x, double y})> vertices;
  final int stepIndex;
  final AlliedLayerRole role;
  final List<int> activeOnSteps;

  const AlliedFilledRegion({
    required this.vertices,
    required this.stepIndex,
    this.role = AlliedLayerRole.referenceRay,
    this.activeOnSteps = const [],
  });
}

/// Encapsulates the complete interactive Cartesian Unit Circle board scene.
class AlliedCanvasData {
  final int totalSteps;
  final List<int> highlightQuadrants; // 1..4 softly shaded
  final List<AlliedFilledRegion> fills;
  final List<AlliedGeomPoint> points;
  final List<AlliedGeomLine> lines;
  final List<AlliedGeomSpiral> spirals;
  final List<AlliedGeomArc> arcs;
  final List<AlliedGeomRightAngle> rightAngles;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const AlliedCanvasData({
    this.totalSteps = 1,
    this.highlightQuadrants = const [],
    this.fills = const [],
    this.points = const [],
    this.lines = const [],
    this.spirals = const [],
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

/// Pre-configured SS1 & WAEC Allied Angles preset for instant 1-tap loading.
///
/// [alliedMode] mapping:
/// - `0`: 2-Rule Allied-Angle Derivation Machine (All 42+ Identities!)
///        `fnIndex`: 0=sin, 1=cos, 2=tan, 3=cosec, 4=sec, 5=cot
///        `anchorIndex`: 0=(90°−θ), 1=(90°+θ), 2=(180°−θ), 3=(180°+θ),
///                       4=(270°−θ), 5=(270°+θ), 6=(360°−θ), 7=(360°+θ), 8=(−θ)
///        `p1`: optional acute test angle θ (default 25°)
/// - `1`: Allied-Angle Multi-Turn & Dual-Path Evaluator (Horizontal KEEP vs Vertical SWAP!)
///        `fnIndex`: 0=sin, 1=cos, 2=tan; `p1`: angle in degrees (e.g. "780", "294", "198", "326")
/// - `2`: Linear Trig Equation Solver in 0° ≤ θ ≤ 360° (Ex. 16.2 #2, #3, #5, #6, #7, #8)
///        `eqVariant`: 0 = Single Fn (a·fn(θ) + b = c; fnIndex 0..2, p1=a, p2=b, p3=c),
///                     1 = Homogeneous (a·sin θ = b·cos θ; p1=a, p2=b),
///                     2 = Co-Function (sin θ = cos β if fnIndex=0, cos θ = sin β if fnIndex=1; p1=β°)
/// - `3`: Interactive 4-Quadrant Allied-Angle Reference Matrix (p. 222 Summary)
///        `matrixQuad`: 0=Q1, 1=Q2, 2=Q3, 3=Q4
class AlliedAnglePreset {
  final String chipLabel;
  final int alliedMode;
  final int fnIndex;
  final int anchorIndex;
  final int eqVariant;
  final int matrixQuad;
  final String p1;
  final String p2;
  final String p3;

  const AlliedAnglePreset({
    required this.chipLabel,
    required this.alliedMode,
    this.fnIndex = 0,
    this.anchorIndex = 0,
    this.eqVariant = 0,
    this.matrixQuad = 0,
    this.p1 = '',
    this.p2 = '',
    this.p3 = '',
  });
}

/// Complete evaluated Allied Angles result.
class AlliedAngleResult {
  final int alliedMode;
  final int matrixQuad;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final List<String> matrixHeaders;
  final List<AlliedMatrixRow> matrixRows;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<AlliedAngleStep> steps;
  final AlliedCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const AlliedAngleResult({
    required this.alliedMode,
    this.matrixQuad = 0,
    this.ruleRecallTitle = '',
    this.ruleRecallBody = '',
    this.matrixHeaders = const [],
    this.matrixRows = const [],
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory AlliedAngleResult.error({
    required int alliedMode,
    required String message,
  }) {
    return AlliedAngleResult(
      alliedMode: alliedMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const AlliedCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}