/// Data models for SS2 Chapter 2: Circle Geometry 1 — Subtopic 1: Chords and Arcs.
/// Structured to align with Math Guru's standard 4-section result protocol,
/// playback-controlled CustomPainter board, and kid-friendly MathInputKit.

/// Represents a single zero-skipped-step pedagogical card in the Chords & Arcs
/// module. Every element in [mathLinesLaTeX] is rendered on its own dedicated
/// vertical line via `Math.tex`.
class ChordsAndArcsStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 / theorem / rule recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const ChordsAndArcsStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// Visual board rendering family for the Chords & Arcs CustomPainter Canvas.
enum ChordsAndArcsVisualKind {
  partsOfCircleBoard, // Concept 2.1: Major/minor arcs & segments + angles in same segment
  singleChordRightTriangleBoard, // Mode 0 & Proofs: Circle O, chord AB, midpoint M, radius OA, OM ⊥ AB
  parallelChordsBoard, // Mode 1: Two parallel chords AB & CD (opposite sides or same side of O)
  twoSeparateChordsBoard, // Mode 2: Compare distances |OM| and |ON| of two chords from O
  inscribedTriangleBoard, // Modes 3 & 4: Inscribed isosceles or equilateral triangle ABC
}

/// Complete scene specification for the Pan & Zoom CustomPainter Board.
class ChordsAndArcsCanvasData {
  final int totalSteps;
  final ChordsAndArcsVisualKind visualKind;

  // Proportional circle & chord geometry values
  final double radius;
  final double chord1Length;
  final double chord1Distance;
  final String chord1StartLabel;
  final String chord1EndLabel;
  final String chord1MidLabel;
  final String radiusLabel;
  final String chord1Label;
  final String distance1Label;
  final String halfChord1Label;
  final bool showRightAngle1;
  final bool showEqualTicks1;
  final bool showSecondRadius;

  // Optional second chord (parallel chords or two-chord comparison)
  final double? chord2Length;
  final double? chord2Distance;
  final bool chord2OppositeSide;
  final String chord2StartLabel;
  final String chord2EndLabel;
  final String chord2MidLabel;
  final String chord2Label;
  final String distance2Label;

  // Optional inscribed triangle labels
  final String apexLabel;
  final String sideLabel;
  final String baseLabel;
  final String heightLabel;

  // Concept 2.1 flags
  final bool shadeSegments;
  final bool showSameSegmentAngles;

  /// Step indices when specific layers glow deep orange during playback.
  final List<int> chordHighlightSteps;
  final List<int> perpHighlightSteps;
  final List<int> radiiHighlightSteps;
  final List<int> secondChordHighlightSteps;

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

  const ChordsAndArcsCanvasData({
    this.totalSteps = 1,
    this.visualKind = ChordsAndArcsVisualKind.singleChordRightTriangleBoard,
    this.radius = 10.0,
    this.chord1Length = 12.0,
    this.chord1Distance = 8.0,
    this.chord1StartLabel = 'A',
    this.chord1EndLabel = 'B',
    this.chord1MidLabel = 'M',
    this.radiusLabel = 'r',
    this.chord1Label = '',
    this.distance1Label = '',
    this.halfChord1Label = '',
    this.showRightAngle1 = true,
    this.showEqualTicks1 = true,
    this.showSecondRadius = true,
    this.chord2Length,
    this.chord2Distance,
    this.chord2OppositeSide = true,
    this.chord2StartLabel = 'C',
    this.chord2EndLabel = 'D',
    this.chord2MidLabel = 'N',
    this.chord2Label = '',
    this.distance2Label = '',
    this.apexLabel = 'B',
    this.sideLabel = '',
    this.baseLabel = '',
    this.heightLabel = '',
    this.shadeSegments = false,
    this.showSameSegmentAngles = false,
    this.chordHighlightSteps = const [],
    this.perpHighlightSteps = const [],
    this.radiiHighlightSteps = const [],
    this.secondChordHighlightSteps = const [],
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

/// Pre-configured SS2 & WAEC preset for Chords and Arcs.
///
/// [toolMode] mapping:
/// - `0`: Single Chord, Radius & Distance (`subOption`: 0 = find |OM|, 1 = find |AB|, 2 = find r)
/// - `1`: Two Parallel Chords (`subOption`: 0 = opposite sides, 1 = same side, 2 = both cases)
/// - `2`: Compare Two Chords in One Circle (`p1 = r`, `p2 = |AB|`, `p3 = |CD|`)
/// - `3`: Inscribed Isosceles Triangle △ABC (`p1 = equal side |AB|=|BC|`, `p2 = base |AC|`)
/// - `4`: Inscribed Equilateral Triangle (`p1 = side length s`)
/// - `5`: Formula & Theorem Proofs (`subOption`: 0 = |AB| in r & a, 1 = |OM| in r & c, 2 = Theorem 10 Proof, 3 = Converse Rule 1 Proof, 4 = Converse Rule 2, 5 = Concept 2.1)
class ChordsAndArcsPreset {
  final String chipLabel;
  final int toolMode;
  final int subOption;
  final int roundingOption; // 0 = Exact + 2 d.p., 1 = 1 d.p., 2 = 1 s.f., 3 = Nearest whole
  final bool useDiameter;
  final String p1;
  final String p2;
  final String p3;

  const ChordsAndArcsPreset({
    required this.chipLabel,
    required this.toolMode,
    this.subOption = 0,
    this.roundingOption = 0,
    this.useDiameter = false,
    this.p1 = '',
    this.p2 = '',
    this.p3 = '',
  });
}

/// Complete evaluated result for Chords and Arcs.
class ChordsAndArcsResult {
  final int toolMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final List<String> givenSummaryItems;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<ChordsAndArcsStep> steps;
  final ChordsAndArcsCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const ChordsAndArcsResult({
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

  factory ChordsAndArcsResult.error({
    required int toolMode,
    required String message,
  }) {
    return ChordsAndArcsResult(
      toolMode: toolMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const ChordsAndArcsCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}