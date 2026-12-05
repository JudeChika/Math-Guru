/// Represents a single pedagogical step in the SS1 Basic Geometric Theorems (2)
/// More Elementary Theorems solver (Theorems 7–10, Parallel Zig-Zag & Area Riders).
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class MoreElemStep {
  final int stepNumber;
  final String ruleUsed; // e.g. "Theorem 7 (ASA)", "Auxiliary Parallel", "Theorem 10"
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 theorem/rule recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const MoreElemStep({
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
class MoreElemProofRow {
  final String statementLaTeX;
  final String reasonText;
  final int stepIndex;

  const MoreElemProofRow({
    required this.statementLaTeX,
    required this.reasonText,
    required this.stepIndex,
  });
}

/// Official WAEC 4-part Formal Proof Card layout for Theorems 7, 8, 9, 10 & Riders:
/// 1. Given  2. To Prove  3. Construction  4. Formal Proof (Statement | Reason).
class MoreElemFormalProof {
  final String theoremTitle;
  final String statementWords;
  final String givenLaTeX;
  final String toProveLaTeX;
  final String constructionText;
  final List<MoreElemProofRow> proofRows;

  const MoreElemFormalProof({
    required this.theoremTitle,
    required this.statementWords,
    required this.givenLaTeX,
    required this.toProveLaTeX,
    required this.constructionText,
    required this.proofRows,
  });
}

/// Semantic layer roles for colour-coding theorem, zig-zag, and area diagrams.
enum MoreElemLayerRole {
  baseShape, // Primary parallelogram, triangle, or parallel bend lines (crimson red)
  auxiliaryLine, // Auxiliary parallel lines, diagonals, completed parallelograms (deep purple)
  highlightShape, // First congruent triangle, F/Z/C pair, or shared base region (teal)
  targetResult, // Second equal-area figure, solved unknown angle/length (emerald green)
  guideline, // Faint reference segments (blue-grey)
}

/// A labelled point (vertex, diagonal intersection, or bend corner) in Euclidean coords.
class MoreElemPoint {
  final double x;
  final double y;
  final String label;
  final int stepIndex; // 1-based step when this point appears
  final double labelDx;
  final double labelDy;
  final bool isHighlight;

  const MoreElemPoint({
    required this.x,
    required this.y,
    required this.label,
    required this.stepIndex,
    this.labelDx = 0,
    this.labelDy = -16,
    this.isHighlight = false,
  });
}

/// A straight line segment, side, diagonal, or auxiliary parallel line.
class MoreElemLine {
  final double x1;
  final double y1;
  final double x2;
  final double y2;
  final int stepIndex;
  final MoreElemLayerRole role;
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

  const MoreElemLine({
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
    required this.stepIndex,
    this.role = MoreElemLayerRole.baseShape,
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
class MoreElemArc {
  final double cx;
  final double cy;
  final double radius;
  final double startAngleRad;
  final double sweepAngleRad;
  final int stepIndex;
  final MoreElemLayerRole role;
  final bool fillSector;
  final bool isDoubleArc;
  final String label;
  final double labelRadiusOffset;
  final List<int> activeOnSteps;

  const MoreElemArc({
    required this.cx,
    required this.cy,
    required this.radius,
    required this.startAngleRad,
    required this.sweepAngleRad,
    required this.stepIndex,
    this.role = MoreElemLayerRole.highlightShape,
    this.fillSector = true,
    this.isDoubleArc = false,
    this.label = '',
    this.labelRadiusOffset = 0.50,
    this.activeOnSteps = const [],
  });
}

/// A crisp 90° square right-angle corner marker at vertex (vx, vy).
class MoreElemRightAngle {
  final double vx;
  final double vy;
  final double angle1Rad;
  final double angle2Rad;
  final double sizeWorld;
  final int stepIndex;
  final List<int> activeOnSteps;

  const MoreElemRightAngle({
    required this.vx,
    required this.vy,
    required this.angle1Rad,
    required this.angle2Rad,
    this.sizeWorld = 0.42,
    required this.stepIndex,
    this.activeOnSteps = const [],
  });
}

/// Optional shaded triangle/parallelogram region (for congruent/equal-area proofs).
class MoreElemFilledRegion {
  final List<({double x, double y})> vertices;
  final int stepIndex;
  final MoreElemLayerRole role;
  final List<int> activeOnSteps;

  const MoreElemFilledRegion({
    required this.vertices,
    required this.stepIndex,
    this.role = MoreElemLayerRole.highlightShape,
    this.activeOnSteps = const [],
  });
}

/// Encapsulates the complete interactive Euclidean diagram scene for playback.
class MoreElemCanvasData {
  final int totalSteps;
  final List<MoreElemFilledRegion> fills;
  final List<MoreElemPoint> points;
  final List<MoreElemLine> lines;
  final List<MoreElemArc> arcs;
  final List<MoreElemRightAngle> rightAngles;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const MoreElemCanvasData({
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

/// Pre-configured SS1 & WAEC More Elementary Theorems preset for 1-tap loading.
///
/// [thmMode] mapping:
/// - `0`: Formal Proofs Studio
///        (`variant 0`=Theorem 7 [Opposite Sides & ∠s], `1`=Theorem 8 [Diagonals Bisect],
///         `2`=Theorem 9 [Parallelograms Equal Area], `3`=Theorem 10 [Triangles Equal Area],
///         `4`=Example 5 [Diagonal Halves Area], `5`=WAEC Rider Ex. 14.1 #20 [△BAF≡△ACD & FACE=ADEB])
/// - `1`: Parallelogram Equal-Elements Inspector (Example 1 — all 7 equal relationships)
/// - `2`: Collinear Dual Parallelograms on Same Base (Example 3, Ex. 14.1 #7, #11)
///        (`variant 0`=Forward Gap [Base + Gap → Total], `1`=Forward Overlap [Base + Overlap → Total],
///         `2`=Reverse [Total + Gap → Shared Base])
/// - `3`: WAEC Parallel-Line Bend & Zig-Zag Riders (Example 4, Ex. 14.1 #2–#6)
///        (`variant 0`=Reflex Elbow Bend, `1`=V-Trough Co-Interior Bend,
///         `2`=2-Bend Reflex Step Rider, `3`=3-Bend Multi-Zig-Zag, `4`=Parallel Ray + Transversal Fork)
/// - `4`: Equal-Area Triangles & Parallelograms Between Parallels (Example 6, Ex. 14.1 #8a, #8b, #10)
///        (`variant 0`=Same Base Between Parallels, `1`=Subtract Shared △ [XPY = QPZ],
///         `2`=Add Shared △ [XYZ = RPZ], `3`=Rhombus Sub-Parallelograms [RSMP = XYMP])
/// - `5`: Parallelogram & Triangle Area-Height-Pythagoras Calculator (Ex. 14.1 #9, #13, #19)
///        (`variant 0`=Area ↔ Base & Height, `1`=Half-Area Triangle Inside ∥gm,
///         `2`=WAEC Right-Triangle Height Bridge [HQ, PQ → Area])
class MoreElemPreset {
  final String chipLabel;
  final int thmMode;
  final int variant;
  final String p1;
  final String p2;
  final String p3;

  const MoreElemPreset({
    required this.chipLabel,
    required this.thmMode,
    this.variant = 0,
    this.p1 = '',
    this.p2 = '',
    this.p3 = '',
  });
}

/// Complete evaluated More Elementary Theorems result with optional 4-part formal proof.
class MoreElemResult {
  final int thmMode;
  final int variant;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final MoreElemFormalProof? formalProof;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<MoreElemStep> steps;
  final MoreElemCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const MoreElemResult({
    required this.thmMode,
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

  factory MoreElemResult.error({
    required int thmMode,
    int variant = 0,
    required String message,
  }) {
    return MoreElemResult(
      thmMode: thmMode,
      variant: variant,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const MoreElemCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}