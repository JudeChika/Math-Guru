/// Represents a single pedagogical step in the SS1 Basic Geometric Theorems (2)
/// Congruent Triangles solver (SAS, ASA/AAS, SSS, RHS, Ambiguous SSA/AAA Traps,
/// Vertex-Order Naming, Shared-Side Figures, WAEC Angle-Side Traps & Riders).
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class CongStep {
  final int stepNumber;
  final String ruleUsed; // e.g. "SAS Test", "Vertex Correspondence", "Ambiguous SSA Trap"
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 theorem/rule recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const CongStep({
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
class CongProofRow {
  final String statementLaTeX;
  final String reasonText;
  final int stepIndex;

  const CongProofRow({
    required this.statementLaTeX,
    required this.reasonText,
    required this.stepIndex,
  });
}

/// Official WAEC 4-part Formal Proof Card layout for congruence riders:
/// 1. Given  2. To Prove  3. Construction  4. Formal Proof (Statement | Reason).
class CongFormalProof {
  final String theoremTitle;
  final String statementWords;
  final String givenLaTeX;
  final String toProveLaTeX;
  final String constructionText;
  final List<CongProofRow> proofRows;

  const CongFormalProof({
    required this.theoremTitle,
    required this.statementWords,
    required this.givenLaTeX,
    required this.toProveLaTeX,
    required this.constructionText,
    required this.proofRows,
  });
}

/// A single row in the Vertex-by-Vertex Correspondence Table (e.g. A ↔ P),
/// teaching students how to name congruent triangles in strictly matching order.
class CongCorrespondenceRow {
  final String leftVertex;
  final String rightVertex;
  final String reasonText;

  const CongCorrespondenceRow({
    required this.leftVertex,
    required this.rightVertex,
    required this.reasonText,
  });
}

/// Verdict badge state for congruence checks and trap guardrails.
enum CongVerdict {
  congruent, // Definitely congruent (green badge)
  ambiguousTrap, // Not necessarily congruent — SSA / AAA trap (amber/orange badge)
  notCongruent, // Definitely not congruent (red badge)
}

/// Semantic layer roles for colour-coding dual-triangle & composite diagrams.
enum CongLayerRole {
  triangleOne, // Primary first triangle outline (crimson red)
  triangleTwo, // Second triangle outline (indigo / deep purple)
  auxiliaryLine, // Shared side, bisector, altitude, or second ambiguous leg (deep purple)
  highlightMatch, // Matched sides / angles being compared (teal)
  targetResult, // Proven congruent conclusion / equal target part (emerald green)
  warningTrap, // Ambiguous SSA alternate position or non-matching trap (red/orange)
  guideline, // Faint reference / circle arc for SSA ambiguous swing (blue-grey)
}

/// A labelled vertex or intersection point in Euclidean Cartesian coordinates.
class CongGeomPoint {
  final double x;
  final double y;
  final String label;
  final int stepIndex; // 1-based step when this point appears
  final double labelDx;
  final double labelDy;
  final bool isHighlight;

  const CongGeomPoint({
    required this.x,
    required this.y,
    required this.label,
    required this.stepIndex,
    this.labelDx = 0,
    this.labelDy = -16,
    this.isHighlight = false,
  });
}

/// A straight line segment, triangle side, shared diagonal, or auxiliary ray.
class CongGeomLine {
  final double x1;
  final double y1;
  final double x2;
  final double y2;
  final int stepIndex;
  final CongLayerRole role;
  final bool isDashed;
  final bool arrowEnd;

  /// Number of equal-length perpendicular ticks at midpoint (`0` = none, `1` = `|`, `2` = `||`, `3` = `|||`).
  final int equalTickMarks;

  /// Number of parallel chevrons at midpoint (`0` = none, `1` = `>`, `2` = `>>`).
  final int parallelChevrons;

  final String midLabel;
  final double labelOffsetY;
  final List<int> activeOnSteps;

  const CongGeomLine({
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
    required this.stepIndex,
    this.role = CongLayerRole.triangleOne,
    this.isDashed = false,
    this.arrowEnd = false,
    this.equalTickMarks = 0,
    this.parallelChevrons = 0,
    this.midLabel = '',
    this.labelOffsetY = -12.0,
    this.activeOnSteps = const [],
  });
}

/// A circular angle arc (or SSA swing arc) in CCW radians.
/// Supports 1, 2, or 3 concentric arcs ([arcCount]) to pair matching angles clearly.
class CongGeomArc {
  final double cx;
  final double cy;
  final double radius;
  final double startAngleRad;
  final double sweepAngleRad;
  final int stepIndex;
  final CongLayerRole role;
  final bool fillSector;
  final int arcCount; // 1 = single arc, 2 = double arc, 3 = triple arc
  final bool isDashed; // Used for SSA ambiguous compass swing arc!
  final String label;
  final double labelRadiusOffset;
  final List<int> activeOnSteps;

  const CongGeomArc({
    required this.cx,
    required this.cy,
    required this.radius,
    required this.startAngleRad,
    required this.sweepAngleRad,
    required this.stepIndex,
    this.role = CongLayerRole.highlightMatch,
    this.fillSector = true,
    this.arcCount = 1,
    this.isDashed = false,
    this.label = '',
    this.labelRadiusOffset = 0.48,
    this.activeOnSteps = const [],
  });
}

/// A crisp 90° square right-angle corner marker at vertex (vx, vy).
class CongGeomRightAngle {
  final double vx;
  final double vy;
  final double angle1Rad;
  final double angle2Rad;
  final double sizeWorld;
  final int stepIndex;
  final List<int> activeOnSteps;

  const CongGeomRightAngle({
    required this.vx,
    required this.vy,
    required this.angle1Rad,
    required this.angle2Rad,
    this.sizeWorld = 0.40,
    required this.stepIndex,
    this.activeOnSteps = const [],
  });
}

/// Optional soft shaded triangle fill to visually distinguish congruent pairs.
class CongFilledRegion {
  final List<({double x, double y})> vertices;
  final int stepIndex;
  final CongLayerRole role;
  final List<int> activeOnSteps;

  const CongFilledRegion({
    required this.vertices,
    required this.stepIndex,
    this.role = CongLayerRole.triangleOne,
    this.activeOnSteps = const [],
  });
}

/// Encapsulates the complete interactive Euclidean congruence board scene.
class CongCanvasData {
  final int totalSteps;
  final List<CongFilledRegion> fills;
  final List<CongGeomPoint> points;
  final List<CongGeomLine> lines;
  final List<CongGeomArc> arcs;
  final List<CongGeomRightAngle> rightAngles;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const CongCanvasData({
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

/// Pre-configured SS1 & WAEC Congruent Triangles preset for instant 1-tap loading.
///
/// [congMode] mapping:
/// - `0`: 4 Congruence Tests & 2 Trap Guardrails Studio
///        (`variant 0`=SAS, `1`=ASA/AAS, `2`=SSS, `3`=RHS, `4`=SSA Ambiguous Trap, `5`=AAA Similarity Trap)
/// - `1`: Triangle Pair Congruence & Vertex-Order Checker (△ABC vs △PQR)
///        Uses [eq1], [eq2], [eq3] encoded as `"AB=PQ"`, `"BC=QR"`, `"AC=PR"`, `"A=P"`, `"B=Q"`, `"C=R"`, `"R90:B=Q"`
///        (Covers Example 7 & Ex. 14.2 #1, #8a–d!)
/// - `2`: Shared-Side / Overlapping Composite Figures (Example 8, Ex. 14.2 #2a–d, #4, #6)
///        (`variant 0`=Altitude Split RHS, `1`=Overlapping ASA, `2`=Kite Shared Diagonal SSS,
///         `3`=Parallelogram Strip AAS, `4`=Tri-Split SSS, `5`=Bowtie Diagonals SAS,
///         `6`=Rectangle Diagonal RHS/SAS/SSS, `7`=Central-Star Hexagon SAS)
/// - `3`: WAEC Angle-Side-Position Trap Solver (Ex. 14.2 #5 WAEC & #7)
///        Compares Triangle 1 & Triangle 2 given (ang1, ang2, side1, pos1) vs (ang3, ang4, side2, pos2)
///        where `pos` is `0` = Between both angles (opposite 3rd angle), `1` = Opposite Angle 1, `2` = Opposite Angle 2
/// - `4`: Formal Congruence Rider Proofs (Ex. 14.2 #3 & #9)
///        (`variant 0`=Intersecting Lines △ACY ≡ △AZB [SAS], `1`=Kite Diagonal Bisector Rider [SAS])
class CongPreset {
  final String chipLabel;
  final int congMode;
  final int variant;

  // Mode 1: 3 selected equalities between △ABC and △PQR
  final String eq1;
  final String eq2;
  final String eq3;

  // Mode 3: WAEC Angle-Side-Position comparison parameters
  final String p1; // Tri 1 Angle 1
  final String p2; // Tri 1 Angle 2
  final String p3; // Tri 1 Side length
  final int pos1; // Tri 1 Side position (0=Between, 1=Opp Ang1, 2=Opp Ang2)
  final String p4; // Tri 2 Angle 1
  final String p5; // Tri 2 Angle 2
  final String p6; // Tri 2 Side length
  final int pos2; // Tri 2 Side position (0=Between, 1=Opp Ang1, 2=Opp Ang2)

  const CongPreset({
    required this.chipLabel,
    required this.congMode,
    this.variant = 0,
    this.eq1 = '',
    this.eq2 = '',
    this.eq3 = '',
    this.p1 = '',
    this.p2 = '',
    this.p3 = '',
    this.pos1 = 0,
    this.p4 = '',
    this.p5 = '',
    this.p6 = '',
    this.pos2 = 0,
  });
}

/// Complete evaluated Congruent Triangles result with verdict badge, correspondence table,
/// remaining equal elements, optional 4-part formal proof, protocol, steps, and board scene.
class CongResult {
  final int congMode;
  final int variant;
  final CongVerdict verdict;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final List<CongCorrespondenceRow> correspondenceRows;
  final List<String> remainingEqualElementsLaTeX;
  final CongFormalProof? formalProof;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<CongStep> steps;
  final CongCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const CongResult({
    required this.congMode,
    this.variant = 0,
    this.verdict = CongVerdict.congruent,
    this.ruleRecallTitle = '',
    this.ruleRecallBody = '',
    this.correspondenceRows = const [],
    this.remainingEqualElementsLaTeX = const [],
    this.formalProof,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory CongResult.error({
    required int congMode,
    int variant = 0,
    required String message,
  }) {
    return CongResult(
      congMode: congMode,
      variant: variant,
      verdict: CongVerdict.notCongruent,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const CongCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}