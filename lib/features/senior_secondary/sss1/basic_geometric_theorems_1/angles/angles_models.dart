/// Represents a single pedagogical step in the SS1 Angles theorem solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class AngleTheoremStep {
  final int stepNumber;
  final String ruleUsed; // e.g. "Theorem Recall", "Straight Line (180°)", "F-Shape (Corresponding)"
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 rule/theorem recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const AngleTheoremStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// Semantic layer role for colour-coding angle diagrams during playback.
enum AngleLayerRole {
  baseLine, // Primary lines/rays (deep purple / dark red)
  parallelLine, // Parallel lines with chevrons (deep purple)
  transversal, // Transversal cutting parallel lines (indigo)
  guideline, // Faint reference rays (complement/supplement dotted lines)
  highlightShape, // Active F-shape, Z-shape, C-shape, or X-shape highlight
  targetAngle, // Solved unknown angle sector/arc (green)
}

/// A labelled point in Euclidean Cartesian coordinates (+x right, +y up).
class AngleGeomPoint {
  final double x;
  final double y;
  final String label;
  final int stepIndex; // 1-based step when this point appears
  final double labelDx;
  final double labelDy;
  final bool isVertexHighlight;

  const AngleGeomPoint({
    required this.x,
    required this.y,
    required this.label,
    required this.stepIndex,
    this.labelDx = 0,
    this.labelDy = -16,
    this.isVertexHighlight = false,
  });
}

/// A straight line, ray, or segment in Cartesian coordinates.
class AngleGeomLine {
  final double x1;
  final double y1;
  final double x2;
  final double y2;
  final int stepIndex;
  final AngleLayerRole role;
  final bool isDashed;
  final bool arrowStart;
  final bool arrowEnd;
  final int parallelChevrons; // 0 = none, 1 = >, 2 = >>
  final String midLabel;

  /// Optional list of step numbers on which this line glows orange (e.g. F/Z/C arms).
  final List<int> activeOnSteps;

  const AngleGeomLine({
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
    required this.stepIndex,
    this.role = AngleLayerRole.baseLine,
    this.isDashed = false,
    this.arrowStart = false,
    this.arrowEnd = false,
    this.parallelChevrons = 0,
    this.midLabel = '',
    this.activeOnSteps = const [],
  });
}

/// A circular angle arc (and optional translucent filled wedge) in CCW radians.
class AngleGeomArc {
  final double cx;
  final double cy;
  final double radius;
  final double startAngleRad;
  final double sweepAngleRad;
  final int stepIndex;
  final AngleLayerRole role;
  final bool fillSector;
  final bool isDoubleArc; // Double concentric arc to visually pair equal angles
  final String label;
  final double labelRadiusOffset;
  final List<int> activeOnSteps;

  const AngleGeomArc({
    required this.cx,
    required this.cy,
    required this.radius,
    required this.startAngleRad,
    required this.sweepAngleRad,
    required this.stepIndex,
    this.role = AngleLayerRole.baseLine,
    this.fillSector = true,
    this.isDoubleArc = false,
    this.label = '',
    this.labelRadiusOffset = 0.55,
    this.activeOnSteps = const [],
  });
}

/// A crisp 90° square right-angle corner marker at vertex (vx, vy).
class AngleGeomRightAngle {
  final double vx;
  final double vy;
  final double angle1Rad;
  final double angle2Rad;
  final double sizeWorld;
  final int stepIndex;

  const AngleGeomRightAngle({
    required this.vx,
    required this.vy,
    required this.angle1Rad,
    required this.angle2Rad,
    this.sizeWorld = 0.55,
    required this.stepIndex,
  });
}

/// Encapsulates the complete interactive Euclidean angle diagram scene.
class AngleCanvasData {
  final int totalSteps;
  final List<AngleGeomPoint> points;
  final List<AngleGeomLine> lines;
  final List<AngleGeomArc> arcs;
  final List<AngleGeomRightAngle> rightAngles;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const AngleCanvasData({
    this.totalSteps = 1,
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

/// Pre-configured SS1 & WAEC angle preset for instant 1-tap loading.
///
/// [angleMode] mapping:
/// - `0`: Angle Classifier & Revolution Explorer (`variant 0` = Degrees; `variant 1` = Fraction of Revolution)
/// - `1`: Angles on a Straight Line = 180° (`variant 0` = Numeric Missing; `variant 1` = Algebraic Expressions)
/// - `2`: Angles at a Point = 360° (`variant 0` = Numeric Missing; `variant 1` = Algebraic Expressions)
/// - `3`: Vertically Opposite Angles — X-Shape (`variant 0` = Numeric; `variant 1` = Algebraic Opposite Pair)
/// - `4`: Parallel Lines & Transversal — F, Z, C (`variant 0` = Numeric All-8 Unlock; `variant 1` = Algebraic Pair)
class AnglePreset {
  final String chipLabel;
  final int angleMode;
  final int variant;
  final int relationType; // For Mode 4 Variant 1: 0=Corresponding(F), 1=Alternate(Z), 2=Co-Interior(C)
  final String p1;
  final String p2;
  final String p3;
  final String p4;

  const AnglePreset({
    required this.chipLabel,
    required this.angleMode,
    this.variant = 0,
    this.relationType = 0,
    required this.p1,
    this.p2 = '',
    this.p3 = '',
    this.p4 = '',
  });
}

/// Complete evaluated Angles result with rule recall, answers, protocol, steps, and board scene.
class AngleTheoremResult {
  final int angleMode;
  final int variant;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<AngleTheoremStep> steps;
  final AngleCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const AngleTheoremResult({
    required this.angleMode,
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

  factory AngleTheoremResult.error({
    required int angleMode,
    int variant = 0,
    required String message,
  }) {
    return AngleTheoremResult(
      angleMode: angleMode,
      variant: variant,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const AngleCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}