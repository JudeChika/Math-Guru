/// Represents a single zero-skipped-step pedagogical card in the SS1
/// Trigonometry (2) — Introduction (General Angles, Rotation Direction,
/// Quadrants, Coterminal & Related Acute Angles) solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class GenAngleStep {
  final int stepNumber;
  final String ruleUsed; // e.g. "Rotation Direction", "Add 360°", "x-Axis Reference Drop"
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 rule/concept recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const GenAngleStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// A single interactive row for Table 16.1 (sin, cos, tan of special/negative angles)
/// or Table 16.2 (Quadrant & Related Acute Angle equivalents).
/// Tapping any row on screen spotlights that exact angle on the unit circle!
class GenAngleTableRow {
  final double angleDeg;
  final String angleLabel;
  final String col1LaTeX; // Table 16.1: sin θ | Table 16.2: Principal Angle θ_p
  final String col2LaTeX; // Table 16.1: cos θ | Table 16.2: Quadrant
  final String col3LaTeX; // Table 16.1: tan θ | Table 16.2: Related Acute α

  const GenAngleTableRow({
    required this.angleDeg,
    required this.angleLabel,
    required this.col1LaTeX,
    required this.col2LaTeX,
    required this.col3LaTeX,
  });
}

/// Semantic layer roles for colour-coding the Cartesian Unit Circle board.
enum GenAngleLayerRole {
  axisLine, // Cartesian Ox / Oy axes (blue-grey / indigo)
  unitCircle, // Unit circle circumference & 12-sector wheel (deep purple)
  terminalRay, // Rotating pointer OP (crimson red)
  positiveSpiral, // Anticlockwise positive rotation spiral (emerald green)
  negativeSpiral, // Clockwise negative rotation spiral (deep orange / red)
  referenceTriangle, // Perpendicular drop strictly to x-axis & acute angle α (teal)
  guideline, // Secondary / clock-face 30° spokes (blue-grey)
}

/// A labelled point (origin O, terminal point P, or x-axis foot M) in Cartesian coords.
class GenAnglePoint {
  final double x;
  final double y;
  final String label;
  final int stepIndex; // 1-based step when this point appears
  final double labelDx;
  final double labelDy;
  final bool isHighlight;

  const GenAnglePoint({
    required this.x,
    required this.y,
    required this.label,
    required this.stepIndex,
    this.labelDx = 0,
    this.labelDy = -16,
    this.isHighlight = false,
  });
}

/// A straight line segment, ray, or perpendicular drop in Cartesian coordinates.
class GenAngleLine {
  final double x1;
  final double y1;
  final double x2;
  final double y2;
  final int stepIndex;
  final GenAngleLayerRole role;
  final bool isDashed;
  final bool arrowStart;
  final bool arrowEnd;
  final String midLabel;
  final double labelOffsetX;
  final double labelOffsetY;
  final List<int> activeOnSteps;

  const GenAngleLine({
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
    required this.stepIndex,
    this.role = GenAngleLayerRole.terminalRay,
    this.isDashed = false,
    this.arrowStart = false,
    this.arrowEnd = false,
    this.midLabel = '',
    this.labelOffsetX = 0.0,
    this.labelOffsetY = -12.0,
    this.activeOnSteps = const [],
  });
}

/// An Archimedean rotation spiral starting from 0° (+Ox) and sweeping through
/// ANY positive (anticlockwise) or negative (clockwise) angle — including
/// multi-turn angles such as +400° or -326°!
class GenAngleSpiral {
  final double startRadius;
  final double endRadius;
  final double totalSweepDeg; // Positive = CCW (green), Negative = CW (red)
  final int stepIndex;
  final GenAngleLayerRole role;
  final String label;
  final List<int> activeOnSteps;

  const GenAngleSpiral({
    this.startRadius = 0.24,
    this.endRadius = 0.48,
    required this.totalSweepDeg,
    required this.stepIndex,
    required this.role,
    this.label = '',
    this.activeOnSteps = const [],
  });
}

/// A circular acute-angle marker arc (strictly to the x-axis) in CCW radians.
class GenAngleArc {
  final double cx;
  final double cy;
  final double radius;
  final double startAngleRad;
  final double sweepAngleRad;
  final int stepIndex;
  final GenAngleLayerRole role;
  final bool fillSector;
  final String label;
  final double labelRadiusOffset;
  final List<int> activeOnSteps;

  const GenAngleArc({
    required this.cx,
    required this.cy,
    required this.radius,
    required this.startAngleRad,
    required this.sweepAngleRad,
    required this.stepIndex,
    this.role = GenAngleLayerRole.referenceTriangle,
    this.fillSector = true,
    this.label = '',
    this.labelRadiusOffset = 0.28,
    this.activeOnSteps = const [],
  });
}

/// A crisp 90° right-angle corner marker at the x-axis foot M(x, 0).
class GenAngleRightAngle {
  final double vx;
  final double vy;
  final double angle1Rad;
  final double angle2Rad;
  final double sizeWorld;
  final int stepIndex;

  const GenAngleRightAngle({
    required this.vx,
    required this.vy,
    required this.angle1Rad,
    required this.angle2Rad,
    this.sizeWorld = 0.14,
    required this.stepIndex,
  });
}

/// Shaded reference triangle O-M-P dropped strictly to the x-axis.
class GenAngleFilledRegion {
  final List<({double x, double y})> vertices;
  final int stepIndex;
  final GenAngleLayerRole role;
  final List<int> activeOnSteps;

  const GenAngleFilledRegion({
    required this.vertices,
    required this.stepIndex,
    this.role = GenAngleLayerRole.referenceTriangle,
    this.activeOnSteps = const [],
  });
}

/// Encapsulates the complete interactive Cartesian Unit Circle board scene.
class GenAngleCanvasData {
  final int totalSteps;
  final bool showUnitCircle;
  final bool show12SectorClockWheel;
  final int highlightQuadrant; // 0 = none/axis, 1..4 = Q1..Q4 shaded softly
  final List<GenAngleFilledRegion> fills;
  final List<GenAnglePoint> points;
  final List<GenAngleLine> lines;
  final List<GenAngleSpiral> spirals;
  final List<GenAngleArc> arcs;
  final List<GenAngleRightAngle> rightAngles;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const GenAngleCanvasData({
    this.totalSteps = 1,
    this.showUnitCircle = true,
    this.show12SectorClockWheel = false,
    this.highlightQuadrant = 0,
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

/// Pre-configured SS1 & WAEC General Angles Intro preset for instant 1-tap loading.
///
/// [introMode] mapping:
/// - `0`: Quadrant & Rotation Direction Explorer (any angle in [-1080°, +1080°])
/// - `1`: Coterminal & Related Acute Angle Converter (multi-turn & negative angles)
/// - `2`: Interactive Table 16.1 & Table 16.2 Batch Builder
///        (`variant 0` = Table 16.1 Trig Ratios; `variant 1` = Table 16.2 Quadrants & Acute)
/// - `3`: Negative & Multi-Turn Trig Evaluator (`variant`: 0=All 3, 1=sin, 2=cos, 3=tan)
/// - `4`: 12-Sector Clock-Face Activity Visualizer (30° steps, + vs − turns)
class GenAnglePreset {
  final String chipLabel;
  final int introMode;
  final int variant;
  final String p1; // Angle in degrees (e.g. "195", "-326", "400")
  final String p2; // Optional 2nd angle for Mode 4 comparison (e.g. "-30")

  const GenAnglePreset({
    required this.chipLabel,
    required this.introMode,
    this.variant = 0,
    this.p1 = '',
    this.p2 = '',
  });
}

/// Complete evaluated General Angles Introduction result.
class GenAngleResult {
  final int introMode;
  final int variant;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final bool isTable161; // Controls column headers when tableRows is non-empty
  final List<GenAngleTableRow> tableRows;
  final double? selectedTableAngle;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<GenAngleStep> steps;
  final GenAngleCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const GenAngleResult({
    required this.introMode,
    this.variant = 0,
    this.ruleRecallTitle = '',
    this.ruleRecallBody = '',
    this.isTable161 = false,
    this.tableRows = const [],
    this.selectedTableAngle,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory GenAngleResult.error({
    required int introMode,
    int variant = 0,
    required String message,
  }) {
    return GenAngleResult(
      introMode: introMode,
      variant: variant,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const GenAngleCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}