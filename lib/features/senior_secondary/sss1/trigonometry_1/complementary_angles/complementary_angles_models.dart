/// Represents a single pedagogical step in the SS1 Complementary Angles solver
/// (Co-Function Formal Proof, Direct Equations, Linear Algebraic Equations, and
/// Complementary Right-Triangle Ratio Bridge).
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class CompAngleStep {
  final int stepNumber;
  final String ruleUsed; // e.g. "Co-Function Identity", "Convert sin → cos(90° − A)", "Collect Like Terms"
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 identity/rule recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const CompAngleStep({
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
class CompProofRow {
  final String statementLaTeX;
  final String reasonText;
  final int stepIndex;

  const CompProofRow({
    required this.statementLaTeX,
    required this.reasonText,
    required this.stepIndex,
  });
}

/// Official WAEC 4-part Formal Proof Card layout for the Co-Function Theorem:
/// 1. Given  2. To Prove  3. Construction  4. Formal Proof (Statement | Reason).
class CompFormalProof {
  final String theoremTitle;
  final String statementWords;
  final String givenLaTeX;
  final String toProveLaTeX;
  final String constructionText;
  final List<CompProofRow> proofRows;

  const CompFormalProof({
    required this.theoremTitle,
    required this.statementWords,
    required this.givenLaTeX,
    required this.toProveLaTeX,
    required this.constructionText,
    required this.proofRows,
  });
}

/// Semantic layer roles for colour-coding complementary right-triangle diagrams.
enum CompLayerRole {
  sideC, // Vertical side c (OPP for θ, ADJ for 90°−θ — crimson red)
  sideA, // Horizontal side a (ADJ for θ, OPP for 90°−θ — teal)
  hypotenuseB, // Hypotenuse b opposite 90° at B (deep purple)
  angleTheta, // Reference angle θ at C (emerald green)
  angleComp, // Complementary angle (90° − θ) at A (indigo)
  guideline, // Faint reference segments (blue-grey)
}

/// A labelled point (vertex A, B, or C) in Euclidean Cartesian coordinates.
class CompGeomPoint {
  final double x;
  final double y;
  final String label;
  final int stepIndex; // 1-based step when this point appears
  final double labelDx;
  final double labelDy;
  final bool isHighlight;

  const CompGeomPoint({
    required this.x,
    required this.y,
    required this.label,
    required this.stepIndex,
    this.labelDx = 0,
    this.labelDy = -16,
    this.isHighlight = false,
  });
}

/// A straight line segment (side a, b, or c) in Euclidean Cartesian coordinates.
class CompGeomLine {
  final double x1;
  final double y1;
  final double x2;
  final double y2;
  final int stepIndex;
  final CompLayerRole role;
  final bool isDashed;
  final String midLabel;
  final double labelOffsetX;
  final double labelOffsetY;
  final List<int> activeOnSteps;

  const CompGeomLine({
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
    required this.stepIndex,
    this.role = CompLayerRole.hypotenuseB,
    this.isDashed = false,
    this.midLabel = '',
    this.labelOffsetX = 0.0,
    this.labelOffsetY = -12.0,
    this.activeOnSteps = const [],
  });
}

/// A circular angle arc (with optional translucent filled wedge) in CCW radians.
class CompGeomArc {
  final double cx;
  final double cy;
  final double radius;
  final double startAngleRad;
  final double sweepAngleRad;
  final int stepIndex;
  final CompLayerRole role;
  final bool fillSector;
  final int arcCount; // 1 or 2 concentric arcs
  final String label;
  final double labelRadiusOffset;
  final List<int> activeOnSteps;

  const CompGeomArc({
    required this.cx,
    required this.cy,
    required this.radius,
    required this.startAngleRad,
    required this.sweepAngleRad,
    required this.stepIndex,
    this.role = CompLayerRole.angleTheta,
    this.fillSector = true,
    this.arcCount = 1,
    this.label = '',
    this.labelRadiusOffset = 0.52,
    this.activeOnSteps = const [],
  });
}

/// A crisp 90° square right-angle corner marker at vertex B.
class CompGeomRightAngle {
  final double vx;
  final double vy;
  final double angle1Rad;
  final double angle2Rad;
  final double sizeWorld;
  final int stepIndex;
  final List<int> activeOnSteps;

  const CompGeomRightAngle({
    required this.vx,
    required this.vy,
    required this.angle1Rad,
    required this.angle2Rad,
    this.sizeWorld = 0.42,
    required this.stepIndex,
    this.activeOnSteps = const [],
  });
}

/// Optional soft translucent triangle fill for clean visual depth.
class CompFilledRegion {
  final List<({double x, double y})> vertices;
  final int stepIndex;
  final CompLayerRole role;

  const CompFilledRegion({
    required this.vertices,
    required this.stepIndex,
    this.role = CompLayerRole.sideA,
  });
}

/// Encapsulates the complete interactive Euclidean complementary-angles scene.
class CompCanvasData {
  final int totalSteps;
  final List<CompFilledRegion> fills;
  final List<CompGeomPoint> points;
  final List<CompGeomLine> lines;
  final List<CompGeomArc> arcs;
  final List<CompGeomRightAngle> rightAngles;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const CompCanvasData({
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

/// Pre-configured SS1, WAEC & NECO Complementary Angles preset for 1-tap loading.
///
/// [compMode] mapping:
/// - `0`: Formal Proof Studio — Co-Function Identities (optional test acute angle in [p1])
/// - `1`: Direct Complementary Equation Solver (`variant 0`: sin(p1) = cos(p2), `variant 1`: cos(p1) = sin(p2))
/// - `2`: Linear Algebraic Co-Function Equation Solver (`variant 0`: sin(p1) = cos(p2), `variant 1`: cos(p1) = sin(p2))
/// - `3`: Complementary Right-Triangle Ratio Bridge (`variant 0`: given cos A = p1, `variant 1`: given sin A = p1)
class CompAnglePreset {
  final String chipLabel;
  final int compMode;
  final int variant;
  final String p1;
  final String p2;

  const CompAnglePreset({
    required this.chipLabel,
    required this.compMode,
    this.variant = 0,
    this.p1 = '',
    this.p2 = '',
  });
}

/// Complete evaluated Complementary Angles result with optional 4-part formal proof,
/// verified answers, exam protocol, steps, and synchronized diagram scene.
class CompAngleResult {
  final int compMode;
  final int variant;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final CompFormalProof? formalProof;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<CompAngleStep> steps;
  final CompCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const CompAngleResult({
    required this.compMode,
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

  factory CompAngleResult.error({
    required int compMode,
    int variant = 0,
    required String message,
  }) {
    return CompAngleResult(
      compMode: compMode,
      variant: variant,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const CompCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}