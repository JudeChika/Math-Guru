/// Represents a single zero-skipped-step pedagogical card in the SS1
/// Trigonometry (2) — Trigonometric Ratios of Angles Between 0° and 360° solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class Ratios360Step {
  final int stepNumber;
  final String ruleUsed; // e.g. "Coordinate Projection", "ASTC Sign Rule", "Pythagoras Surd"
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 rule/theorem recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const Ratios360Step({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// A single row in the Fixed Interactive Table 16.4 (Special Angles in All 4 Quadrants).
/// Note: Fixes the textbook's Q3 header typo (`θ - 180°` → exact `180° + θ`).
class SpecialQuadRow {
  final String label; // "sin", "cos", "tan"
  final int baseAngleDeg; // 30, 60, or 45
  final String q1LaTeX; // θ
  final String q2LaTeX; // 180° - θ
  final String q3LaTeX; // 180° + θ
  final String q4LaTeX; // 360° - θ

  const SpecialQuadRow({
    required this.label,
    required this.baseAngleDeg,
    required this.q1LaTeX,
    required this.q2LaTeX,
    required this.q3LaTeX,
    required this.q4LaTeX,
  });
}

/// Semantic layer roles for colour-coding Cartesian projection & ASTC unit-circle diagrams.
enum Ratios360LayerRole {
  axisLine, // Ox / Oy Cartesian axes (blue-grey)
  unitCircle, // Circle circumference (deep purple)
  radiusOp, // Primary terminal radius OP (crimson red)
  secondRay, // Secondary valid-quadrant ray OP₂ in full-circle mode (indigo)
  projX, // Horizontal projection OR = ±x on Ox (teal)
  projY, // Vertical projection OQ = ±y on Oy (deep orange / amber)
  angleArc, // General rotation arc θ or acute angle α (emerald green)
  guideline, // Dashed rectangle projection lines PR, PQ (blue-grey)
}

/// A labelled point (O, P, Q, R, or P₂) in unit-circle Cartesian coordinates.
class Ratios360Point {
  final double x;
  final double y;
  final String label;
  final int stepIndex; // 1-based step when this point appears
  final double labelDx;
  final double labelDy;
  final bool isHighlight;

  const Ratios360Point({
    required this.x,
    required this.y,
    required this.label,
    required this.stepIndex,
    this.labelDx = 0,
    this.labelDy = -16,
    this.isHighlight = false,
  });
}

/// A straight line segment, radius ray, or orthogonal projection drop.
class Ratios360Line {
  final double x1;
  final double y1;
  final double x2;
  final double y2;
  final int stepIndex;
  final Ratios360LayerRole role;
  final bool isDashed;
  final bool arrowEnd;
  final String midLabel;
  final double labelOffsetX;
  final double labelOffsetY;
  final List<int> activeOnSteps;

  const Ratios360Line({
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
    required this.stepIndex,
    this.role = Ratios360LayerRole.radiusOp,
    this.isDashed = false,
    this.arrowEnd = false,
    this.midLabel = '',
    this.labelOffsetX = 0.0,
    this.labelOffsetY = -12.0,
    this.activeOnSteps = const [],
  });
}

/// A rotation arc (or spiral for negative/multi-turn angles) starting from +Ox.
class Ratios360Spiral {
  final double startRadius;
  final double endRadius;
  final double totalSweepDeg; // Positive = CCW, Negative = CW
  final int stepIndex;
  final Ratios360LayerRole role;
  final String label;
  final List<int> activeOnSteps;

  const Ratios360Spiral({
    this.startRadius = 0.24,
    this.endRadius = 0.38,
    required this.totalSweepDeg,
    required this.stepIndex,
    required this.role,
    this.label = '',
    this.activeOnSteps = const [],
  });
}

/// An acute reference-angle arc α measured strictly to the horizontal x-axis.
class Ratios360Arc {
  final double cx;
  final double cy;
  final double radius;
  final double startAngleRad;
  final double sweepAngleRad;
  final int stepIndex;
  final Ratios360LayerRole role;
  final bool fillSector;
  final String label;
  final double labelRadiusOffset;
  final List<int> activeOnSteps;

  const Ratios360Arc({
    required this.cx,
    required this.cy,
    required this.radius,
    required this.startAngleRad,
    required this.sweepAngleRad,
    required this.stepIndex,
    this.role = Ratios360LayerRole.angleArc,
    this.fillSector = true,
    this.label = '',
    this.labelRadiusOffset = 0.24,
    this.activeOnSteps = const [],
  });
}

/// A crisp 90° right-angle corner marker at projection foot R(x, 0).
class Ratios360RightAngle {
  final double vx;
  final double vy;
  final double angle1Rad;
  final double angle2Rad;
  final double sizeWorld;
  final int stepIndex;

  const Ratios360RightAngle({
    required this.vx,
    required this.vy,
    required this.angle1Rad,
    required this.angle2Rad,
    this.sizeWorld = 0.13,
    required this.stepIndex,
  });
}

/// Soft shaded reference triangle fill O-R-P inside the Cartesian plane.
class Ratios360FilledRegion {
  final List<({double x, double y})> vertices;
  final int stepIndex;
  final Ratios360LayerRole role;
  final List<int> activeOnSteps;

  const Ratios360FilledRegion({
    required this.vertices,
    required this.stepIndex,
    this.role = Ratios360LayerRole.projX,
    this.activeOnSteps = const [],
  });
}

/// Encapsulates the complete interactive Cartesian Unit Circle & ASTC board scene.
class Ratios360CanvasData {
  final int totalSteps;
  final List<int> highlightQuadrants; // 1..4 shaded softly (supports 2 quadrants in Mode 3/4!)
  final bool showAstcBadges;
  final List<Ratios360FilledRegion> fills;
  final List<Ratios360Point> points;
  final List<Ratios360Line> lines;
  final List<Ratios360Spiral> spirals;
  final List<Ratios360Arc> arcs;
  final List<Ratios360RightAngle> rightAngles;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const Ratios360CanvasData({
    this.totalSteps = 1,
    this.highlightQuadrants = const [],
    this.showAstcBadges = true,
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

/// Pre-configured SS1, WAEC & Cowbell Maths preset for instant 1-tap loading.
///
/// [ratioMode] mapping:
/// - `0`: Unit-Circle Projection & ASTC Sign Proof Studio (Figs. 16.7–16.10 & Table 16.3)
///        `variant`: 0=Q1, 1=Q2, 2=Q3, 3=Q4; optional angle in `p1`
/// - `1`: Acute Equivalent & 4-Figure Table Evaluator (Examples 3 & 4)
///        `variant`: 0=All 3 (sin, cos, tan), 1=sin, 2=cos, 3=tan; `p1` = angle θ
/// - `2`: Special Angles in All 4 Quadrants Explorer (Example 7 — Fixed Table 16.4)
///        `p1` = focus special angle (e.g. "150", "210", "315", "300")
/// - `3`: Given One Ratio → Multi-Quadrant Exact Ratios & Expressions (Examples 5–6 & Ex. 16.1 #5–#10)
///        `variant`: 0=Given sin, 1=Given cos, 2=Given tan
///        `domainMode`: 0=Acute Only (0° < θ < 90°), 1=Full Circle (0° ≤ θ ≤ 360°)
///        `exprPreset`: 0=Other 2 Ratios, 1=sin x & cos 2x, 2=sin x + cos 2x,
///                      3=sin θ + tan θ (3 s.f.), 4=Trick: sin θ = cos θ → tan 2θ
/// - `4`: Cross-Ratio Equation Solver (Example 8 Cowbell Maths)
///        `variant`: LHS fn (0=sin x, 1=cos x, 2=tan x), `rhsFn`: RHS fn (0=sin, 1=cos, 2=tan), `p1`: angle β°
class Ratios360Preset {
  final String chipLabel;
  final int ratioMode;
  final int variant;
  final int domainMode; // Mode 3: 0=Acute Q1, 1=Full Circle 0°..360°
  final int exprPreset; // Mode 3: 0..4
  final int rhsFn; // Mode 4: 0=sin, 1=cos, 2=tan
  final String p1;

  const Ratios360Preset({
    required this.chipLabel,
    required this.ratioMode,
    this.variant = 0,
    this.domainMode = 0,
    this.exprPreset = 0,
    this.rhsFn = 2,
    this.p1 = '',
  });
}

/// Complete evaluated Ratios 0° to 360° result.
class Ratios360Result {
  final int ratioMode;
  final int variant;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final bool showTable163Astc;
  final List<SpecialQuadRow> table164Rows;
  final int? selectedSpecialDeg;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<Ratios360Step> steps;
  final Ratios360CanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const Ratios360Result({
    required this.ratioMode,
    this.variant = 0,
    this.ruleRecallTitle = '',
    this.ruleRecallBody = '',
    this.showTable163Astc = false,
    this.table164Rows = const [],
    this.selectedSpecialDeg,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory Ratios360Result.error({
    required int ratioMode,
    int variant = 0,
    required String message,
  }) {
    return Ratios360Result(
      ratioMode: ratioMode,
      variant: variant,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const Ratios360CanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}