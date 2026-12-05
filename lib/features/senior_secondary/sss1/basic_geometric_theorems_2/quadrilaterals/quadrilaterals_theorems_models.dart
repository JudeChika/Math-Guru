/// Represents a single pedagogical step in the SS1 Basic Geometric Theorems (2)
/// Quadrilaterals solver (6 Families, Properties, Hierarchy & Angle/Area Solvers).
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class QuadThmStep {
  final int stepNumber;
  final String ruleUsed; // e.g. "Opposite Angles Equal", "Diagonals Meet at 90°", "Z-Shape"
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 property/rule recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const QuadThmStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// Semantic layer roles for colour-coding quadrilateral diagrams during playback.
enum QuadThmLayerRole {
  baseShape, // Primary quadrilateral sides (crimson red)
  auxiliaryLine, // Diagonals, lines of symmetry, extended base (deep purple)
  highlightShape, // Known angles, parallel pairs, or sub-triangles (teal)
  targetResult, // Solved unknown angles, half-perimeter, or height (emerald green)
  guideline, // Faint reference segments (blue-grey)
}

/// A labelled point (vertex or diagonal intersection) in Euclidean coordinates.
class QuadThmPoint {
  final double x;
  final double y;
  final String label;
  final int stepIndex; // 1-based step when this point appears
  final double labelDx;
  final double labelDy;
  final bool isHighlight;

  const QuadThmPoint({
    required this.x,
    required this.y,
    required this.label,
    required this.stepIndex,
    this.labelDx = 0,
    this.labelDy = -16,
    this.isHighlight = false,
  });
}

/// A straight line segment, side, diagonal, symmetry axis, or extended ray.
class QuadThmLine {
  final double x1;
  final double y1;
  final double x2;
  final double y2;
  final int stepIndex;
  final QuadThmLayerRole role;
  final bool isDashed;
  final bool arrowStart;
  final bool arrowEnd;

  /// Parallel chevrons at midpoint (`0` = none, `1` = `>`, `2` = `>>`, `3` = `>>>`).
  final int parallelChevrons;

  /// Equal-side perpendicular ticks at midpoint (`0` = none, `1` = `|`, `2` = `||`).
  final int equalTickMarks;

  final String midLabel;
  final double labelOffsetY;
  final List<int> activeOnSteps;

  const QuadThmLine({
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
    required this.stepIndex,
    this.role = QuadThmLayerRole.baseShape,
    this.isDashed = false,
    this.arrowStart = false,
    this.arrowEnd = false,
    this.parallelChevrons = 0,
    this.equalTickMarks = 0,
    this.midLabel = '',
    this.labelOffsetY = -12.0,
    this.activeOnSteps = const [],
  });
}

/// A circular angle arc (with optional translucent sector fill) in CCW radians.
class QuadThmArc {
  final double cx;
  final double cy;
  final double radius;
  final double startAngleRad;
  final double sweepAngleRad;
  final int stepIndex;
  final QuadThmLayerRole role;
  final bool fillSector;
  final bool isDoubleArc;
  final String label;
  final double labelRadiusOffset;
  final List<int> activeOnSteps;

  const QuadThmArc({
    required this.cx,
    required this.cy,
    required this.radius,
    required this.startAngleRad,
    required this.sweepAngleRad,
    required this.stepIndex,
    this.role = QuadThmLayerRole.highlightShape,
    this.fillSector = true,
    this.isDoubleArc = false,
    this.label = '',
    this.labelRadiusOffset = 0.50,
    this.activeOnSteps = const [],
  });
}

/// A crisp 90° square right-angle corner marker at vertex (vx, vy).
class QuadThmRightAngle {
  final double vx;
  final double vy;
  final double angle1Rad;
  final double angle2Rad;
  final double sizeWorld;
  final int stepIndex;
  final List<int> activeOnSteps;

  const QuadThmRightAngle({
    required this.vx,
    required this.vy,
    required this.angle1Rad,
    required this.angle2Rad,
    this.sizeWorld = 0.42,
    required this.stepIndex,
    this.activeOnSteps = const [],
  });
}

/// Optional soft translucent polygon fill for visual depth.
class QuadThmFilledRegion {
  final List<({double x, double y})> vertices;
  final int stepIndex;
  final QuadThmLayerRole role;
  final List<int> activeOnSteps;

  const QuadThmFilledRegion({
    required this.vertices,
    required this.stepIndex,
    this.role = QuadThmLayerRole.baseShape,
    this.activeOnSteps = const [],
  });
}

/// Encapsulates the complete interactive Euclidean quadrilateral diagram scene.
class QuadThmCanvasData {
  final int totalSteps;
  final List<QuadThmFilledRegion> fills;
  final List<QuadThmPoint> points;
  final List<QuadThmLine> lines;
  final List<QuadThmArc> arcs;
  final List<QuadThmRightAngle> rightAngles;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const QuadThmCanvasData({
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

/// Pre-configured SS1 & WAEC Quadrilaterals preset for instant 1-tap loading.
///
/// [quadMode] mapping:
/// - `0`: 6-Quadrilateral Property & Symmetry Explorer
///        (`variant 0`=Square, `1`=Rectangle, `2`=Parallelogram, `3`=Rhombus, `4`=Kite, `5`=Trapezium)
/// - `1`: Parallelogram Angles & Extended-Base Diagonal Solver
///        (`variant 0`=One Corner Angle Known, `1`=Extended Base + Diagonal Angle)
/// - `2`: Rhombus & Kite Diagonal-Angle Solvers
///        (`variant 0`=Rhombus With Diagonals, `1`=Kite With Diagonals)
/// - `3`: Parallel-Split Trapezium / 3-Triangle Puzzle
///        (`variant 0`=Top Slant ∠ & Right Base ∠ → x & y)
/// - `4`: Square Area ↔ Perimeter & Parallelogram Area-Height Solver
///        (`variant 0`=WAEC Symbolic Square Area R → Half-Perimeter 2√R,
///         `1`=Numeric Square From Area,
///         `2`=Parallelogram Area ↔ Base & Height)
class QuadThmPreset {
  final String chipLabel;
  final int quadMode;
  final int variant;
  final String p1;
  final String p2;

  const QuadThmPreset({
    required this.chipLabel,
    required this.quadMode,
    this.variant = 0,
    this.p1 = '',
    this.p2 = '',
  });
}

/// Complete evaluated Quadrilaterals theorem result with property recall,
/// verified answers, exam protocol, steps, and synchronized diagram scene.
class QuadThmResult {
  final int quadMode;
  final int variant;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<QuadThmStep> steps;
  final QuadThmCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const QuadThmResult({
    required this.quadMode,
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

  factory QuadThmResult.error({
    required int quadMode,
    int variant = 0,
    required String message,
  }) {
    return QuadThmResult(
      quadMode: quadMode,
      variant: variant,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const QuadThmCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}