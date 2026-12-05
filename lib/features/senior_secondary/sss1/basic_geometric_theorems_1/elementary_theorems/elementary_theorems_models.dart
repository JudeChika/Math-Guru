/// Represents a single pedagogical step in the SS1 Elementary Theorems solver
/// (Theorems 1, 2 & 3 + WAEC Triangle & Pythagoras Applications).
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class ElemTheoremStep {
  final int stepNumber;
  final String ruleUsed; // e.g. "Theorem 1 (180°)", "Theorem 2 (Exterior ∠)", "Pythagoras"
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 theorem/rule recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const ElemTheoremStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// A single row inside the official WAEC 4-part Formal Proof table
/// (Statement | Geometric Reason), synchronized with diagram playback.
class ElemProofRow {
  final String statementLaTeX;
  final String reasonText;
  final int stepIndex;

  const ElemProofRow({
    required this.statementLaTeX,
    required this.reasonText,
    required this.stepIndex,
  });
}

/// Official WAEC 4-part Formal Proof Card layout:
/// 1. Given  2. To Prove  3. Construction  4. Formal Proof (Statement | Reason).
class ElemFormalProof {
  final String theoremTitle;
  final String statementWords;
  final String givenLaTeX;
  final String toProveLaTeX;
  final String constructionText;
  final List<ElemProofRow> proofRows;

  const ElemFormalProof({
    required this.theoremTitle,
    required this.statementWords,
    required this.givenLaTeX,
    required this.toProveLaTeX,
    required this.constructionText,
    required this.proofRows,
  });
}

/// Semantic layer roles for colour-coding theorem and application diagrams.
enum ElemLayerRole {
  baseShape, // Primary triangle, quadrilateral, or chord figure (crimson red)
  auxiliaryLine, // Construction lines e.g. RS ∥ QP, altitude XT, chord XZ (deep purple)
  highlightShape, // Secondary highlighted sub-triangle, parallel/alternate pair (teal)
  targetResult, // Solved angle sector, hypotenuse, or required length (emerald green)
  circleOutline, // Circle outline for WAEC chord theorems (indigo)
  guideline, // Faint reference / extended baseline (blue-grey)
}

/// A labelled point in Euclidean Cartesian coordinates (+x right, +y up).
class ElemGeomPoint {
  final double x;
  final double y;
  final String label;
  final int stepIndex; // 1-based step when this point appears
  final double labelDx;
  final double labelDy;
  final bool isHighlight;

  const ElemGeomPoint({
    required this.x,
    required this.y,
    required this.label,
    required this.stepIndex,
    this.labelDx = 0,
    this.labelDy = -16,
    this.isHighlight = false,
  });
}

/// A straight line segment, ray, or auxiliary construction line in Cartesian coordinates.
class ElemGeomLine {
  final double x1;
  final double y1;
  final double x2;
  final double y2;
  final int stepIndex;
  final ElemLayerRole role;
  final bool isDashed;
  final bool arrowStart;
  final bool arrowEnd;
  final int parallelChevrons; // 0 = none, 1 = >, 2 = >>
  final int equalTickMarks; // 0 = none, 1 = |, 2 = ||
  final String midLabel;
  final double labelOffsetY;

  /// Optional step numbers on which this segment glows deep orange.
  final List<int> activeOnSteps;

  const ElemGeomLine({
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
    required this.stepIndex,
    this.role = ElemLayerRole.baseShape,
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

/// A circular angle arc (with optional translucent filled wedge) in CCW radians.
class ElemGeomArc {
  final double cx;
  final double cy;
  final double radius;
  final double startAngleRad;
  final double sweepAngleRad;
  final int stepIndex;
  final ElemLayerRole role;
  final bool fillSector;
  final bool isDoubleArc;
  final String label;
  final double labelRadiusOffset;
  final List<int> activeOnSteps;

  const ElemGeomArc({
    required this.cx,
    required this.cy,
    required this.radius,
    required this.startAngleRad,
    required this.sweepAngleRad,
    required this.stepIndex,
    this.role = ElemLayerRole.baseShape,
    this.fillSector = true,
    this.isDoubleArc = false,
    this.label = '',
    this.labelRadiusOffset = 0.52,
    this.activeOnSteps = const [],
  });
}

/// A full Euclidean circle (used for WAEC Pythagoras circle-chord applications).
class ElemGeomCircle {
  final double cx;
  final double cy;
  final double radius;
  final int stepIndex;
  final ElemLayerRole role;
  final bool isDashed;
  final List<int> activeOnSteps;

  const ElemGeomCircle({
    required this.cx,
    required this.cy,
    required this.radius,
    required this.stepIndex,
    this.role = ElemLayerRole.circleOutline,
    this.isDashed = false,
    this.activeOnSteps = const [],
  });
}

/// A crisp 90° square right-angle corner marker at vertex (vx, vy).
class ElemGeomRightAngle {
  final double vx;
  final double vy;
  final double angle1Rad;
  final double angle2Rad;
  final double sizeWorld;
  final int stepIndex;
  final List<int> activeOnSteps;

  const ElemGeomRightAngle({
    required this.vx,
    required this.vy,
    required this.angle1Rad,
    required this.angle2Rad,
    this.sizeWorld = 0.45,
    required this.stepIndex,
    this.activeOnSteps = const [],
  });
}

/// Encapsulates the complete interactive Euclidean diagram scene for playback.
class ElemCanvasData {
  final int totalSteps;
  final List<ElemGeomPoint> points;
  final List<ElemGeomLine> lines;
  final List<ElemGeomArc> arcs;
  final List<ElemGeomCircle> circles;
  final List<ElemGeomRightAngle> rightAngles;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const ElemCanvasData({
    this.totalSteps = 1,
    this.points = const [],
    this.lines = const [],
    this.arcs = const [],
    this.circles = const [],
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

/// Pre-configured SS1 & WAEC Elementary Theorems preset for instant 1-tap loading.
///
/// [theoremMode] mapping:
/// - `0`: Formal Proofs Studio (`variant 0` = Theorem 1 [180°], `1` = Theorem 2 [Exterior ∠], `2` = Theorem 3 [Pythagoras])
/// - `1`: Triangle Angle Sum & Classification (`variant 0` = 2 Known Angles, `1` = Algebraic Angles, `2` = Right Triangle Acute Difference)
/// - `2`: Exterior Angle & Double-Extended Base (`variant 0` = Standard / Algebraic Exterior, `1` = Double-Extended Base, `2` = Parallel + Triangle Combo, `3` = 3 Exterior Angles)
/// - `3`: Special Triangle Angle Puzzles (`variant 0` = Concave Boomerang, `1` = Split Triangle, `2` = Interior Angle Bisectors)
/// - `4`: Pythagoras Core & Algebraic Proofs (`variant 0` = Find Missing Side, `1` = Algebraic Ratio Proof, `2` = Interior-Point Pythagoras Proof)
/// - `5`: WAEC Pythagoras Applications (`variant 0` = Rhombus Diagonals, `1` = Isosceles Height, `2` = Double Right Triangle, `3` = Right Trapezium, `4` = Circle Chord / 2-Chord Bridge, `5` = Square Diagonal → Area, `6` = Double-Right Quadrilateral)
class ElemTheoremPreset {
  final String chipLabel;
  final int theoremMode;
  final int variant;
  final String p1;
  final String p2;
  final String p3;
  final String p4;

  const ElemTheoremPreset({
    required this.chipLabel,
    required this.theoremMode,
    this.variant = 0,
    this.p1 = '',
    this.p2 = '',
    this.p3 = '',
    this.p4 = '',
  });
}

/// Complete evaluated Elementary Theorems result with optional 4-part formal proof,
/// verified answers, exam protocol, steps, and synchronized Euclidean board scene.
class ElemTheoremResult {
  final int theoremMode;
  final int variant;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final ElemFormalProof? formalProof;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<ElemTheoremStep> steps;
  final ElemCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const ElemTheoremResult({
    required this.theoremMode,
    this.variant = 0,
    this.ruleRecallTitle = '',
    this.ruleRecallBody = '',
    this.formalProof,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory ElemTheoremResult.error({
    required int theoremMode,
    int variant = 0,
    required String message,
  }) {
    return ElemTheoremResult(
      theoremMode: theoremMode,
      variant: variant,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const ElemCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}