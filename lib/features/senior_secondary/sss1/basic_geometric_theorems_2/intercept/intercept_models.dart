/// Represents a single pedagogical step in the SS1 Basic Geometric Theorems (2)
/// Intercept Theorem solver (Theorem 11, Equal Intercepts, Triangle Proportionality,
/// Parallel Base-Ratios, Hourglass Ratios, 3-Parallel Transfer & Midsegment Proof).
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class InterceptStep {
  final int stepNumber;
  final String ruleUsed; // e.g. "Theorem 11 (Equal Intercepts)", "Side-Splitter Proportion"
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 theorem/rule recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const InterceptStep({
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
class InterceptProofRow {
  final String statementLaTeX;
  final String reasonText;
  final int stepIndex;

  const InterceptProofRow({
    required this.statementLaTeX,
    required this.reasonText,
    required this.stepIndex,
  });
}

/// Official WAEC 4-part Formal Proof Card layout for Theorem 11 & Midsegment Proof:
/// 1. Given  2. To Prove  3. Construction  4. Formal Proof (Statement | Reason).
class InterceptFormalProof {
  final String theoremTitle;
  final String statementWords;
  final String givenLaTeX;
  final String toProveLaTeX;
  final String constructionText;
  final List<InterceptProofRow> proofRows;

  const InterceptFormalProof({
    required this.theoremTitle,
    required this.statementWords,
    required this.givenLaTeX,
    required this.toProveLaTeX,
    required this.constructionText,
    required this.proofRows,
  });
}

/// Semantic layer roles for colour-coding parallel-intercept & proportion diagrams.
enum InterceptLayerRole {
  parallelRail, // Primary parallel lines with chevrons (crimson red)
  transversal, // Primary transversals / triangle slant sides (indigo)
  auxiliaryLine, // Auxiliary parallels GS ∥ UK, diagonal AC, height drop (deep purple)
  highlightMatch, // Known segments, congruent triangles, or equal-tick strips (teal)
  targetResult, // Solved unknown segment, ratio base, or proved intercept (emerald green)
  warningTrap, // Highlighted WAEC trap (e.g. m:n vs m:(m+n)) (deep orange)
  guideline, // Faint reference segments (blue-grey)
}

/// A labelled point (vertex or intercept cut) in Euclidean Cartesian coordinates.
class InterceptPoint {
  final double x;
  final double y;
  final String label;
  final int stepIndex; // 1-based step when this point appears
  final double labelDx;
  final double labelDy;
  final bool isHighlight;

  const InterceptPoint({
    required this.x,
    required this.y,
    required this.label,
    required this.stepIndex,
    this.labelDx = 0,
    this.labelDy = -16,
    this.isHighlight = false,
  });
}

/// A straight line segment, parallel rail, transversal, or auxiliary line.
class InterceptLine {
  final double x1;
  final double y1;
  final double x2;
  final double y2;
  final int stepIndex;
  final InterceptLayerRole role;
  final bool isDashed;
  final bool arrowStart;
  final bool arrowEnd;

  /// Number of parallel chevrons (`0` = none, `1` = `>`, `2` = `>>`).
  final int parallelChevrons;

  /// Number of equal-length perpendicular ticks (`0` = none, `1` = `|`, `2` = `||`).
  final int equalTickMarks;

  final String midLabel;
  final double labelOffsetX;
  final double labelOffsetY;
  final List<int> activeOnSteps;

  const InterceptLine({
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
    required this.stepIndex,
    this.role = InterceptLayerRole.parallelRail,
    this.isDashed = false,
    this.arrowStart = false,
    this.arrowEnd = false,
    this.parallelChevrons = 0,
    this.equalTickMarks = 0,
    this.midLabel = '',
    this.labelOffsetX = 0.0,
    this.labelOffsetY = -12.0,
    this.activeOnSteps = const [],
  });
}

/// A circular angle arc (with optional translucent sector fill) in CCW radians.
class InterceptArc {
  final double cx;
  final double cy;
  final double radius;
  final double startAngleRad;
  final double sweepAngleRad;
  final int stepIndex;
  final InterceptLayerRole role;
  final bool fillSector;
  final int arcCount; // 1 or 2 concentric arcs
  final String label;
  final double labelRadiusOffset;
  final List<int> activeOnSteps;

  const InterceptArc({
    required this.cx,
    required this.cy,
    required this.radius,
    required this.startAngleRad,
    required this.sweepAngleRad,
    required this.stepIndex,
    this.role = InterceptLayerRole.highlightMatch,
    this.fillSector = true,
    this.arcCount = 1,
    this.label = '',
    this.labelRadiusOffset = 0.45,
    this.activeOnSteps = const [],
  });
}

/// A crisp 90° square right-angle corner marker at vertex (vx, vy).
class InterceptRightAngle {
  final double vx;
  final double vy;
  final double angle1Rad;
  final double angle2Rad;
  final double sizeWorld;
  final int stepIndex;
  final List<int> activeOnSteps;

  const InterceptRightAngle({
    required this.vx,
    required this.vy,
    required this.angle1Rad,
    required this.angle2Rad,
    this.sizeWorld = 0.38,
    required this.stepIndex,
    this.activeOnSteps = const [],
  });
}

/// Optional shaded region (for congruent △GSH ≡ △HTI or trapezium midsegment triangles).
class InterceptFilledRegion {
  final List<({double x, double y})> vertices;
  final int stepIndex;
  final InterceptLayerRole role;
  final List<int> activeOnSteps;

  const InterceptFilledRegion({
    required this.vertices,
    required this.stepIndex,
    this.role = InterceptLayerRole.highlightMatch,
    this.activeOnSteps = const [],
  });
}

/// Encapsulates the complete interactive Euclidean intercept diagram scene.
class InterceptCanvasData {
  final int totalSteps;
  final List<InterceptFilledRegion> fills;
  final List<InterceptPoint> points;
  final List<InterceptLine> lines;
  final List<InterceptArc> arcs;
  final List<InterceptRightAngle> rightAngles;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const InterceptCanvasData({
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

/// Pre-configured SS1 & WAEC Intercept Theorem preset for instant 1-tap loading.
///
/// [interceptMode] mapping:
/// - `0`: Theorem 11 Formal Proof Studio (Equal Intercept Theorem — Fig. 14.46)
/// - `1`: Equal-Intercept Counting & Segment Solver (Example 9, Ex. 14.3 #1a, #1b, #2, #8, #9)
///        p1=known ticks k₁, p2=known length L₁, p3=target ticks k₂
/// - `2`: Triangle Parallel-Line Proportionality Solver (Example 10 & Ex. 14.3 #7)
///        (`variant 0`=4-Segment Side Splitter [a, b, c, d — leave 1 empty],
///         `variant 1`=Multi-Parallel 3-Strip Chain [top1, top3, bot1, bot2, bot3 -> middle x])
/// - `3`: Parallel Base-Ratio & Split-Trapezium Solver (Ex. 14.3 #1c & #3)
///        (`variant 0`=Parallel Base Ratio a:b [m, n, optional base],
///         `variant 1`=Split Right-Trapezium Midline [top, slantHalf, heightHalf])
/// - `4`: Hourglass (Bowtie) Parallel-Intercept Ratio Solver (Ex. 14.3 #4 & #10)
///        (`variant 0`=Hourglass Base Ratio x:y [topArm, botArm],
///         `variant 1`=Extended Triangle Hourglass |RM|:|RP| [|RS|, |NP|])
/// - `5`: 3-Parallel Ratio Transfer & Trapezium Midsegment Proof (WAEC Ex. 14.3 #5 & #6)
///        (`variant 0`=WAEC 3-Parallel Ratio Transfer |RU|:|US| = m:n -> |PQ|:|TQ|,
///         `variant 1`=Trapezium Midsegment Formal Proof |EG| = ½(|BC| + |AF|) + optional numeric check)
class InterceptPreset {
  final String chipLabel;
  final int interceptMode;
  final int variant;
  final String p1;
  final String p2;
  final String p3;
  final String p4;
  final String p5;

  const InterceptPreset({
    required this.chipLabel,
    required this.interceptMode,
    this.variant = 0,
    this.p1 = '',
    this.p2 = '',
    this.p3 = '',
    this.p4 = '',
    this.p5 = '',
  });
}

/// Complete evaluated Intercept Theorem result with optional 4-part formal proof.
class InterceptResult {
  final int interceptMode;
  final int variant;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final InterceptFormalProof? formalProof;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<InterceptStep> steps;
  final InterceptCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const InterceptResult({
    required this.interceptMode,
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

  factory InterceptResult.error({
    required int interceptMode,
    int variant = 0,
    required String message,
  }) {
    return InterceptResult(
      interceptMode: interceptMode,
      variant: variant,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const InterceptCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}