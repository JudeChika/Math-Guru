/// Represents a single pedagogical step in the SS1 Isosceles & Equilateral
/// Triangles solver (Theorem 6, Corollaries, Converse Proofs & Chained WAEC Puzzles).
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class IsoEqStep {
  final int stepNumber;
  final String ruleUsed; // e.g. "Theorem 6 (Base Angles Equal)", "SAS Congruence", "Exterior Angle"
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 theorem/rule recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const IsoEqStep({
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
class IsoEqProofRow {
  final String statementLaTeX;
  final String reasonText;
  final int stepIndex;

  const IsoEqProofRow({
    required this.statementLaTeX,
    required this.reasonText,
    required this.stepIndex,
  });
}

/// Official WAEC 4-part Formal Proof Card layout for Theorem 6, Converse & Symbolic Proofs:
/// 1. Given  2. To Prove  3. Construction  4. Formal Proof (Statement | Reason).
class IsoEqFormalProof {
  final String theoremTitle;
  final String statementWords;
  final String givenLaTeX;
  final String toProveLaTeX;
  final String constructionText;
  final List<IsoEqProofRow> proofRows;

  const IsoEqFormalProof({
    required this.theoremTitle,
    required this.statementWords,
    required this.givenLaTeX,
    required this.toProveLaTeX,
    required this.constructionText,
    required this.proofRows,
  });
}

/// Semantic layer roles for colour-coding isosceles & equilateral diagrams.
enum IsoEqLayerRole {
  baseShape, // Primary triangle sides (crimson red)
  auxiliaryLine, // Symmetry axis XT, extended base, perpendicular MN (deep purple)
  highlightShape, // Secondary triangle, known base angles, or congruent half (teal)
  targetResult, // Solved unknown angle or equal-side conclusion (emerald green)
  guideline, // Faint reference segments (blue-grey)
}

/// A labelled point in Euclidean Cartesian coordinates (+x right, +y up).
class IsoEqGeomPoint {
  final double x;
  final double y;
  final String label;
  final int stepIndex; // 1-based step when this point appears
  final double labelDx;
  final double labelDy;
  final bool isHighlight;

  const IsoEqGeomPoint({
    required this.x,
    required this.y,
    required this.label,
    required this.stepIndex,
    this.labelDx = 0,
    this.labelDy = -16,
    this.isHighlight = false,
  });
}

/// A straight line segment, triangle side, symmetry axis, or extended ray.
class IsoEqGeomLine {
  final double x1;
  final double y1;
  final double x2;
  final double y2;
  final int stepIndex;
  final IsoEqLayerRole role;
  final bool isDashed;
  final bool arrowStart;
  final bool arrowEnd;

  /// Number of equal-length tick marks at midpoint (`0` = none, `1` = `|`, `2` = `||`).
  final int equalTickMarks;
  final String midLabel;
  final double labelOffsetY;
  final List<int> activeOnSteps;

  const IsoEqGeomLine({
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
    required this.stepIndex,
    this.role = IsoEqLayerRole.baseShape,
    this.isDashed = false,
    this.arrowStart = false,
    this.arrowEnd = false,
    this.equalTickMarks = 0,
    this.midLabel = '',
    this.labelOffsetY = -12.0,
    this.activeOnSteps = const [],
  });
}

/// A circular angle arc (with optional translucent filled wedge) in CCW radians.
class IsoEqGeomArc {
  final double cx;
  final double cy;
  final double radius;
  final double startAngleRad;
  final double sweepAngleRad;
  final int stepIndex;
  final IsoEqLayerRole role;
  final bool fillSector;
  final bool isDoubleArc;
  final String label;
  final double labelRadiusOffset;
  final List<int> activeOnSteps;

  const IsoEqGeomArc({
    required this.cx,
    required this.cy,
    required this.radius,
    required this.startAngleRad,
    required this.sweepAngleRad,
    required this.stepIndex,
    this.role = IsoEqLayerRole.highlightShape,
    this.fillSector = true,
    this.isDoubleArc = false,
    this.label = '',
    this.labelRadiusOffset = 0.50,
    this.activeOnSteps = const [],
  });
}

/// A crisp 90° square right-angle corner marker at vertex (vx, vy).
class IsoEqGeomRightAngle {
  final double vx;
  final double vy;
  final double angle1Rad;
  final double angle2Rad;
  final double sizeWorld;
  final int stepIndex;
  final List<int> activeOnSteps;

  const IsoEqGeomRightAngle({
    required this.vx,
    required this.vy,
    required this.angle1Rad,
    required this.angle2Rad,
    this.sizeWorld = 0.42,
    required this.stepIndex,
    this.activeOnSteps = const [],
  });
}

/// Optional soft shaded triangle fill (e.g. to highlight congruent halves △XYT & △XZT).
class IsoEqFilledRegion {
  final List<({double x, double y})> vertices;
  final int stepIndex;
  final IsoEqLayerRole role;
  final List<int> activeOnSteps;

  const IsoEqFilledRegion({
    required this.vertices,
    required this.stepIndex,
    this.role = IsoEqLayerRole.highlightShape,
    this.activeOnSteps = const [],
  });
}

/// Encapsulates the complete interactive Euclidean diagram scene for playback.
class IsoEqCanvasData {
  final int totalSteps;
  final List<IsoEqFilledRegion> fills;
  final List<IsoEqGeomPoint> points;
  final List<IsoEqGeomLine> lines;
  final List<IsoEqGeomArc> arcs;
  final List<IsoEqGeomRightAngle> rightAngles;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const IsoEqCanvasData({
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

/// Pre-configured SS1 & WAEC Isosceles / Equilateral preset for instant 1-tap loading.
///
/// [isoMode] mapping:
/// - `0`: Formal Proof Studio (`variant 0` = Theorem 6 + Symmetry Corollaries, `1` = Equilateral 60° Proof)
/// - `1`: Single Isosceles Solver (`variant 0` = Given Vertical ∠, `1` = Given Base ∠, `2` = Given Base Exterior ∠, `3` = Given Apex Exterior ∠)
/// - `2`: Converse Proof Checker (Given 2 angles of △ABC → prove isosceles / identify equal opposite sides)
/// - `3`: Isosceles Angle-Ratio & Linear Word Problems (`variant 0` = Vertical = k × Base, `1` = Base = k × Vertical, `2` = Algebraic Base & Vertical Expressions)
/// - `4`: Chained Isosceles & Equilateral WAEC Puzzles
///        (`variant 0` = Chained Double Isosceles Numeric, `1` = Chained Double Isosceles Symbolic WAEC Proof x = y,
///         `2` = Nested Isosceles Inside Isosceles, `3` = Joined Isosceles Pair, `4` = Equilateral + Double Perpendicular)
class IsoEqPreset {
  final String chipLabel;
  final int isoMode;
  final int variant;
  final String p1;
  final String p2;

  const IsoEqPreset({
    required this.chipLabel,
    required this.isoMode,
    this.variant = 0,
    this.p1 = '',
    this.p2 = '',
  });
}

/// Complete evaluated Isosceles & Equilateral Triangles result with optional 4-part formal proof.
class IsoEqResult {
  final int isoMode;
  final int variant;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final IsoEqFormalProof? formalProof;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<IsoEqStep> steps;
  final IsoEqCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const IsoEqResult({
    required this.isoMode,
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

  factory IsoEqResult.error({
    required int isoMode,
    int variant = 0,
    required String message,
  }) {
    return IsoEqResult(
      isoMode: isoMode,
      variant: variant,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const IsoEqCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}