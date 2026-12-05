/// Represents a single zero-skipped-step pedagogical card in the SS1
/// Plane Shapes: Mensuration — Areas and Perimeters solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class AreaPerimStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 formula/theorem recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const AreaPerimStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// A single row in the overflow-safe 7-Shape Reference Matrix (Mode 5).
/// Tapping any row loads that shape directly into the Shape Studio!
class ShapeFormulaRow {
  final int shapeIndex;
  final String shapeName;
  final String perimeterLaTeX;
  final String areaLaTeX;
  final String keyNote;

  const ShapeFormulaRow({
    required this.shapeIndex,
    required this.shapeName,
    required this.perimeterLaTeX,
    required this.areaLaTeX,
    required this.keyNote,
  });
}

/// Semantic layer roles for colour-coding the Euclidean Mensuration Canvas.
enum MensurationRole {
  perimeterEdge, // Outer boundary edges (deep purple / crimson on active)
  heightDrop, // Perpendicular altitude drop (teal dashed)
  diagonalLine, // Internal diagonals (indigo dashed)
  parallelGuide, // Parallel lines & arrows (blue-grey)
  highlightShape, // Secondary/slid shape in parallel-lines theorem (deep orange)
  arcCurve, // Curved circle / semicircle boundary (crimson red)
  angleArc, // Angle marker arc (emerald green)
}

/// A 2D point in world coordinates (uniform 1:1 scale).
class MensurationPoint {
  final double x;
  final double y;
  final String label;
  final int stepIndex;
  final double labelDx;
  final double labelDy;
  final bool showDot;

  const MensurationPoint({
    required this.x,
    required this.y,
    this.label = '',
    this.stepIndex = 1,
    this.labelDx = 0.0,
    this.labelDy = -14.0,
    this.showDot = true,
  });
}

/// A straight segment (boundary edge, height drop, diagonal, or parallel line).
class MensurationSegment {
  final double x1;
  final double y1;
  final double x2;
  final double y2;
  final int stepIndex;
  final MensurationRole role;
  final bool isDashed;
  final bool parallelArrows;
  final String label;
  final double labelOffsetX;
  final double labelOffsetY;
  final List<int> activeOnSteps;

  const MensurationSegment({
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
    this.stepIndex = 1,
    this.role = MensurationRole.perimeterEdge,
    this.isDashed = false,
    this.parallelArrows = false,
    this.label = '',
    this.labelOffsetX = 0.0,
    this.labelOffsetY = -12.0,
    this.activeOnSteps = const [],
  });
}

/// A filled polygon region (tinted interior area).
class MensurationPolygon {
  final List<({double x, double y})> vertices;
  final int stepIndex;
  final MensurationRole role;
  final String centerLabel;
  final List<int> activeOnSteps;

  const MensurationPolygon({
    required this.vertices,
    this.stepIndex = 1,
    this.role = MensurationRole.perimeterEdge,
    this.centerLabel = '',
    this.activeOnSteps = const [],
  });
}

/// A full circle, concentric annulus, or semicircular arc in world coordinates.
class MensurationCircleSpec {
  final double cx;
  final double cy;
  final double radius;
  final double startAngleRad; // 0 = +x, pi/2 = +y (CCW)
  final double sweepAngleRad; // 2*pi for full circle, pi for top semicircle
  final bool closeChord; // draws straight diameter base if semicircle
  final bool fillRegion;
  final bool isCutOut; // true for inner hollow circle of an annulus
  final int stepIndex;
  final MensurationRole role;
  final List<int> activeOnSteps;

  const MensurationCircleSpec({
    required this.cx,
    required this.cy,
    required this.radius,
    this.startAngleRad = 0.0,
    this.sweepAngleRad = 6.283185307179586,
    this.closeChord = false,
    this.fillRegion = true,
    this.isCutOut = false,
    this.stepIndex = 1,
    this.role = MensurationRole.arcCurve,
    this.activeOnSteps = const [],
  });
}

/// A crisp 90° square corner marker at a perpendicular foot.
class MensurationRightAngle {
  final double vx;
  final double vy;
  final double angle1Rad;
  final double angle2Rad;
  final double sizeWorld;
  final int stepIndex;

  const MensurationRightAngle({
    required this.vx,
    required this.vy,
    required this.angle1Rad,
    required this.angle2Rad,
    this.sizeWorld = 0.45,
    this.stepIndex = 1,
  });
}

/// An interior angle arc marker.
class MensurationAngleArc {
  final double vx;
  final double vy;
  final double radiusWorld;
  final double startAngleRad;
  final double sweepAngleRad;
  final String label;
  final int stepIndex;

  const MensurationAngleArc({
    required this.vx,
    required this.vy,
    this.radiusWorld = 0.75,
    required this.startAngleRad,
    required this.sweepAngleRad,
    this.label = '',
    this.stepIndex = 1,
  });
}

/// Complete scene specification for the 1:1 Euclidean Mensuration Board.
class AreaPerimCanvasData {
  final int totalSteps;
  final List<MensurationPolygon> polygons;
  final List<MensurationCircleSpec> circles;
  final List<MensurationSegment> segments;
  final List<MensurationRightAngle> rightAngles;
  final List<MensurationAngleArc> angleArcs;
  final List<MensurationPoint> points;

  /// Enables the live vertex-slide bar in Mode 4 (Same-Base Parallels Theorem).
  final bool isParallelTheoremLab;
  final double defaultSlideShift;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const AreaPerimCanvasData({
    this.totalSteps = 1,
    this.polygons = const [],
    this.circles = const [],
    this.segments = const [],
    this.rightAngles = const [],
    this.angleArcs = const [],
    this.points = const [],
    this.isParallelTheoremLab = false,
    this.defaultSlideShift = 2.0,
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

/// Pre-configured SS1 & WAEC Mensuration preset for 1-tap loading.
///
/// [toolMode] mapping:
/// - `0`: Standard Plane Shapes Studio
///        `shapeIndex`: 0=Circle, 1=Square, 2=Rectangle, 3=Parallelogram,
///                      4=Rhombus, 5=Triangle, 6=Trapezium
///        `variant`: shape-specific formula variant
/// - `1`: Reverse Mensuration & Word-Problem Solver
///        `variant`: 0=Circle from Area/Circumference, 1=Rectangle Ratio Word Problem,
///                   2=Missing Height from Area (Triangle/Parallelogram/Trapezium)
/// - `2`: Compound & Cut-Out Plane Shapes Builder
///        `variant`: 0=L-Shape / Stepped Polygon, 1=Rectangle + Semicircle(s),
///                   2=Trapezium + Rectangle Composite, 3=Concentric Ring / Annulus
/// - `3`: Same-Base Between-Parallels Theorem Lab
///        `variant`: 0=Triangles on Same Base, 1=Parallelograms on Same Base
/// - `4`: 7-Shape Formula & Unit Reference Matrix
class AreaPerimPreset {
  final String chipLabel;
  final int toolMode;
  final int shapeIndex;
  final int variant;
  final int piMode; // 0 = 22/7, 1 = 3.142, 2 = Exact π
  final String unit;
  final String p1;
  final String p2;
  final String p3;
  final String p4;
  final String p5;

  const AreaPerimPreset({
    required this.chipLabel,
    required this.toolMode,
    this.shapeIndex = 0,
    this.variant = 0,
    this.piMode = 0,
    this.unit = 'cm',
    this.p1 = '',
    this.p2 = '',
    this.p3 = '',
    this.p4 = '',
    this.p5 = '',
  });
}

/// Complete evaluated Areas and Perimeters result.
class AreaPerimResult {
  final int toolMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final List<ShapeFormulaRow> formulaRows;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<AreaPerimStep> steps;
  final AreaPerimCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const AreaPerimResult({
    required this.toolMode,
    this.ruleRecallTitle = '',
    this.ruleRecallBody = '',
    this.formulaRows = const [],
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory AreaPerimResult.error({
    required int toolMode,
    required String message,
  }) {
    return AreaPerimResult(
      toolMode: toolMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const AreaPerimCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}