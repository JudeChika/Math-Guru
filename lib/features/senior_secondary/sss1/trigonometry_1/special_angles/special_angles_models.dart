/// Represents a single pedagogical step in the SS1 Special Angles (45°, 30°, 60°,
/// 0°, 90°) solver, exact surd expression evaluator, and "without tables" triangle solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class SpecAngStep {
  final int stepNumber;
  final String ruleUsed; // e.g. "1:1:√2 Triangle", "Rationalise Surd", "Conjugate Rationalisation"
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 rule/triangle recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const SpecAngStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// A single row in the complete Special-Angle Summary Table (Table 15.4:
/// sin, cos, tan, cosec, sec, cot across 0°, 30°, 45°, 60°, 90°).
class SpecAngTableRow {
  final String ratioName;
  final String deg0LaTeX;
  final String deg30LaTeX;
  final String deg45LaTeX;
  final String deg60LaTeX;
  final String deg90LaTeX;

  const SpecAngTableRow({
    required this.ratioName,
    required this.deg0LaTeX,
    required this.deg30LaTeX,
    required this.deg45LaTeX,
    required this.deg60LaTeX,
    required this.deg90LaTeX,
  });
}

/// Semantic layer roles for colour-coding special-angle & exact-surd diagrams.
enum SpecAngLayerRole {
  oppositeSide, // OPP side relative to reference angle (crimson red)
  adjacentSide, // ADJ side relative to reference angle (teal)
  hypotenuseSide, // HYP side opposite 90° (deep purple)
  auxiliaryLine, // Altitude BD = √3, symmetry cut, shared diagonal x (indigo)
  targetResult, // Solved exact surd side or active special angle (emerald green)
  guideline, // Reference extensions & secondary equilateral half (blue-grey)
}

/// A labelled vertex or midpoint in Euclidean Cartesian coordinates.
class SpecAngPoint {
  final double x;
  final double y;
  final String label;
  final int stepIndex; // 1-based step when this point appears
  final double labelDx;
  final double labelDy;
  final bool isHighlight;

  const SpecAngPoint({
    required this.x,
    required this.y,
    required this.label,
    required this.stepIndex,
    this.labelDx = 0,
    this.labelDy = -16,
    this.isHighlight = false,
  });
}

/// A straight line segment, triangle side, altitude, or shared leg.
class SpecAngLine {
  final double x1;
  final double y1;
  final double x2;
  final double y2;
  final int stepIndex;
  final SpecAngLayerRole role;
  final bool isDashed;
  final int equalTickMarks; // 0 = none, 1 = |, 2 = ||
  final String midLabel;
  final double labelOffsetX;
  final double labelOffsetY;
  final List<int> activeOnSteps;

  const SpecAngLine({
    required this.x1,
    required this.y1,
    required this.x2,
    required this.y2,
    required this.stepIndex,
    this.role = SpecAngLayerRole.hypotenuseSide,
    this.isDashed = false,
    this.equalTickMarks = 0,
    this.midLabel = '',
    this.labelOffsetX = 0.0,
    this.labelOffsetY = -12.0,
    this.activeOnSteps = const [],
  });
}

/// A circular angle arc (with optional translucent filled sector) in CCW radians.
class SpecAngArc {
  final double cx;
  final double cy;
  final double radius;
  final double startAngleRad;
  final double sweepAngleRad;
  final int stepIndex;
  final SpecAngLayerRole role;
  final bool fillSector;
  final int arcCount; // 1 or 2 concentric arcs
  final String label;
  final double labelRadiusOffset;
  final List<int> activeOnSteps;

  const SpecAngArc({
    required this.cx,
    required this.cy,
    required this.radius,
    required this.startAngleRad,
    required this.sweepAngleRad,
    required this.stepIndex,
    this.role = SpecAngLayerRole.targetResult,
    this.fillSector = true,
    this.arcCount = 1,
    this.label = '',
    this.labelRadiusOffset = 0.52,
    this.activeOnSteps = const [],
  });
}

/// A crisp 90° square right-angle corner marker at vertex (vx, vy).
class SpecAngRightAngle {
  final double vx;
  final double vy;
  final double angle1Rad;
  final double angle2Rad;
  final double sizeWorld;
  final int stepIndex;
  final List<int> activeOnSteps;

  const SpecAngRightAngle({
    required this.vx,
    required this.vy,
    required this.angle1Rad,
    required this.angle2Rad,
    this.sizeWorld = 0.40,
    required this.stepIndex,
    this.activeOnSteps = const [],
  });
}

/// Optional soft translucent triangle fill for clean visual depth.
class SpecAngFilledRegion {
  final List<({double x, double y})> vertices;
  final int stepIndex;
  final SpecAngLayerRole role;
  final List<int> activeOnSteps;

  const SpecAngFilledRegion({
    required this.vertices,
    required this.stepIndex,
    this.role = SpecAngLayerRole.adjacentSide,
    this.activeOnSteps = const [],
  });
}

/// Encapsulates the complete interactive Euclidean special-angles board scene.
class SpecAngCanvasData {
  final int totalSteps;
  final List<SpecAngFilledRegion> fills;
  final List<SpecAngPoint> points;
  final List<SpecAngLine> lines;
  final List<SpecAngArc> arcs;
  final List<SpecAngRightAngle> rightAngles;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const SpecAngCanvasData({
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

/// Pre-configured SS1 & WAEC Special Angles preset for instant 1-tap loading.
///
/// [specMode] mapping:
/// - `0`: Special-Angle Derivation Studio (All 6 Ratios & Table 15.4)
///        `variant 0`: 45° Isosceles Right Triangle (1 : 1 : √2)
///        `variant 1`: 30° & 60° Split Equilateral Triangle (1 : √3 : 2)
///        `variant 2`: 0° & 90° Limiting Triangles (1 : 1 : 0 & Undefined ∞)
/// - `1`: Exact Surd Special-Angle Expression Evaluator (Example 13a & Ex. 15.3 #2a–e)
///        `variant 0`: Curated / Custom Expression in [p1] (exact Q(√2, √3) rationalisation!)
/// - `2`: Single Special-Angle Right Triangle Solver — "Without Tables!" (Ex. 11 & Ex. 15.4 #1a, #1b, #2a)
///        `specialAngle`: 30, 45, or 60; `variant`: 0=OPP known, 1=ADJ known, 2=HYP known;
///        `p1`: known side (supports integers, decimals, AND surds like `√5` or `2√3`!)
/// - `3`: Composite Special-Angle Triangle Chains — "Without Tables!" (Ex. 15.4 #1c, #1d, #2b, #2c, #2d)
///        `variant 0`: Altitude Inside Right-Apex Δ (Ex. 15.4 #1c: 60°, base part 3 -> x=3√3, y=9)
///        `variant 1`: Nested 30°/60° Triangles (Ex. 15.4 #1d: outer hyp 8 -> x=4, y=8√3/3)
///        `variant 2`: Joined 60° Right-Parallelogram Pair (Ex. 15.4 #2b: base 6 -> x=6√3, y=12)
///        `variant 3`: Double-Right Kite 45° & 60° (Ex. 15.4 #2c: leg 3 -> x=3√2)
///        `variant 4`: Right-Quadrilateral 30° & 45° Chain (Ex. 15.4 #2d: hyp 6 -> x=3, y=3√2/2)
/// - `4`: Interactive Table 15.5 Quiz & Missing-Cell Derivation Checker (Ex. 15.3 #1)
///        `specialAngle`: 30, 45, 60, or 90; `variant`: 0=sin, 1=cos, 2=tan
class SpecAngPreset {
  final String chipLabel;
  final int specMode;
  final int variant;
  final int specialAngle; // 30, 45, 60, or 90
  final String p1;
  final String unit;

  const SpecAngPreset({
    required this.chipLabel,
    required this.specMode,
    this.variant = 0,
    this.specialAngle = 45,
    this.p1 = '',
    this.unit = 'cm',
  });
}

/// Complete evaluated Special Angles result with optional Table 15.4 summary rows.
class SpecAngResult {
  final int specMode;
  final int variant;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final List<SpecAngTableRow> referenceTableRows;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<SpecAngStep> steps;
  final SpecAngCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const SpecAngResult({
    required this.specMode,
    this.variant = 0,
    this.ruleRecallTitle = '',
    this.ruleRecallBody = '',
    this.referenceTableRows = const [],
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory SpecAngResult.error({
    required int specMode,
    int variant = 0,
    required String message,
  }) {
    return SpecAngResult(
      specMode: specMode,
      variant: variant,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const SpecAngCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}