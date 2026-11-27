/// Represents a single pedagogical step in the Construction of Triangles solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical line via Math.tex.
class TriConstStep {
  final int stepNumber;
  final String toolUsed; // e.g. "Ruler & Pencil", "Pair of Compasses", "Protractor"
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const TriConstStep({
    required this.stepNumber,
    required this.toolUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// A labelled point in Euclidean Cartesian coordinates (cm, +x right, +y up).
class TriGeomPoint {
  final double x;
  final double y;
  final String label;
  final int stepIndex; // 1-based step when this point appears
  final double labelDx;
  final double labelDy;
  final bool showTick;

  const TriGeomPoint({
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
class TriGeomSegment {
  final double x1;
  final double y1;
  final double x2;
  final double y2;
  final int stepIndex;
  final bool isDashed;
  final bool isFinalTriangleSide;
  final bool isFollowUpResult;
  final bool isGuideline;
  final bool arrowEnd;
  final bool parallelChevron;
  final String midLabel;

  const TriGeomSegment({
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
    required this.stepIndex,
    this.isDashed = false,
    this.isFinalTriangleSide = false,
    this.isFollowUpResult = false,
    this.isGuideline = false,
    this.arrowEnd = false,
    this.parallelChevron = false,
    this.midLabel = '',
  });
}

/// A circular compass arc or angle marker in Cartesian coordinates (CCW radians).
class TriGeomArc {
  final double cx;
  final double cy;
  final double radius;
  final double startAngleRad;
  final double sweepAngleRad;
  final int stepIndex;
  final bool isAngleMarker;
  final bool isWarningArc; // Highlighted red for impossible-triangle arcs!
  final String label;

  const TriGeomArc({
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
class TriGeomRightAngle {
  final double vx;
  final double vy;
  final double angle1Rad;
  final double angle2Rad;
  final double sizeWorld;
  final int stepIndex;

  const TriGeomRightAngle({
    required this.vx,
    required this.vy,
    required this.angle1Rad,
    required this.angle2Rad,
    this.sizeWorld = 0.42,
    required this.stepIndex,
  });
}

/// Highlights where the student plants the metal compass pin during a specific step.
class TriGeomCompassPin {
  final double x;
  final double y;
  final String pinLabel;
  final int stepIndex;

  const TriGeomCompassPin({
    required this.x,
    required this.y,
    required this.pinLabel,
    required this.stepIndex,
  });
}

/// Encapsulates the complete interactive Euclidean triangle construction scene.
class TriConstCanvasData {
  final int totalSteps;
  final bool isImpossibleTriangle;
  final List<TriGeomPoint> points;
  final List<TriGeomSegment> segments;
  final List<TriGeomArc> arcs;
  final List<TriGeomRightAngle> rightAngles;
  final List<TriGeomCompassPin> compassPins;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const TriConstCanvasData({
    this.totalSteps = 1,
    this.isImpossibleTriangle = false,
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

/// Pre-configured SS1 & WAEC triangle construction preset for instant one-tap loading.
class TriConstPreset {
  final String chipLabel;
  final int triMode;
  // 0: SSS (Base, Left Side, Right Side)
  // 1: SAS (Base, Left Side, Included Angle at Left Vertex)
  // 2: ASA / AAS (Base, Left Base Angle, Right Base Angle OR Apex Angle if isAasMode)
  // 3: RHS (Hypotenuse, Acute Angle OR Base Leg)
  final String labels; // "Left,Right,Apex" e.g. "Q,R,P" or "A,B,C"
  final String p1;
  final String p2;
  final String p3;
  final bool isAasMode; // For mode 2: p3 is Apex angle instead of Right base angle
  final bool rhsUsesAngle; // For mode 3: true = Hyp + Acute Angle, false = Hyp + Leg
  final bool useScale;
  final String realUnit; // e.g. "m"
  final String scaleCmPerReal; // e.g. "0.5" (1 m = 0.5 cm)
  final int followUpMode;
  // 0: None
  // 1: Drop Perpendicular Altitude from Apex to Base
  // 2: Bisect Left Base Angle
  // 3: Bisect Left Base Angle + Perp. Bisector of Base (Locus Point O)
  // 4: Drop Perp. From Left Vertex to Opposite Side (Q) + Parallel QR ∥ Base

  const TriConstPreset({
    required this.chipLabel,
    required this.triMode,
    this.labels = 'A,B,C',
    required this.p1,
    required this.p2,
    this.p3 = '',
    this.isAasMode = false,
    this.rhsUsesAngle = true,
    this.useScale = false,
    this.realUnit = 'm',
    this.scaleCmPerReal = '1',
    this.followUpMode = 0,
  });
}

/// Holds the complete evaluated measurements, protocol, steps, and playback scene.
class TriConstResult {
  final int triMode;
  final bool isImpossibleTriangle;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<TriConstStep> steps;
  final TriConstCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const TriConstResult({
    required this.triMode,
    this.isImpossibleTriangle = false,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory TriConstResult.error({
    required int triMode,
    required String message,
  }) {
    return TriConstResult(
      triMode: triMode,
      isImpossibleTriangle: false,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const TriConstCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}