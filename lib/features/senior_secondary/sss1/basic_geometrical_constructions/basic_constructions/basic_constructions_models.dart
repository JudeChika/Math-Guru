/// Represents a single pedagogical step in the Basic Geometrical Constructions solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical line via Math.tex.
class BasicConstStep {
  final int stepNumber;
  final String toolUsed; // e.g. "Ruler & Pencil", "Pair of Compasses", "Ruler"
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const BasicConstStep({
    required this.stepNumber,
    required this.toolUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// A labelled point in Euclidean Cartesian coordinates (cm, +x right, +y up).
class GeomPoint {
  final double x;
  final double y;
  final String label;
  final int stepIndex; // 1-based step when this point appears
  final double labelDx; // screen pixel offset X
  final double labelDy; // screen pixel offset Y
  final bool showTick; // tiny perpendicular tick on a horizontal line

  const GeomPoint({
    required this.x,
    required this.y,
    required this.label,
    required this.stepIndex,
    this.labelDx = 0,
    this.labelDy = -16,
    this.showTick = false,
  });
}

/// A straight line segment or ray in Cartesian coordinates.
class GeomSegment {
  final double x1;
  final double y1;
  final double x2;
  final double y2;
  final int stepIndex;
  final bool isDashed;
  final bool isFinalResult;
  final bool isGuideline;
  final bool arrowEnd;
  final bool parallelChevron; // draws '>' chevron at midpoint to indicate parallel lines
  final String midLabel;

  const GeomSegment({
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
    required this.stepIndex,
    this.isDashed = false,
    this.isFinalResult = false,
    this.isGuideline = false,
    this.arrowEnd = false,
    this.parallelChevron = false,
    this.midLabel = '',
  });
}

/// A circular compass arc or angle marker in Cartesian coordinates (standard CCW radians).
class GeomArc {
  final double cx;
  final double cy;
  final double radius;
  final double startAngleRad; // standard math radians (0 = right, pi/2 = up)
  final double sweepAngleRad; // positive = CCW
  final int stepIndex;
  final bool isAngleMarker;
  final String label;

  const GeomArc({
    required this.cx,
    required this.cy,
    required this.radius,
    required this.startAngleRad,
    required this.sweepAngleRad,
    required this.stepIndex,
    this.isAngleMarker = false,
    this.label = '',
  });
}

/// A crisp 90° square right-angle corner marker at vertex (vx, vy).
class GeomRightAngle {
  final double vx;
  final double vy;
  final double angle1Rad;
  final double angle2Rad;
  final double sizeWorld;
  final int stepIndex;

  const GeomRightAngle({
    required this.vx,
    required this.vy,
    required this.angle1Rad,
    required this.angle2Rad,
    this.sizeWorld = 0.45,
    required this.stepIndex,
  });
}

/// Highlights where the student must plant the sharp metal compass pin during a specific step!
class GeomCompassPin {
  final double x;
  final double y;
  final String pinLabel; // e.g. "Pin at P (r = 4.7 cm)"
  final int stepIndex;

  const GeomCompassPin({
    required this.x,
    required this.y,
    required this.pinLabel,
    required this.stepIndex,
  });
}

/// Encapsulates the full interactive Euclidean construction scene for playback rendering.
class BasicConstCanvasData {
  final int totalSteps;
  final List<GeomPoint> points;
  final List<GeomSegment> segments;
  final List<GeomArc> arcs;
  final List<GeomRightAngle> rightAngles;
  final List<GeomCompassPin> compassPins;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const BasicConstCanvasData({
    this.totalSteps = 1,
    this.points = const [],
    this.segments = const [],
    this.arcs = const [],
    this.rightAngles = const [],
    this.compassPins = const [],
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

/// Pre-configured SS1 & WAEC construction preset for instant one-tap loading.
class BasicConstPreset {
  final String chipLabel;
  final int shapeType;
  // 0: Line Segment (|PQ| = L cm)
  // 1: Parallel Lines (Method A: Transversal Angle Copy, Method B: Fixed Distance d apart)
  // 2: Perpendicular Lines (2a: Bisector, 2b: From Point Outside, 2c: At Point On Line)
  // 3: Bisect Any Given Angle (∠ABC = θ)
  // 4: Copy an Equivalent Angle (∠ABC → ∠PQR)
  // 5: Special & Compound Angles (Ruler & Compass ONLY: 15°, 22.5°, 30°, 45°, 60°, 75°, 90°, 105°, 120°, 135°, 150°, 165°)
  final String subMode;
  final String param1; // e.g. length, base length, angle
  final String param2; // e.g. distance apart, offset x, perpendicular height
  final String param3; // e.g. point height above line or perpendicular height
  final String labels; // e.g. "P,Q" or "A,B" or "X,Y"

  const BasicConstPreset({
    required this.chipLabel,
    required this.shapeType,
    this.subMode = '',
    this.param1 = '',
    this.param2 = '',
    this.param3 = '',
    this.labels = 'A,B',
  });
}

/// Holds the complete construction protocol, verified properties, steps, and playback scene.
class BasicConstResult {
  final int shapeType;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<BasicConstStep> steps;
  final BasicConstCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const BasicConstResult({
    required this.shapeType,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory BasicConstResult.error({
    required int shapeType,
    required String message,
  }) {
    return BasicConstResult(
      shapeType: shapeType,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const BasicConstCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}