/// Represents a single pedagogical step in the Construction of Quadrilaterals
/// & Line-Ratio Division solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class QuadConstStep {
  final int stepNumber;
  final String toolUsed; // e.g. "Property Recall", "Ruler & Compasses", "Pair of Compasses"
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 property-recall cards ("Which secret property of this shape
  /// lets us build it with ONLY a ruler and compasses?") for special styling.
  final bool isPropertyRecall;

  const QuadConstStep({
    required this.stepNumber,
    required this.toolUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isPropertyRecall = false,
  });
}

/// A labelled point in Euclidean Cartesian coordinates (cm, +x right, +y up).
class QuadGeomPoint {
  final double x;
  final double y;
  final String label;
  final int stepIndex; // 1-based step when this point appears
  final double labelDx;
  final double labelDy;
  final bool showTick;
  final bool isHighlightPoint; // Emphasised green/teal marker (e.g. division point D or foot P)

  const QuadGeomPoint({
    required this.x,
    required this.y,
    required this.label,
    required this.stepIndex,
    this.labelDx = 0,
    this.labelDy = -16,
    this.showTick = false,
    this.isHighlightPoint = false,
  });
}

/// A straight line segment or ray in Cartesian coordinates.
class QuadGeomSegment {
  final double x1;
  final double y1;
  final double x2;
  final double y2;
  final int stepIndex;
  final bool isDashed;
  final bool isFinalShapeSide;
  final bool isDiagonal;
  final bool isFollowUpResult;
  final bool isGuideline;
  final bool arrowEnd;

  /// Number of parallel-line chevrons drawn at the midpoint:
  /// `0` = none, `1` = single arrow (`>`), `2` = double arrow (`>>`).
  final int parallelChevrons;

  /// Number of equal-length tick marks drawn perpendicular to the midpoint:
  /// `0` = none, `1` = single tick (`|`), `2` = double tick (`||`).
  final int equalTickMarks;

  final String midLabel;

  const QuadGeomSegment({
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
    required this.stepIndex,
    this.isDashed = false,
    this.isFinalShapeSide = false,
    this.isDiagonal = false,
    this.isFollowUpResult = false,
    this.isGuideline = false,
    this.arrowEnd = false,
    this.parallelChevrons = 0,
    this.equalTickMarks = 0,
    this.midLabel = '',
  });
}

/// A circular compass arc or angle marker in Cartesian coordinates (CCW radians).
class QuadGeomArc {
  final double cx;
  final double cy;
  final double radius;
  final double startAngleRad;
  final double sweepAngleRad;
  final int stepIndex;
  final bool isAngleMarker;
  final bool isWarningArc;
  final String label;

  const QuadGeomArc({
    required this.cx,
    required this.cy,
    required this.radius,
    required this.startAngleRad,
    required this.sweepAngleRad,
    required this.stepIndex,
    this.isAngleMarker = false,
    this.isWarningArc = false,
    this.label = '',
  });
}

/// A crisp 90° square right-angle corner marker at vertex (vx, vy).
class QuadGeomRightAngle {
  final double vx;
  final double vy;
  final double angle1Rad;
  final double angle2Rad;
  final double sizeWorld;
  final int stepIndex;

  const QuadGeomRightAngle({
    required this.vx,
    required this.vy,
    required this.angle1Rad,
    required this.angle2Rad,
    this.sizeWorld = 0.42,
    required this.stepIndex,
  });
}

/// Highlights where the student plants the metal compass pin during a specific step.
class QuadGeomCompassPin {
  final double x;
  final double y;
  final String pinLabel;
  final int stepIndex;

  const QuadGeomCompassPin({
    required this.x,
    required this.y,
    required this.pinLabel,
    required this.stepIndex,
  });
}

/// Encapsulates the complete interactive Euclidean quadrilateral construction scene.
class QuadConstCanvasData {
  final int totalSteps;
  final bool isImpossibleShape;
  final List<QuadGeomPoint> points;
  final List<QuadGeomSegment> segments;
  final List<QuadGeomArc> arcs;
  final List<QuadGeomRightAngle> rightAngles;
  final List<QuadGeomCompassPin> compassPins;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const QuadConstCanvasData({
    this.totalSteps = 1,
    this.isImpossibleShape = false,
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

/// Pre-configured SS1 & WAEC quadrilateral construction preset for instant 1-tap loading.
///
/// [quadMode] mapping:
/// - `0`: Square & Rectangle (`variant 0` = Rectangle `L, B`; `variant 1` = Square `L = B`)
/// - `1`: Rhombus (`variant 0` = Both Diagonals `d1, d2`; `variant 1` = Side `s` & Included Angle `θ`)
/// - `2`: Parallelogram (`variant 0` = Diagonals `d1, d2` & Angle `θ`; `variant 1` = Adjacent Sides `a, b` & Angle `θ`)
/// - `3`: Kite (`variant 0` = Main Axis `d` & Opposite Angles `α, β`; `variant 1` = Main Axis `d1`, Minor Axis `d2`, Split `k`)
/// - `4`: Trapezium (`variant 0` = Parallel Sides `a, b`, Height `h`, Base Angle `θ`; `variant 1` = Parallel Sides `a, b`, Slant Side `s`, Base Angle `θ`)
/// - `5`: Irregular Quadrilateral (`variant 0` = 4 Sides + 1 Corner Angle; `variant 1` = 4 Sides + 1 Diagonal; `variant 2` = 4 Sides + Angle With Diagonal)
/// - `6`: WAEC Line-Ratio Division `m : n` (`variant 0` = Triangle SAS + Ratio `m:n` + Perp `l1`; `variant 1` = Standalone Segment Ratio `m:n`)
class QuadConstPreset {
  final String chipLabel;
  final int quadMode;
  final int variant;
  final String labels; // Comma-separated vertex letters, e.g. "P,Q,R,S" or "A,B,C"
  final String p1;
  final String p2;
  final String p3;
  final String p4;
  final String p5;
  final bool includePerpInRatio;

  const QuadConstPreset({
    required this.chipLabel,
    required this.quadMode,
    this.variant = 0,
    this.labels = 'P,Q,R,S',
    required this.p1,
    this.p2 = '',
    this.p3 = '',
    this.p4 = '',
    this.p5 = '',
    this.includePerpInRatio = true,
  });
}

/// Holds the complete evaluated measurements, protocol, steps, and playback scene.
class QuadConstResult {
  final int quadMode;
  final int variant;
  final bool isImpossibleShape;
  final String propertyRecallTitle;
  final String propertyRecallBody;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<QuadConstStep> steps;
  final QuadConstCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const QuadConstResult({
    required this.quadMode,
    this.variant = 0,
    this.isImpossibleShape = false,
    this.propertyRecallTitle = '',
    this.propertyRecallBody = '',
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory QuadConstResult.error({
    required int quadMode,
    int variant = 0,
    required String message,
  }) {
    return QuadConstResult(
      quadMode: quadMode,
      variant: variant,
      isImpossibleShape: false,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const QuadConstCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}