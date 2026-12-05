/// Data models for SS2 Chapter 4: Numerical Processes (2) — Approximation and
/// Errors, Subtopic 3: Degree of Accuracy & Chapter 4 Master Summary.
/// Covers Section 4.3, Worked Example 11, all 8 exercises in Exercise 4c
/// (circle area, sphere volume, right-triangle hypotenuse, four-figure table /
/// calculator expressions, stack/pile thickness bounds, room wall & floor
/// diagonals, and rounded speed/time estimation), plus the Chapter 4 Master
/// Summary (p. 47) with zero skipped steps.

/// Represents a single zero-skipped-step pedagogical card in the Degree of
/// Accuracy module. Every element in [mathLinesLaTeX] is rendered on its own
/// dedicated vertical line via `Math.tex` and included in full inside Section 3
/// (Exam-Ready Solution Protocol).
class DegreeOfAccuracyStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 / rule recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const DegreeOfAccuracyStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// Visual board rendering family for the Degree of Accuracy CustomPainter Canvas.
enum DegreeOfAccuracyVisualKind {
  accuracyPipelineBoard, // Modes 0 (circle/sphere), 1 (speed/time), 2 (scientific expr), 4 (Ch. 4 Summary): Input s.f. → Unrounded → Final s.f. vs. 1 s.f. Estimate
  rightTriangleDiagonalBoard, // Mode 0 (right triangle Fig. 4.2 & room wall/floor diagonals): Proportional right triangle with sides & hypotenuse
  stackPileBoundsBoard, // Mode 3 (Ex. 4c Q6 cardboard stack & quotient bounds): Lower-bound vs. upper-bound stack height & max/min count
}

/// Complete scene specification for the Pan & Zoom CustomPainter Board.
class DegreeOfAccuracyCanvasData {
  final int totalSteps;
  final DegreeOfAccuracyVisualKind visualKind;

  // Accuracy Pipeline fields
  final String input1Summary; // e.g. "r = 3.5 cm (2 s.f.)"
  final String input2Summary; // e.g. "π = 3.14 (3 s.f.)"
  final String limitingSfBadge; // e.g. "Limiting Accuracy = min(2, 3) = 2 s.f."
  final String unroundedValuePlain; // e.g. "38.465 cm²"
  final String finalRoundedPlain; // e.g. "38 cm² (to 2 s.f.)"
  final String roughEstimatePlain; // e.g. "Rough (1 s.f.): 48 cm²"

  // Right-Triangle / Room Diagonal fields
  final double sideA;
  final double sideB;
  final String sideALabel; // e.g. "AB = 45 cm (2 s.f.)"
  final String sideBLabel; // e.g. "BC = 124 cm (3 s.f.)"
  final String hypotenuseLabel; // e.g. "AC = 131.91... → 130 cm (2 s.f.)"
  final String triangleTitle;

  // Stack / Pile Bounds fields (Ex. 4c Q6)
  final String unitThicknessRangePlain; // e.g. "0.75 mm ≤ t < 0.85 mm"
  final String minHeightLabel; // e.g. "Min Height (328 × 0.75) = 246 mm"
  final String maxHeightLabel; // e.g. "Max Height (328 × 0.85) = 278.8 mm"
  final String maxCountLabel; // e.g. "Max Sheets (500 ÷ 0.75) = 666"
  final String minCountLabel; // e.g. "Min Sheets (500 ÷ 0.85) = 589"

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

  const DegreeOfAccuracyCanvasData({
    this.totalSteps = 1,
    this.visualKind = DegreeOfAccuracyVisualKind.accuracyPipelineBoard,
    this.input1Summary = '',
    this.input2Summary = '',
    this.limitingSfBadge = '',
    this.unroundedValuePlain = '',
    this.finalRoundedPlain = '',
    this.roughEstimatePlain = '',
    this.sideA = 3.0,
    this.sideB = 4.0,
    this.sideALabel = '',
    this.sideBLabel = '',
    this.hypotenuseLabel = '',
    this.triangleTitle = '',
    this.unitThicknessRangePlain = '',
    this.minHeightLabel = '',
    this.maxHeightLabel = '',
    this.maxCountLabel = '',
    this.minCountLabel = '',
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

/// Pre-configured SS2 & WAEC preset for Section 4.3: Degree of Accuracy.
///
/// [toolMode] mapping:
/// - `0`: Geometry & Mensuration Accuracy
///   * `subOption = 0`: Circle Area `π r²` (`p1 = r`, `p2 = π e.g. 3.14 or 3.142`, `unit = cm`) — Example 11
///   * `subOption = 1`: Sphere Volume `(4/3) π r³` (`p1 = r`, `p2 = π`, `unit = cm`) — Ex. 4c Q2
///   * `subOption = 2`: Right-Triangle Hypotenuse `√(a² + b²)` (`p1 = side a`, `p2 = side b`, `unit = cm or m`) — Ex. 4c Q3
///   * `subOption = 3`: Room Wall & Floor Diagonals (`p1 = Length L`, `p2 = Width W`, `p3 = Height H`, `unit = m`) — Ex. 4c Q7
/// - `1`: Speed, Time & Quotient Bounds
///   * `subOption = 0`: Car Journey `d` km in `h : m : s` rounded to nearest `¼` hour (`p1 = d`, `p2 = h`, `p3 = min`, `p4 = sec`) — Ex. 4c Q1
///   * `subOption = 1`: Rounded Distance & Time Speed Bounds (`p1 = distance`, `p2 = distUnit u_D`, `p3 = time`, `p4 = timeUnit u_T`) — Ex. 4c Q8
/// - `2`: Scientific Expression Evaluator (Calculator / Tables + Appropriate s.f.) — Ex. 4c Q4 & Q5
///   * `exprType`: 0=`π√a`, 1=`2π × a`, 2=`a³`, 3=`π / a`, 4=`1 / √a`, 5=`√a / b`, 6=`a / √b`
/// - `3`: Stack / Pile Thickness Bounds Propagation — Ex. 4c Q6
///   * `p1 = sheet thickness (mm)`, `p2 = rounding unit u (mm, e.g. 0.1)`, `p3 = number of sheets N`, `p4 = target pile height (cm)`
/// - `4`: Chapter 4 Master Summary Reference (All 6 Rules, p. 47)
class DegreeOfAccuracyPreset {
  final String chipLabel;
  final int toolMode;
  final int subOption;
  final int exprType;
  final String p1;
  final String p2;
  final String p3;
  final String p4;
  final String unit;

  const DegreeOfAccuracyPreset({
    required this.chipLabel,
    required this.toolMode,
    this.subOption = 0,
    this.exprType = 0,
    this.p1 = '',
    this.p2 = '',
    this.p3 = '',
    this.p4 = '',
    this.unit = 'cm',
  });
}

/// Complete evaluated result for Degree of Accuracy.
class DegreeOfAccuracyResult {
  final int toolMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final List<String> givenSummaryItems;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<DegreeOfAccuracyStep> steps;
  final DegreeOfAccuracyCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const DegreeOfAccuracyResult({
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

  factory DegreeOfAccuracyResult.error({
    required int toolMode,
    required String message,
  }) {
    return DegreeOfAccuracyResult(
      toolMode: toolMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const DegreeOfAccuracyCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}