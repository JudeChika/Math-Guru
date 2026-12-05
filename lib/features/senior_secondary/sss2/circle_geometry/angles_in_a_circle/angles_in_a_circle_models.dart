/// Data models for SS2 Chapter 2: Circle Geometry 1 — Subtopic 2: Angles in a Circle.
/// Covers Theorems 11, 12, and 13, Worked Examples 3 & 4, Exercises 2b & 2c,
/// and algebraic angle-in-circle equations with zero skipped steps.

/// Represents a single zero-skipped-step pedagogical card in the Angles in a
/// Circle module. Every element in [mathLinesLaTeX] is rendered on its own
/// dedicated vertical line via `Math.tex` and included in full inside the
/// Exam-Ready Solution Protocol.
class AnglesInCircleStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 / theorem / rule recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const AnglesInCircleStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// Visual board rendering family for the Angles in a Circle CustomPainter Canvas.
enum AnglesInCircleVisualKind {
  centreAndCircumferenceBoard, // Mode 0 & Thm 11 Proof: Centre O, arc AB, circumference P (and reflex/minor arc Q)
  isoscelesRadiiTriangleBoard, // Mode 1: Isosceles △OAB (|OA|=|OB|=r) + circumference angle P or dual △MNO/△LNO
  sameSegmentBowTieBoard, // Mode 2 & Thm 12 Proof: Angles in the same segment A^PB = A^QB & intersecting chords
  semicircleRightAngleBoard, // Mode 3 & Thm 13 Proof: Diameter PQ/AB through O, 90° angle in semicircle, same-segment N
}

/// Complete scene specification for the Pan & Zoom CustomPainter Board.
class AnglesInCircleCanvasData {
  final int totalSteps;
  final AnglesInCircleVisualKind visualKind;

  // Primary angle values (in degrees) for proportional arc drawing
  final double centralAngleDeg; // Acute/obtuse central angle AÔB
  final double reflexCentralAngleDeg; // Reflex AÔB = 360° - AÔB
  final double circumferenceAngleDeg; // Major-arc circumference angle A^PB
  final double minorCircumferenceAngleDeg; // Minor-arc circumference angle A^QB
  final double baseAngleDeg; // Base angle of isosceles △OAB
  final double secondSegmentAngleDeg; // Second angle in bow-tie configuration

  // Vertex labels (match textbook lettering such as W, X, Y, Z or P, Q, M, N)
  final String leftVertexLabel;
  final String rightVertexLabel;
  final String topVertexLabel;
  final String bottomVertexLabel;
  final String auxVertexLabel;

  // Formatted angle labels displayed inside the CustomPainter
  final String centralAngleLabel;
  final String reflexAngleLabel;
  final String topAngleLabel;
  final String bottomAngleLabel;
  final String leftAngleLabel;
  final String rightAngleLabel;

  // Visual toggles
  final bool showReflexArc;
  final bool showBottomVertex;
  final bool showRadiiTicks;
  final bool showSemicircleRightAngle;
  final bool showSameSegmentSecondVertex;
  final bool showDualRadiiTriangles;

  /// Step indices when specific layers glow deep orange during playback.
  final List<int> centralAngleHighlightSteps;
  final List<int> circAngleHighlightSteps;
  final List<int> radiiHighlightSteps;
  final List<int> sameSegmentHighlightSteps;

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

  const AnglesInCircleCanvasData({
    this.totalSteps = 1,
    this.visualKind = AnglesInCircleVisualKind.centreAndCircumferenceBoard,
    this.centralAngleDeg = 66.0,
    this.reflexCentralAngleDeg = 294.0,
    this.circumferenceAngleDeg = 33.0,
    this.minorCircumferenceAngleDeg = 147.0,
    this.baseAngleDeg = 57.0,
    this.secondSegmentAngleDeg = 32.0,
    this.leftVertexLabel = 'A',
    this.rightVertexLabel = 'B',
    this.topVertexLabel = 'P',
    this.bottomVertexLabel = 'Q',
    this.auxVertexLabel = 'N',
    this.centralAngleLabel = '',
    this.reflexAngleLabel = '',
    this.topAngleLabel = '',
    this.bottomAngleLabel = '',
    this.leftAngleLabel = '',
    this.rightAngleLabel = '',
    this.showReflexArc = false,
    this.showBottomVertex = false,
    this.showRadiiTicks = false,
    this.showSemicircleRightAngle = false,
    this.showSameSegmentSecondVertex = false,
    this.showDualRadiiTriangles = false,
    this.centralAngleHighlightSteps = const [],
    this.circAngleHighlightSteps = const [],
    this.radiiHighlightSteps = const [],
    this.sameSegmentHighlightSteps = const [],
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

/// Pre-configured SS2 & WAEC preset for Angles in a Circle.
///
/// [toolMode] mapping:
/// - `0`: Centre & Circumference Angle (Theorem 11 — `subOption`: 0 = given circ, 1 = given central, 2 = given reflex)
/// - `1`: Isosceles Radii △OAB + Circle Angles (`subOption`: 0 = given base angle, 1 = given central, 2 = given circ, 3 = dual radii △MNO & △LNO)
/// - `2`: Angles in the Same Segment (Theorem 12 — `subOption`: 0 = direct same-segment + centre, 1 = bow-tie intersecting chords)
/// - `3`: Angle in a Semicircle (Theorem 13 — `subOption`: 0 = Example 4 angle deduction, 1 = diameter & chords Pythagoras)
/// - `4`: Algebraic Circle Angle Equations (`subOption`: 0 = central = 2 × circ, 1 = angles in same segment equal)
/// - `5`: Formal Textbook Theorem Proofs (`subOption`: 0 = Theorem 11, 1 = Theorem 12, 2 = Theorem 13)
class AnglesInCirclePreset {
  final String chipLabel;
  final int toolMode;
  final int subOption;
  final String p1;
  final String p2;
  final String p3;

  const AnglesInCirclePreset({
    required this.chipLabel,
    required this.toolMode,
    this.subOption = 0,
    this.p1 = '',
    this.p2 = '',
    this.p3 = '',
  });
}

/// Complete evaluated result for Angles in a Circle.
class AnglesInCircleResult {
  final int toolMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final List<String> givenSummaryItems;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<AnglesInCircleStep> steps;
  final AnglesInCircleCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const AnglesInCircleResult({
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

  factory AnglesInCircleResult.error({
    required int toolMode,
    required String message,
  }) {
    return AnglesInCircleResult(
      toolMode: toolMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const AnglesInCircleCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}