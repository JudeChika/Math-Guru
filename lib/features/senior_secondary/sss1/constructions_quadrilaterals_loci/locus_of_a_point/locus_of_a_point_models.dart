/// Represents a single pedagogical step in the Locus of a Point & Combined
/// WAEC Loci solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class LocusConstStep {
  final int stepNumber;
  final String toolUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 Locus Translation Dictionary cards for highlighted amber styling.
  final bool isDictionaryStep;

  const LocusConstStep({
    required this.stepNumber,
    required this.toolUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isDictionaryStep = false,
  });
}

/// Colour / role classification for locus layers on the drafting board.
enum LocusLayerRole {
  baseShape,
  guideline,
  locus1Purple, // Perpendicular bisector / primary locus (Purple Dashed)
  locus2Teal, // Angle bisector / secondary locus (Teal Dashed)
  locus3Orange, // Circle / 90°-subtended circle / circumcircle (Orange)
  targetMeasurement, // Measured exam segment (e.g. |XY|, |P1P2|, |T1Z|)
}

/// A labelled point in Euclidean Cartesian coordinates (cm, +x right, +y up).
class LocusGeomPoint {
  final double x;
  final double y;
  final String label;
  final int stepIndex; // 1-based step when this point appears
  final double labelDx;
  final double labelDy;
  final bool showTick;
  final bool isIntersectionPin; // Glowing green pin for exam intersection points!

  const LocusGeomPoint({
    required this.x,
    required this.y,
    required this.label,
    required this.stepIndex,
    this.labelDx = 0,
    this.labelDy = -16,
    this.showTick = false,
    this.isIntersectionPin = false,
  });
}

/// A straight line segment, ray, or locus line in Cartesian coordinates.
class LocusGeomSegment {
  final double x1;
  final double y1;
  final double x2;
  final double y2;
  final int stepIndex;
  final LocusLayerRole role;
  final bool isDashed;
  final bool arrowStart;
  final bool arrowEnd;
  final int parallelChevrons;
  final String midLabel;

  const LocusGeomSegment({
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
    required this.stepIndex,
    this.role = LocusLayerRole.baseShape,
    this.isDashed = false,
    this.arrowStart = false,
    this.arrowEnd = false,
    this.parallelChevrons = 0,
    this.midLabel = '',
  });
}

/// A circular compass arc, full locus circle, or angle marker (CCW radians).
class LocusGeomArc {
  final double cx;
  final double cy;
  final double radius;
  final double startAngleRad;
  final double sweepAngleRad;
  final int stepIndex;
  final LocusLayerRole role;
  final bool isFullCircle;
  final bool isDashed;
  final bool isAngleMarker;
  final String label;

  const LocusGeomArc({
    required this.cx,
    required this.cy,
    required this.radius,
    required this.startAngleRad,
    required this.sweepAngleRad,
    required this.stepIndex,
    this.role = LocusLayerRole.guideline,
    this.isFullCircle = false,
    this.isDashed = false,
    this.isAngleMarker = false,
    this.label = '',
  });
}

/// A crisp 90° square right-angle corner marker at vertex (vx, vy).
class LocusGeomRightAngle {
  final double vx;
  final double vy;
  final double angle1Rad;
  final double angle2Rad;
  final double sizeWorld;
  final int stepIndex;

  const LocusGeomRightAngle({
    required this.vx,
    required this.vy,
    required this.angle1Rad,
    required this.angle2Rad,
    this.sizeWorld = 0.40,
    required this.stepIndex,
  });
}

/// Highlights where the student plants the metal compass pin during a specific step.
class LocusGeomCompassPin {
  final double x;
  final double y;
  final String pinLabel;
  final int stepIndex;

  const LocusGeomCompassPin({
    required this.x,
    required this.y,
    required this.pinLabel,
    required this.stepIndex,
  });
}

/// Encapsulates the complete interactive Euclidean locus construction scene.
class LocusCanvasData {
  final int totalSteps;
  final List<LocusGeomPoint> points;
  final List<LocusGeomSegment> segments;
  final List<LocusGeomArc> arcs;
  final List<LocusGeomRightAngle> rightAngles;
  final List<LocusGeomCompassPin> compassPins;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const LocusCanvasData({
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

/// Pre-configured SS1 & WAEC Locus preset for instant 1-tap loading.
///
/// [locusMode]:
/// - `0`: Mode A — 5-Core-Loci Explorer (`coreLocusType` 0..4)
/// - `1`: Mode B — WAEC Combined Loci Workbench (`baseShapeType` 0..2)
class LocusPreset {
  final String chipLabel;
  final int locusMode; // 0 = Core Explorer, 1 = Combined Workbench
  final int coreLocusType; // 0=Circle, 1=Parallel Pair, 2=Perp Bisector, 3=Angle Bisector, 4=90° Circle
  final int baseShapeType; // 0=Triangle, 1=Ratio Segment, 2=Parallelogram/Trapezium
  final int baseSubType;
  // Triangle: 0=SAS, 1=ASA, 2=SSS
  // Quad: 0=Parallelogram, 1=Trapezium
  final String labels;
  final String p1;
  final String p2;
  final String p3;
  final String p4; // For trapezium top side or extra parameter
  final bool useScale;
  final String realUnit;
  final String scaleCmPerReal;

  // Stackable Locus Layers for Mode B
  final bool enableL1; // Purple dashed: Perp. Bisector
  final int l1SideIndex; // 0=Base (v0-v1), 1=Left (v0-v2 / Q-v1), 2=Right (v1-v2 / v0-Q)

  final bool enableL2; // Teal dashed: Angle Bisector OR 2nd Perp. Bisector
  final bool l2IsPerpBisector; // true => 2nd Perp. Bisector (for Circumcentre!)
  final int l2TargetIndex; // Vertex index (0..2) for angle bisector, OR side index (0..2) for 2nd PB

  final bool enableL3; // Orange circle
  final int l3Type; // 0=Fixed-Radius Circle, 1=90°-Subtended Diameter Circle, 2=Circumcircle
  final int l3TargetIndex; // Vertex/DivPoint index (0..3) OR side index (0..2) for diameter
  final String l3Radius; // Radius (real units if scaled, else cm)

  const LocusPreset({
    required this.chipLabel,
    required this.locusMode,
    this.coreLocusType = 0,
    this.baseShapeType = 0,
    this.baseSubType = 0,
    this.labels = 'A,B,C',
    required this.p1,
    this.p2 = '',
    this.p3 = '',
    this.p4 = '',
    this.useScale = false,
    this.realUnit = 'km',
    this.scaleCmPerReal = '1',
    this.enableL1 = true,
    this.l1SideIndex = 0,
    this.enableL2 = false,
    this.l2IsPerpBisector = false,
    this.l2TargetIndex = 0,
    this.enableL3 = false,
    this.l3Type = 0,
    this.l3TargetIndex = 0,
    this.l3Radius = '',
  });
}

/// Complete evaluated Locus result with decoded clues, measurements, steps, and board scene.
class LocusResult {
  final int locusMode;
  final List<({String clue, String meaning})> decodedDictionary;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<LocusConstStep> steps;
  final LocusCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const LocusResult({
    required this.locusMode,
    this.decodedDictionary = const [],
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory LocusResult.error({
    required int locusMode,
    required String message,
  }) {
    return LocusResult(
      locusMode: locusMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const LocusCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}