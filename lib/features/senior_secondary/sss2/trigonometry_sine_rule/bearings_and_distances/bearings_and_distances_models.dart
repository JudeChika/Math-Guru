import 'dart:ui';

/// Data models for SS2 Chapter 5: Trigonometry (1) — The Sine Rule,
/// Subtopic 3: Bearings, Distances & Real-Life Applications (+ Chapter 5 Summary).
/// Covers Section 5.3, Worked Examples 6 & 7 (Figs. 5.14 & 5.15), all 10
/// exercises in Exercise 5c (compass/3-figure bearings, East–West baselines,
/// two ships from port, two-leg journeys/flights, hanging strings, detours,
/// stay wires, and angles of elevation), and the Chapter 5 Master Summary (p. 55)
/// with zero skipped steps.

/// Represents a single zero-skipped-step pedagogical card in the Bearings &
/// Distances module. Every element in [mathLinesLaTeX] is rendered on its own
/// dedicated vertical line via `Math.tex` and included in full inside Section 3
/// (Exam-Ready Solution Protocol).
class BearingsDistancesStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 / rule recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const BearingsDistancesStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// Visual board rendering family for the Bearings & Distances CustomPainter.
enum BearingsVisualKind {
  compassRoseBoard, // Mode 0 & Mode 5: Compass rose (N, E, S, W), clockwise 3-figure bearing arc & reverse back-bearing
  navigationTriangleBoard, // Modes 1, 2 & 3: True-to-scale 2D map coordinates with vertical North arrows at vertices & interior angles
  elevationAndWiresBoard, // Mode 4: Real-life applications (stay wires / hanging strings / building angles of elevation)
}

/// Complete scene specification for the Pan & Zoom CustomPainter Board.
class BearingsCanvasData {
  final int totalSteps;
  final BearingsVisualKind visualKind;

  // Mode 0: Compass Rose & Back-Bearing fields
  final double bearingDeg; // 3-figure bearing in [0, 360)
  final double backBearingDeg; // Reverse bearing (bearing ± 180°)
  final String threeFigureText; // e.g. "216°"
  final String compassText; // e.g. "S36°W"
  final String backBearingText; // e.g. "036° (N36°E)"

  // Modes 1, 2, 3: True 2D Navigation Map Coordinates (East = +x, North = +y)
  final Offset pt1; // e.g. Y or P or A or X
  final Offset pt2; // e.g. X or A or B or Y
  final Offset pt3; // e.g. T or B or C or Z
  final String v1Label;
  final String v2Label;
  final String v3Label;
  final bool showNorthAtV1;
  final bool showNorthAtV2;
  final bool showNorthAtV3;
  final String side12Label; // Between pt1 and pt2
  final String side23Label; // Between pt2 and pt3
  final String side13Label; // Between pt1 and pt3
  final String angle1Label; // Interior angle at pt1
  final String angle2Label; // Interior angle at pt2
  final String angle3Label; // Interior angle at pt3
  final bool showPerpendicularFoot; // For WAEC Q6(b) distance from Y to XZ
  final Offset? perpFootPt;
  final String perpLabel;
  final String mapSubtitle;

  // Mode 4: Elevation & Physical Applications fields
  final String appSubKind; // "elevationSameSide", "poleWires", "hangingMass"
  final double appAngle1Deg;
  final double appAngle2Deg;
  final String appBaseLabel;
  final String appLeg1Label;
  final String appLeg2Label;
  final String appHeightLabel;
  final String appTopAngleLabel;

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

  const BearingsCanvasData({
    this.totalSteps = 1,
    this.visualKind = BearingsVisualKind.navigationTriangleBoard,
    this.bearingDeg = 45.0,
    this.backBearingDeg = 225.0,
    this.threeFigureText = '045°',
    this.compassText = 'N45°E',
    this.backBearingText = '225° (S45°W)',
    this.pt1 = Offset.zero,
    this.pt2 = const Offset(100, 0),
    this.pt3 = const Offset(50, -80),
    this.v1Label = 'Y',
    this.v2Label = 'X',
    this.v3Label = 'T',
    this.showNorthAtV1 = true,
    this.showNorthAtV2 = true,
    this.showNorthAtV3 = false,
    this.side12Label = '',
    this.side23Label = '',
    this.side13Label = '',
    this.angle1Label = '',
    this.angle2Label = '',
    this.angle3Label = '',
    this.showPerpendicularFoot = false,
    this.perpFootPt,
    this.perpLabel = '',
    this.mapSubtitle = '',
    this.appSubKind = 'elevationSameSide',
    this.appAngle1Deg = 25.0,
    this.appAngle2Deg = 37.0,
    this.appBaseLabel = '',
    this.appLeg1Label = '',
    this.appLeg2Label = '',
    this.appHeightLabel = '',
    this.appTopAngleLabel = '',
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

/// Pre-configured SS2 & WAEC preset for Section 5.3: Bearings & Distances.
///
/// [toolMode] mapping:
/// - `0`: Compass ↔ 3-Figure Bearing & Back-Bearing Converter (`p1 = bearing like S36°W or 216`)
/// - `1`: East–West Baseline Two-Point Bearings (Example 6, Ex. 5c Q1 & Q4)
///   * `p1 = baseline |YX|` (X due East of Y), `p2 = bearing of T from Y` (West point), `p3 = bearing of T from X` (East point)
/// - `2`: Two Ships / Objects from Port P (Example 7 & Ex. 5c Q5)
///   * `subOption = 0`: Given `|PA|` (`p1 = bearing P→A`, `p2 = bearing P→B`, `p3 = |PA|`, `p4 = bearing A→B`) — Example 7
///   * `subOption = 1`: Given `|AB|` (`p1 = bearing P→A`, `p2 = bearing P→B`, `p3 = |AB|`, `p4 = bearing B→A`) — Ex. 5c Q5
/// - `3`: Two-Leg Journey / Flight Path (Ex. 5c Q2, Q3 & Q6 WAEC)
///   * `subOption = 0`: Given final bearing from Start (`p1 = leg 1 bearing`, `p2 = leg 1 dist`, `p3 = leg 2 bearing`, `p4 = final bearing from Start`) — Q2 & Q6
///   * `subOption = 1`: Given final distance `|AC|` from Start (`p1 = leg 1 bearing`, `p2 = leg 1 dist`, `p3 = leg 2 bearing`, `p4 = final distance |AC|`) — Q3
/// - `4`: Real-Life Applications (Hanging Strings, Detours, Stay Wires & Angles of Elevation — Ex. 5c Q7–Q10)
///   * `subOption = 0`: Two Base Angles & Included Base (Q9 stay wires: `p1 = angle A`, `p2 = angle B`, `p3 = base |AB|`)
///   * `subOption = 1`: Two Angles & Slanted Side (Q7 hanging mass & Q8 aircraft detour: `p1 = angle opp. known side`, `p2 = other base angle`, `p3 = known slanted side`)
///   * `subOption = 2`: Two Angles of Elevation on Same Side of Building (Q10: `p1 = far angle α`, `p2 = near angle β`, `p3 = distance |AB|`)
/// - `5`: Chapter 5 Master Summary Reference (Page 55)
class BearingsDistancesPreset {
  final String chipLabel;
  final int toolMode;
  final int subOption;
  final String p1;
  final String p2;
  final String p3;
  final String p4;
  final String unit;

  const BearingsDistancesPreset({
    required this.chipLabel,
    required this.toolMode,
    this.subOption = 0,
    this.p1 = '',
    this.p2 = '',
    this.p3 = '',
    this.p4 = '',
    this.unit = 'm',
  });
}

/// Complete evaluated result for Bearings, Distances & Applications.
class BearingsDistancesResult {
  final int toolMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final List<String> givenSummaryItems;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<BearingsDistancesStep> steps;
  final BearingsCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const BearingsDistancesResult({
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

  factory BearingsDistancesResult.error({
    required int toolMode,
    required String message,
  }) {
    return BearingsDistancesResult(
      toolMode: toolMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const BearingsCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}