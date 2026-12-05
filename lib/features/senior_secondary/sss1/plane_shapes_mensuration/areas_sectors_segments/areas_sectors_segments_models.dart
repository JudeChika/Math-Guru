/// Represents a single zero-skipped-step pedagogical card in the SS1
/// Plane Shapes: Mensuration — Areas of Sectors and Segments solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class SectorSegmentAreaStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 formula/theorem recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const SectorSegmentAreaStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// Visual mode category for the 1:1 Euclidean Sector & Segment Area Board.
enum SectorSegmentAreaVisualKind {
  sector, // Minor or Major sector wedge shaded
  minorSegment, // Sector wedge + △POQ subtraction -> shaded minor segment crescent
  majorSegment, // Major sector + △POQ addition -> shaded major segment
  pieChart, // Multi-sector pie chart showing known & equal unknown x% sectors
  annularSector, // Concentric circles (R and r) with shaded sector band
}

/// Complete scene specification for the 1:1 Euclidean Area Board.
class SectorSegmentAreaCanvasData {
  final int totalSteps;
  final SectorSegmentAreaVisualKind visualKind;
  final double outerRadiusVal;
  final double innerRadiusVal; // Used in annularSector mode
  final double centralAngleDeg; // Primary angle θ (0 < θ < 360)
  final bool isMajor;

  final double sectorAreaVal;
  final double triangleAreaVal;
  final double segmentAreaVal;
  final double circleAreaVal;
  final String unit;

  /// Pie-chart breakdown (used when visualKind == pieChart).
  final List<({String label, double angleDeg, bool isTarget})> pieSlices;

  /// Step indices when specific layers glow deep orange during playback.
  final List<int> sectorHighlightSteps;
  final List<int> triangleHighlightSteps;
  final List<int> segmentHighlightSteps;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const SectorSegmentAreaCanvasData({
    this.totalSteps = 1,
    this.visualKind = SectorSegmentAreaVisualKind.sector,
    this.outerRadiusVal = 7.0,
    this.innerRadiusVal = 0.0,
    this.centralAngleDeg = 90.0,
    this.isMajor = false,
    this.sectorAreaVal = 38.5,
    this.triangleAreaVal = 24.5,
    this.segmentAreaVal = 14.0,
    this.circleAreaVal = 154.0,
    this.unit = 'cm',
    this.pieSlices = const [],
    this.sectorHighlightSteps = const [],
    this.triangleHighlightSteps = const [],
    this.segmentHighlightSteps = const [],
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

/// Pre-configured SS1 & WAEC Sector/Segment Area preset for 1-tap loading.
///
/// [areaMode] mapping:
/// - `0`: Area of a Sector
///        `variant`: 0=Minor Sector, 1=Major Sector,
///                   2=Reverse Find r (given Area & θ), 3=Reverse Find θ (given Area & r)
/// - `1`: Area of a Minor Segment (`Sector − △POQ`)
/// - `2`: Area of a Major Segment (`Dual-Method: Circle − Minor Seg` & `Major Sector + △POQ`)
/// - `3`: Proportional Circle-Area & Pie-Chart Sector Algebra
///        `variant`: 0=Given Circle Area & Angle θ (Ex. 17.4 #10 WAEC),
///                   1=Pie-Chart Sector Percentages/Angles (Ex. 17.4 #9 WAEC)
/// - `4`: Annular Sector / Shaded Concentric Ring Band (`θ/360° × π(R − r)(R + r)`)
class SectorSegmentAreaPreset {
  final String chipLabel;
  final int areaMode;
  final int variant;
  final bool useDiameter;
  final int piMode; // 0 = 22/7, 1 = 3.142, 2 = Exact π
  final String unit;
  final String p1;
  final String p2;
  final String p3;
  final String typoNote;

  const SectorSegmentAreaPreset({
    required this.chipLabel,
    required this.areaMode,
    this.variant = 0,
    this.useDiameter = false,
    this.piMode = 0,
    this.unit = 'cm',
    this.p1 = '',
    this.p2 = '',
    this.p3 = '',
    this.typoNote = '',
  });
}

/// Complete evaluated Sector & Segment Area result.
class SectorSegmentAreaResult {
  final int areaMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final String typoNotice;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<SectorSegmentAreaStep> steps;
  final SectorSegmentAreaCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const SectorSegmentAreaResult({
    required this.areaMode,
    this.ruleRecallTitle = '',
    this.ruleRecallBody = '',
    this.typoNotice = '',
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory SectorSegmentAreaResult.error({
    required int areaMode,
    required String message,
  }) {
    return SectorSegmentAreaResult(
      areaMode: areaMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const SectorSegmentAreaCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}