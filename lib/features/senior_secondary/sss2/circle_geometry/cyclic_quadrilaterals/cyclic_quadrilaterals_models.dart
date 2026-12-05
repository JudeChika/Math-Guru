/// Data models for SS2 Chapter 2: Circle Geometry 1 — Subtopic 3: Cyclic Quadrilaterals.
/// Covers Theorem 14 (Opposite Angles Supplementary), Exterior Angle Corollary,
/// Worked Examples 5 & 6, Exercise 2d problem families, algebraic equations,
/// and the Chapter 2 Summary Reference (Theorems 10–14) with zero skipped steps.

/// Represents a single zero-skipped-step pedagogical card in the Cyclic
/// Quadrilaterals module. Every element in [mathLinesLaTeX] is rendered on its
/// own dedicated vertical line via `Math.tex` and included in full inside the
/// Exam-Ready Solution Protocol.
class CyclicQuadStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 / theorem / rule recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const CyclicQuadStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// Visual board rendering family for the Cyclic Quadrilaterals CustomPainter Canvas.
enum CyclicQuadVisualKind {
  standardCyclicQuadBoard, // Mode 0 & Proofs: Cyclic quad ABCD with optional produced side DC -> X
  cyclicQuadWithCentreBoard, // Mode 1 & Thm 14 Proof: Cyclic quad + centre O (central angle BÔD / Example 6 kite PQOS)
  cyclicQuadSemicircleBoard, // Mode 2 (Examples 5 & Ex. 2d Q2): Cyclic quad with diameter through centre O (90° right angle)
  cyclicTrapeziumBoard, // Mode 3 (Ex. 2d Q5): Cyclic trapezium ABCD with parallel chords AB ∥ DC and diagonals AC, BD
}

/// Complete scene specification for the Pan & Zoom CustomPainter Board.
class CyclicQuadCanvasData {
  final int totalSteps;
  final CyclicQuadVisualKind visualKind;

  // Vertex labels (4 cyclic vertices + optional exterior point & centre O)
  final String v1Label; // Top-left (e.g. A or Q)
  final String v2Label; // Top-right (e.g. B or P)
  final String v3Label; // Bottom-right (e.g. C or S)
  final String v4Label; // Bottom-left (e.g. D or R)
  final String extPointLabel; // Exterior produced point (e.g. X or E)
  final String fifthPointLabel; // Optional 5th vertex on circle (e.g. E in Example 5)

  // Vertex & central angle labels displayed inside the CustomPainter
  final String v1AngleLabel;
  final String v2AngleLabel;
  final String v3AngleLabel;
  final String v4AngleLabel;
  final String extAngleLabel;
  final String centralAngleLabel;
  final String reflexAngleLabel;

  // Visual feature toggles
  final bool showProducedSide;
  final bool showExteriorTriangle;
  final bool showCentreRadii;
  final bool showReflexArc;
  final bool showDiameterLine;
  final bool showSemicircleRightAngle;
  final bool showParallelArrows;
  final bool showDiagonals;

  /// Step indices when specific layers glow deep orange during playback.
  final List<int> oppAnglesHighlightSteps;
  final List<int> extAngleHighlightSteps;
  final List<int> centreOrDiameterHighlightSteps;
  final List<int> triangleHighlightSteps;

  // Top & Bottom LaTeX banners and 3 summary cards inside the visualizer board
  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const CyclicQuadCanvasData({
    this.totalSteps = 1,
    this.visualKind = CyclicQuadVisualKind.standardCyclicQuadBoard,
    this.v1Label = 'A',
    this.v2Label = 'B',
    this.v3Label = 'C',
    this.v4Label = 'D',
    this.extPointLabel = 'X',
    this.fifthPointLabel = 'E',
    this.v1AngleLabel = '',
    this.v2AngleLabel = '',
    this.v3AngleLabel = '',
    this.v4AngleLabel = '',
    this.extAngleLabel = '',
    this.centralAngleLabel = '',
    this.reflexAngleLabel = '',
    this.showProducedSide = false,
    this.showExteriorTriangle = false,
    this.showCentreRadii = false,
    this.showReflexArc = false,
    this.showDiameterLine = false,
    this.showSemicircleRightAngle = false,
    this.showParallelArrows = false,
    this.showDiagonals = false,
    this.oppAnglesHighlightSteps = const [],
    this.extAngleHighlightSteps = const [],
    this.centreOrDiameterHighlightSteps = const [],
    this.triangleHighlightSteps = const [],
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

/// Pre-configured SS2 & WAEC preset for Cyclic Quadrilaterals.
///
/// [toolMode] mapping:
/// - `0`: Opposite & Exterior Angles (`subOption`: 0 = given interior ∠A, 1 = produced side + exterior △ADE, 2 = two adjacent angles + exterior triangle)
/// - `1`: Cyclic Quad + Centre O (`subOption`: 0 = given central angle BÔD, 1 = Worked Example 6: exterior X^PS & radius angle P^SO -> P^QO)
/// - `2`: Cyclic Quad + Diameter / Semicircle (`subOption`: 0 = Worked Example 5: diameter CE & A^BC -> A^CE, 1 = Ex. 2d Q2: diameter AB & A^BD -> B^CD)
/// - `3`: Cyclic Trapezium with Parallel Sides AB ∥ DC (Ex. 2d Q5: given A^CD & D^BC)
/// - `4`: Algebraic Cyclic Quad Equations (`subOption`: 0 = opposite angles sum to 180°, 1 = exterior angle = interior opposite angle)
/// - `5`: Formal Proofs & Chapter 2 Summary (`subOption`: 0 = Theorem 14 Proof, 1 = Exterior Angle Proof, 2 = Chapter 2 Summary of All 5 Theorems)
class CyclicQuadPreset {
  final String chipLabel;
  final int toolMode;
  final int subOption;
  final String p1;
  final String p2;
  final String p3;

  const CyclicQuadPreset({
    required this.chipLabel,
    required this.toolMode,
    this.subOption = 0,
    this.p1 = '',
    this.p2 = '',
    this.p3 = '',
  });
}

/// Complete evaluated result for Cyclic Quadrilaterals.
class CyclicQuadResult {
  final int toolMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final List<String> givenSummaryItems;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<CyclicQuadStep> steps;
  final CyclicQuadCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const CyclicQuadResult({
    required this.toolMode,
    this.ruleRecallTitle = '',
    this.ruleRecallBody = '',
    this.givenSummaryItems = const [],
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory CyclicQuadResult.error({
    required int toolMode,
    required String message,
  }) {
    return CyclicQuadResult(
      toolMode: toolMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const CyclicQuadCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}