/// Data models for SS2 Chapter 5: Trigonometry (1) — The Sine Rule,
/// Subtopic 2: The Sine Rule.
/// Covers Section 5.2, the Formal Proof (Figs. 5.10a & 5.10b), Worked Examples
/// 3–5 (Figs. 5.11–5.13), and all 12 exercises in Exercise 5b (AAS/ASA, SSA
/// single solution, SSA Ambiguous Case with two valid triangles, degrees &
/// minutes input/output, and WAEC problems) with zero skipped steps.

/// Represents a single zero-skipped-step pedagogical card in The Sine Rule
/// module. Every element in [mathLinesLaTeX] is rendered on its own dedicated
/// vertical line via `Math.tex` and included in full inside Section 3
/// (Exam-Ready Solution Protocol).
class SineRuleStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 / rule recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const SineRuleStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// Visual board rendering family for The Sine Rule CustomPainter Canvas.
enum SineRuleVisualKind {
  proportionalTriangleBoard, // Modes 0, 1, 2 & 4: True-to-scale Euclidean △ABC / △PQR / △XYZ with color-coded opposite side/angle pairs
  sineRuleProofBoard, // Mode 3: Side-by-side Acute (Fig. 5.10a) & Obtuse (Fig. 5.10b) altitude h proof diagrams
}

/// Complete scene specification for the Pan & Zoom CustomPainter Board.
class SineRuleCanvasData {
  final int totalSteps;
  final SineRuleVisualKind visualKind;

  // Vertex lettering (supports ABC, PQR, XYZ!)
  final String v1Label; // e.g. "A"
  final String v2Label; // e.g. "B"
  final String v3Label; // e.g. "C"

  // True solved triangle geometry (sides opposite v1, v2, v3 and interior angles in degrees)
  final double side1; // opposite v1 (a)
  final double side2; // opposite v2 (b)
  final double side3; // opposite v3 (c)
  final double angle1Deg; // at v1 (A)
  final double angle2Deg; // at v2 (B)
  final double angle3Deg; // at v3 (C)

  // Formatted side & angle labels displayed on the triangle
  final String side1Text; // e.g. "a = 6.73 cm"
  final String side2Text; // e.g. "b = 4.94 cm"
  final String side3Text; // e.g. "c = 7.78 cm"
  final String angle1Text; // e.g. "59°"
  final String angle2Text; // e.g. "39°"
  final String angle3Text; // e.g. "82°"
  final String unitLabel;
  final String diagramSubtitle;

  // Optional Ambiguous Case notice badge
  final bool isAmbiguousTwoTriangles;
  final String secondTriangleNote;

  /// Step indices when specific layers glow deep orange during playback.
  final List<int> stage1HighlightSteps;
  final List<int> stage2HighlightSteps;
  final List<int> stage3HighlightSteps;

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

  const SineRuleCanvasData({
    this.totalSteps = 1,
    this.visualKind = SineRuleVisualKind.proportionalTriangleBoard,
    this.v1Label = 'A',
    this.v2Label = 'B',
    this.v3Label = 'C',
    this.side1 = 6.73,
    this.side2 = 4.94,
    this.side3 = 7.78,
    this.angle1Deg = 59.0,
    this.angle2Deg = 39.0,
    this.angle3Deg = 82.0,
    this.side1Text = '',
    this.side2Text = '',
    this.side3Text = '',
    this.angle1Text = '',
    this.angle2Text = '',
    this.angle3Text = '',
    this.unitLabel = 'cm',
    this.diagramSubtitle = '',
    this.isAmbiguousTwoTriangles = false,
    this.secondTriangleNote = '',
    this.stage1HighlightSteps = const [],
    this.stage2HighlightSteps = const [],
    this.stage3HighlightSteps = const [],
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

/// Pre-configured SS2 & WAEC preset for Section 5.2: The Sine Rule.
///
/// [toolMode] mapping:
/// - `0`: Two Angles & Any Side (AAS / ASA — Solve Completely!)
///   * `subOption = 0`: Given Angles B, C and Included Side a (Example 3, Ex. 5b Q3, Q8)
///   * `subOption = 1`: Given Angles A, B and Opposite Side b or a (Ex. 5b Q1, Q2, Q7)
///   * `p1 = First Angle`, `p2 = Second Angle`, `p3 = Given Side`
/// - `1`: Two Sides & Opposite Angle (SSA — Single Solution & Ambiguous Case!)
///   * `p1 = Known Angle (e.g. C or B)`, `p2 = Opposite Side (c or b)`, `p3 = Other Known Side (a)`
///   * Handles Examples 4 & 5, Ex. 5b Q4–Q6, Q9–Q12, and true 2-triangle Ambiguous Cases!
/// - `2`: Quick Single-Ratio Solver (`subOption = 0` Find Side x from `x/sin(X) = k/sin(K)`; `subOption = 1` Find Angle X from `sin(X)/x = sin(K)/k`)
/// - `3`: Formal Proof of the Sine Rule (Page 51, Figs. 5.10a & 5.10b — Acute & Obtuse Triangles)
/// - `4`: When to Use the Sine Rule Decision Guide (AAS/ASA vs. SSA vs. Cosine Rule)
class SineRulePreset {
  final String chipLabel;
  final int toolMode;
  final int subOption;
  final String triangleLetters; // "ABC", "PQR", or "XYZ"
  final String p1;
  final String p2;
  final String p3;
  final String unit;

  const SineRulePreset({
    required this.chipLabel,
    required this.toolMode,
    this.subOption = 0,
    this.triangleLetters = 'ABC',
    this.p1 = '',
    this.p2 = '',
    this.p3 = '',
    this.unit = 'cm',
  });
}

/// Complete evaluated result for The Sine Rule.
class SineRuleResult {
  final int toolMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final List<String> givenSummaryItems;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<SineRuleStep> steps;
  final SineRuleCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const SineRuleResult({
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

  factory SineRuleResult.error({
    required int toolMode,
    required String message,
  }) {
    return SineRuleResult(
      toolMode: toolMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const SineRuleCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}