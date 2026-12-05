/// Represents a single pedagogical step in the SS1 Trigonometry (1)
/// Pythagoras' Theorem solver (Formal Proofs, Missing-Side & Converse Tester,
/// Composite Right Triangles, Shapes/Diagonals, and Bearings/Cardinal Directions).
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class PythStep {
  final int stepNumber;
  final String ruleUsed; // e.g. "Theorem 1 (Cosine Proof)", "Converse of Pythagoras", "Unit Conversion!"
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 rule/theorem recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const PythStep({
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
class PythProofRow {
  final String statementLaTeX;
  final String reasonText;
  final int stepIndex;

  const PythProofRow({
    required this.statementLaTeX,
    required this.reasonText,
    required this.stepIndex,
  });
}

/// Official WAEC 4-part Formal Proof Card layout for Theorem 1, Example 8 & Example 18:
/// 1. Given  2. To Prove  3. Construction  4. Formal Proof (Statement | Reason).
class PythFormalProof {
  final String theoremTitle;
  final String statementWords;
  final String givenLaTeX;
  final String toProveLaTeX;
  final String constructionText;
  final List<PythProofRow> proofRows;

  const PythFormalProof({
    required this.theoremTitle,
    required this.statementWords,
    required this.givenLaTeX,
    required this.toProveLaTeX,
    required this.constructionText,
    required this.proofRows,
  });
}

/// Semantic layer roles for colour-coding Pythagoras & bearing diagrams.
enum PythLayerRole {
  legA, // First perpendicular leg / vertical side (crimson red)
  legB, // Second perpendicular leg / horizontal side (teal)
  hypotenuse, // Hypotenuse / diagonal / distance apart (deep purple)
  auxiliaryLine, // Altitude drop YP, North arrow N↑, inner shared diagonal (indigo)
  targetResult, // Solved unknown side, diagonal, or bearing separation (emerald green)
  warningCheck, // Non-right triangle alert in Converse Tester (deep orange)
  guideline, // Faint reference / compass crosshairs (blue-grey)
}

/// A labelled point (vertex, airport, mast, or altitude foot) in Cartesian coords.
class PythGeomPoint {
  final double x;
  final double y;
  final String label;
  final int stepIndex; // 1-based step when this point appears
  final double labelDx;
  final double labelDy;
  final bool isHighlight;

  const PythGeomPoint({
    required this.x,
    required this.y,
    required this.label,
    required this.stepIndex,
    this.labelDx = 0,
    this.labelDy = -16,
    this.isHighlight = false,
  });
}

/// A straight line segment, triangle side, diagonal, altitude, or North bearing arrow.
class PythGeomLine {
  final double x1;
  final double y1;
  final double x2;
  final double y2;
  final int stepIndex;
  final PythLayerRole role;
  final bool isDashed;
  final bool arrowStart;
  final bool arrowEnd;

  /// Equal-length perpendicular tick marks (`0` = none, `1` = `|`, `2` = `||`).
  final int equalTickMarks;

  final String midLabel;
  final double labelOffsetX;
  final double labelOffsetY;
  final List<int> activeOnSteps;

  const PythGeomLine({
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
    required this.stepIndex,
    this.role = PythLayerRole.hypotenuse,
    this.isDashed = false,
    this.arrowStart = false,
    this.arrowEnd = false,
    this.equalTickMarks = 0,
    this.midLabel = '',
    this.labelOffsetX = 0.0,
    this.labelOffsetY = -12.0,
    this.activeOnSteps = const [],
  });
}

/// A circular angle arc (bearing sweep or acute angle marker) in CCW radians.
class PythGeomArc {
  final double cx;
  final double cy;
  final double radius;
  final double startAngleRad;
  final double sweepAngleRad;
  final int stepIndex;
  final PythLayerRole role;
  final bool fillSector;
  final String label;
  final double labelRadiusOffset;
  final List<int> activeOnSteps;

  const PythGeomArc({
    required this.cx,
    required this.cy,
    required this.radius,
    required this.startAngleRad,
    required this.sweepAngleRad,
    required this.stepIndex,
    this.role = PythLayerRole.auxiliaryLine,
    this.fillSector = true,
    this.label = '',
    this.labelRadiusOffset = 0.50,
    this.activeOnSteps = const [],
  });
}

/// A crisp 90° square right-angle corner marker at vertex (vx, vy).
class PythGeomRightAngle {
  final double vx;
  final double vy;
  final double angle1Rad;
  final double angle2Rad;
  final double sizeWorld;
  final int stepIndex;
  final List<int> activeOnSteps;

  const PythGeomRightAngle({
    required this.vx,
    required this.vy,
    required this.angle1Rad,
    required this.angle2Rad,
    this.sizeWorld = 0.42,
    required this.stepIndex,
    this.activeOnSteps = const [],
  });
}

/// Optional translucent shaded polygon/triangle fill for visual depth.
class PythFilledRegion {
  final List<({double x, double y})> vertices;
  final int stepIndex;
  final PythLayerRole role;
  final List<int> activeOnSteps;

  const PythFilledRegion({
    required this.vertices,
    required this.stepIndex,
    this.role = PythLayerRole.legB,
    this.activeOnSteps = const [],
  });
}

/// Encapsulates the complete interactive Euclidean Pythagoras & bearings scene.
class PythCanvasData {
  final int totalSteps;
  final List<PythFilledRegion> fills;
  final List<PythGeomPoint> points;
  final List<PythGeomLine> lines;
  final List<PythGeomArc> arcs;
  final List<PythGeomRightAngle> rightAngles;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const PythCanvasData({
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

/// Pre-configured SS1 & WAEC Pythagoras' Theorem preset for instant 1-tap loading.
///
/// [pythMode] mapping:
/// - `0`: Formal Proofs Studio
///        (`variant 0`=Theorem 1 Cosine Proof [y²=x²+z²],
///         `variant 1`=Example 8 Rectangle Diagonals [AC²+BD²=2(AB²+BC²)],
///         `variant 2`=Example 18 Algebraic Converse [m²−n², m²+n², 2mn])
/// - `1`: Missing-Side Table & Converse Right-Angle Tester (Table 15.3 & Corollary)
///        (`variant 0`=Missing Side [p1=a, p2=b, p3=c — leave 1 empty],
///         `variant 1`=Converse Tester [p1=a, p2=b, p3=c — enter all 3])
/// - `2`: Composite & Joined Right-Triangle Solvers (Ex. 9, Ex. 10 WAEC, Ex. 15.4 #2e/#5)
///        (`variant 0`=Extended-Base Double Right Δ [p1=h, p2=b1, p3=b2],
///         `variant 1`=Shared-Hypotenuse Isosceles Pair [p1=leg1, p2=leg2 → 2k²=a²+b²],
///         `variant 2`=Double-Right Quadrilateral Bridge [p1=leg1, p2=leg2, p3=topLeg → y])
/// - `3`: Shapes & Diagonals Applications (Ex. 15, Ex. 15.2 #2–#4, Ex. 15.3 #5, Ex. 15.4 #7)
///        (`variant 0`=Rhombus Diagonals [p1=d1, p2=d2 → Side],
///         `variant 1`=Equilateral Triangle Height [p1=side → Height],
///         `variant 2`=Rectangle Sides ↔ Diagonal [p1=L, p2=W, p3=Diag — leave 1 empty],
///         `variant 3`=Square Diagonal → Side & Area [p1=Diagonal])
/// - `4`: Bearings & Cardinal Directions Pythagoras Solver (Ex. 12, 16, 17 WAEC, Ex. 15.2 #5, Ex. 15.3 #4)
///        (`variant 0`=Perpendicular Cardinal Walk / Masts [p1=N/S dist, unit1, p2=E/W dist, unit2],
///         `variant 1`=Two-Bearing Speed×Time Separation [p1=B1, p2=Speed1, p3=B2, p4=Speed2, p5=Hours],
///         `variant 2`=Isosceles Bearing Return [p1=Distance d, p2=Bearing 045°/135°])
class PythPreset {
  final String chipLabel;
  final int pythMode;
  final int variant;
  final String p1;
  final String p2;
  final String p3;
  final String p4;
  final String p5;
  final String unit1;
  final String unit2;

  const PythPreset({
    required this.chipLabel,
    required this.pythMode,
    this.variant = 0,
    this.p1 = '',
    this.p2 = '',
    this.p3 = '',
    this.p4 = '',
    this.p5 = '',
    this.unit1 = 'cm',
    this.unit2 = 'cm',
  });
}

/// Complete evaluated Pythagoras' Theorem result with optional 4-part formal proof.
class PythResult {
  final int pythMode;
  final int variant;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final PythFormalProof? formalProof;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<PythStep> steps;
  final PythCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const PythResult({
    required this.pythMode,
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

  factory PythResult.error({
    required int pythMode,
    int variant = 0,
    required String message,
  }) {
    return PythResult(
      pythMode: pythMode,
      variant: variant,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const PythCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}