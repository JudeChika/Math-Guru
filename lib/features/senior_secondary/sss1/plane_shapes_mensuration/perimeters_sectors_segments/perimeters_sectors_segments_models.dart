/// Represents a single zero-skipped-step pedagogical card in the SS1
/// Plane Shapes: Mensuration — Perimeters of Sectors and Segments solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class SectorSegmentPerimStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 formula/theorem recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const SectorSegmentPerimStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// Visual mode category for the 1:1 Euclidean Sector & Segment Board.
enum SectorSegmentVisualKind {
  sector, // Solid radii OP & OQ + solid curved arc PQ (no chord)
  chord, // Solid radii OP & OQ + solid chord PQ + perpendicular bisector OR ⊥ PQ
  segment, // Dashed radii OP & OQ + solid chord PQ + solid curved arc PQ + shaded segment
  comparator, // Both sector & segment highlighted simultaneously to compare 2r + l vs c + l
}

/// Complete scene specification for the 1:1 Euclidean Sector & Segment Board.
class SectorSegmentPerimCanvasData {
  final int totalSteps;
  final SectorSegmentVisualKind visualKind;
  final double radiusVal;
  final double centralAngleDeg; // Subtended angle α (0 < α < 360)
  final bool isMajor; // True when solving for Major Sector / Major Segment
  final double arcVal;
  final double chordVal;
  final double perpDistVal; // Distance OR from centre O to chord PQ
  final double sectorPerimVal;
  final double segmentPerimVal;
  final String unit;

  /// Step indices when specific elements glow deep orange during playback.
  final List<int> radiiHighlightSteps;
  final List<int> arcHighlightSteps;
  final List<int> chordHighlightSteps;
  final List<int> bisectorHighlightSteps;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const SectorSegmentPerimCanvasData({
    this.totalSteps = 1,
    this.visualKind = SectorSegmentVisualKind.sector,
    this.radiusVal = 7.0,
    this.centralAngleDeg = 90.0,
    this.isMajor = false,
    this.arcVal = 11.0,
    this.chordVal = 9.9,
    this.perpDistVal = 4.95,
    this.sectorPerimVal = 25.0,
    this.segmentPerimVal = 20.9,
    this.unit = 'cm',
    this.radiiHighlightSteps = const [],
    this.arcHighlightSteps = const [],
    this.chordHighlightSteps = const [],
    this.bisectorHighlightSteps = const [],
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

/// Pre-configured SS1 & WAEC Sector/Segment Perimeter preset for 1-tap loading.
///
/// [perimMode] mapping:
/// - `0`: Perimeter of a Sector (`variant`: 0=Minor Sector, 1=Major Sector)
/// - `1`: Reverse Sector Perimeter (`variant`: 0=Find r given P & θ, 1=Find θ given P & r)
/// - `2`: Chord Length & Distance-From-Centre Studio
///        (`variant`: 0=Forward from r & α, 1=Reverse from r & Chord c, 2=Reverse from r & Dist d)
/// - `3`: Perimeter of a Segment (`variant`: 0=Minor Segment, 1=Major Segment)
/// - `4`: Sector vs. Segment Side-by-Side Comparator (`2r + l` vs `c + l`)
class SectorSegmentPerimPreset {
  final String chipLabel;
  final int perimMode;
  final int variant;
  final bool useDiameter;
  final int piMode; // 0 = 22/7, 1 = 3.142, 2 = Exact π
  final String unit;
  final String p1;
  final String p2;

  const SectorSegmentPerimPreset({
    required this.chipLabel,
    required this.perimMode,
    this.variant = 0,
    this.useDiameter = false,
    this.piMode = 0,
    this.unit = 'cm',
    this.p1 = '',
    this.p2 = '',
  });
}

/// Complete evaluated Sector & Segment Perimeter result.
class SectorSegmentPerimResult {
  final int perimMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<SectorSegmentPerimStep> steps;
  final SectorSegmentPerimCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const SectorSegmentPerimResult({
    required this.perimMode,
    this.ruleRecallTitle = '',
    this.ruleRecallBody = '',
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory SectorSegmentPerimResult.error({
    required int perimMode,
    required String message,
  }) {
    return SectorSegmentPerimResult(
      perimMode: perimMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const SectorSegmentPerimCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}