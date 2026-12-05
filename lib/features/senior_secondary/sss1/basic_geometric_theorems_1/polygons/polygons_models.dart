/// Represents a single pedagogical step in the SS1 Polygons theorem solver
/// (Table 13.1, Classification, Theorems 4 & 5, and Algebraic Polygon Solvers).
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class PolyTheoremStep {
  final int stepNumber;
  final String ruleUsed; // e.g. "Theorem 4", "Theorem 5 (360°)", "Collect Like Terms"
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 theorem/rule recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const PolyTheoremStep({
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
class PolyProofRow {
  final String statementLaTeX;
  final String reasonText;
  final int stepIndex;

  const PolyProofRow({
    required this.statementLaTeX,
    required this.reasonText,
    required this.stepIndex,
  });
}

/// Official WAEC 4-part Formal Proof Card layout for Theorems 4 & 5:
/// 1. Given  2. To Prove  3. Construction  4. Formal Proof (Statement | Reason).
class PolyFormalProof {
  final String theoremTitle;
  final String statementWords;
  final String givenLaTeX;
  final String toProveLaTeX;
  final String constructionText;
  final List<PolyProofRow> proofRows;

  const PolyFormalProof({
    required this.theoremTitle,
    required this.statementWords,
    required this.givenLaTeX,
    required this.toProveLaTeX,
    required this.constructionText,
    required this.proofRows,
  });
}

/// Semantic layer roles for colour-coding polygon diagrams during playback.
enum PolyLayerRole {
  polygonEdge, // Primary outer sides of the polygon (crimson red)
  auxiliaryLine, // Diagonals, centre spokes from U, or extended rays (deep purple)
  highlightShape, // Highlighted interior angle or triangulation wedge (teal)
  targetResult, // Solved unknown interior/exterior angle or reflex corner (emerald green)
  guideline, // Faint reference segments (blue-grey)
}

/// A labelled point (vertex or interior centre U) in Euclidean coordinates.
class PolyGeomPoint {
  final double x;
  final double y;
  final String label;
  final int stepIndex; // 1-based step when this point appears
  final double labelDx;
  final double labelDy;
  final bool isHighlight;

  const PolyGeomPoint({
    required this.x,
    required this.y,
    required this.label,
    required this.stepIndex,
    this.labelDx = 0,
    this.labelDy = -16,
    this.isHighlight = false,
  });
}

/// A straight line segment, polygon side, diagonal, spoke, or extended ray.
class PolyGeomLine {
  final double x1;
  final double y1;
  final double x2;
  final double y2;
  final int stepIndex;
  final PolyLayerRole role;
  final bool isDashed;
  final bool arrowEnd;
  final int equalTickMarks; // 0 = none, 1 = | (for regular polygons)
  final String midLabel;
  final List<int> activeOnSteps;

  const PolyGeomLine({
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
    required this.stepIndex,
    this.role = PolyLayerRole.polygonEdge,
    this.isDashed = false,
    this.arrowEnd = false,
    this.equalTickMarks = 0,
    this.midLabel = '',
    this.activeOnSteps = const [],
  });
}

/// A circular angle arc (with optional translucent sector fill) in CCW radians.
class PolyGeomArc {
  final double cx;
  final double cy;
  final double radius;
  final double startAngleRad;
  final double sweepAngleRad;
  final int stepIndex;
  final PolyLayerRole role;
  final bool fillSector;
  final bool isDoubleArc;
  final String label;
  final double labelRadiusOffset;
  final List<int> activeOnSteps;

  const PolyGeomArc({
    required this.cx,
    required this.cy,
    required this.radius,
    required this.startAngleRad,
    required this.sweepAngleRad,
    required this.stepIndex,
    this.role = PolyLayerRole.highlightShape,
    this.fillSector = true,
    this.isDoubleArc = false,
    this.label = '',
    this.labelRadiusOffset = 0.45,
    this.activeOnSteps = const [],
  });
}

/// Optional shaded polygon fill to give clean visual depth to the shape.
class PolyFilledRegion {
  final List<({double x, double y})> vertices;
  final int stepIndex;
  final PolyLayerRole role;

  const PolyFilledRegion({
    required this.vertices,
    required this.stepIndex,
    this.role = PolyLayerRole.polygonEdge,
  });
}

/// Encapsulates the complete interactive Euclidean polygon board scene.
class PolyCanvasData {
  final int totalSteps;
  final List<PolyFilledRegion> fills;
  final List<PolyGeomPoint> points;
  final List<PolyGeomLine> lines;
  final List<PolyGeomArc> arcs;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const PolyCanvasData({
    this.totalSteps = 1,
    this.fills = const [],
    this.points = const [],
    this.lines = const [],
    this.arcs = const [],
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

/// Pre-configured SS1 & WAEC Polygons preset for instant 1-tap loading.
///
/// [polyMode] mapping:
/// - `0`: Polygon Name, Classification & Triangulation Explorer (`variant 0` = Regular/Convex, `1` = Re-entrant / Concave Demo)
/// - `1`: Formal Proofs Studio (`variant 0` = Theorem 4 [Interior Sum = (2n-4) right angles], `1` = Theorem 5 [Exterior Sum = 360°])
/// - `2`: Interior Angle Sum ↔ Number of Sides (`variant 0` = Given n → Sum, `1` = Given Sum S° → Find n)
/// - `3`: Regular Polygon Angle ↔ Sides (`variant 0` = Given Interior ∠ → Find n, `1` = Given Exterior ∠ → Find n, `2` = Algebraic Side Count (aA + b) + Interior ∠ → Find A)
/// - `4`: Algebraic Interior / Exterior Polygon Angles (`variant 0` = Interior Sum, `1` = Exterior Sum = 360°)
/// - `5`: Partially Equal Angles & Missing-Exterior Bridge (`variant 0` = 1 Known + (n-1) Equal Angles, `1` = (n-1) Known Angles → Missing Interior & Exterior Angle)
class PolyPreset {
  final String chipLabel;
  final int polyMode;
  final int variant;
  final String p1;
  final String p2;
  final String p3;
  final String p4;
  final String p5;
  final String p6;

  const PolyPreset({
    required this.chipLabel,
    required this.polyMode,
    this.variant = 0,
    this.p1 = '',
    this.p2 = '',
    this.p3 = '',
    this.p4 = '',
    this.p5 = '',
    this.p6 = '',
  });
}

/// Complete evaluated Polygons result with optional 4-part formal proof,
/// verified answers, exam protocol, steps, and synchronized diagram scene.
class PolyTheoremResult {
  final int polyMode;
  final int variant;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final PolyFormalProof? formalProof;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<PolyTheoremStep> steps;
  final PolyCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const PolyTheoremResult({
    required this.polyMode,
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

  factory PolyTheoremResult.error({
    required int polyMode,
    int variant = 0,
    required String message,
  }) {
    return PolyTheoremResult(
      polyMode: polyMode,
      variant: variant,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const PolyCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}