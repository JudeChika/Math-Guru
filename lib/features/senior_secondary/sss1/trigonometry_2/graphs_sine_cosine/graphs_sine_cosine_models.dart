import 'dart:math' as math;

/// Represents a single zero-skipped-step pedagogical card in the SS1
/// Trigonometry (2) — Graphs of Sine and Cosine Functions solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class TrigGraphStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 rule/theorem recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const TrigGraphStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// A single angle column inside an overflow-safe horizontally scrollable
/// Trigonometric Value Table (Tables 16.5–16.8).
class TrigTableColumn {
  final double angleDeg;
  final String angleHeaderLaTeX;
  final List<String> rowValuesLaTeX;

  const TrigTableColumn({
    required this.angleDeg,
    required this.angleHeaderLaTeX,
    required this.rowValuesLaTeX,
  });
}

/// Complete step-by-step Table of Values with row-by-row intermediate terms
/// cleanly rounded to 2 d.p. (fixing mixed-precision textbook tables).
class TrigValueTable {
  final String title;
  final String subtitle;
  final List<String> rowHeadersLaTeX;
  final List<TrigTableColumn> columns;

  /// When true (Mode 0), tapping any angle column jumps the live Unit-Circle
  /// Wave Animator slider directly to that angle.
  final bool tappableForAnimator;

  const TrigValueTable({
    required this.title,
    this.subtitle = '',
    required this.rowHeadersLaTeX,
    required this.columns,
    this.tappableForAnimator = false,
  });
}

/// Specification for any SS1/WAEC trigonometric curve of the general form:
///   y(θ) = a * sin(k * θ + phi1) + b * cos(m * θ + phi2) + c
/// where θ, phi1, and phi2 are measured in degrees.
class TrigCurveSpec {
  final double a;
  final double k;
  final double phi1;
  final double b;
  final double m;
  final double phi2;
  final double c;
  final String labelLaTeX;
  final String legendLabel;

  /// Primary curve renders in Crimson Red; secondary curve renders in Indigo.
  final bool isPrimary;

  /// 1-based playback step when this curve appears on the graph paper.
  final int stepIndex;

  const TrigCurveSpec({
    this.a = 0.0,
    this.k = 1.0,
    this.phi1 = 0.0,
    this.b = 0.0,
    this.m = 1.0,
    this.phi2 = 0.0,
    this.c = 0.0,
    this.labelLaTeX = '',
    this.legendLabel = '',
    this.isPrimary = true,
    this.stepIndex = 1,
  });

  /// Evaluates y(θ) accurately for any angle [thetaDeg] in degrees.
  double evaluate(double thetaDeg) {
    double y = c;
    if (a.abs() > 1e-12) {
      y += a * math.sin((k * thetaDeg + phi1) * math.pi / 180.0);
    }
    if (b.abs() > 1e-12) {
      y += b * math.cos((m * thetaDeg + phi2) * math.pi / 180.0);
    }
    return y;
  }
}

/// Semantic marker categories for plotted dots, roots, extrema & read-offs.
enum TrigMarkerKind {
  tablePoint,
  root,
  intersection,
  maximum,
  minimum,
  readOff,
}

/// A labelled point marker plotted on the true-scale graph paper.
class TrigGraphMarker {
  final double thetaDeg;
  final double yVal;
  final String label;
  final TrigMarkerKind kind;
  final int stepIndex;
  final bool dropVerticalLine;
  final bool dropHorizontalLine;
  final double labelOffsetX;
  final double labelOffsetY;
  final List<int> activeOnSteps;

  const TrigGraphMarker({
    required this.thetaDeg,
    required this.yVal,
    required this.label,
    required this.kind,
    required this.stepIndex,
    this.dropVerticalLine = false,
    this.dropHorizontalLine = false,
    this.labelOffsetX = 0.0,
    this.labelOffsetY = -16.0,
    this.activeOnSteps = const [],
  });
}

/// A vertical dashed line of symmetry (e.g. x = 60° for y = cos 3x).
class TrigSymmetryLine {
  final double thetaDeg;
  final String label;
  final int stepIndex;
  final List<int> activeOnSteps;

  const TrigSymmetryLine({
    required this.thetaDeg,
    required this.label,
    required this.stepIndex,
    this.activeOnSteps = const [],
  });
}

/// A horizontal dashed target line y = k used in Mode 4 (Horizontal-Line Root Finder).
class TrigHorizontalTarget {
  final double yTarget;
  final String label;
  final int stepIndex;
  final List<int> activeOnSteps;

  const TrigHorizontalTarget({
    required this.yTarget,
    required this.label,
    required this.stepIndex,
    this.activeOnSteps = const [],
  });
}

/// Complete scene specification for either the Split-Canvas Unit-Circle Wave
/// Animator (Mode 0) or the True-Scale Graph-Paper Plotter (Modes 1–4).
class TrigGraphCanvasData {
  final int totalSteps;

  /// Mode 0 flag switching between the Split-Canvas Unit-Circle Animator and
  /// the True-Scale Graph-Paper Plotter.
  final bool isUnitCircleAnimator;
  final int animatorWaveType; // 0 = sin θ, 1 = cos θ, 2 = Compare Both
  final double defaultSliderDeg;

  /// True-scale graph-paper axis bounds & major grid intervals (Modes 1–4).
  final double thetaMin;
  final double thetaMax;
  final double thetaMajorStep;
  final double yMin;
  final double yMax;
  final double yMajorStep;

  final List<TrigCurveSpec> curves;
  final List<TrigGraphMarker> markers;
  final List<TrigSymmetryLine> symmetryLines;
  final TrigHorizontalTarget? horizontalTarget;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const TrigGraphCanvasData({
    this.totalSteps = 1,
    this.isUnitCircleAnimator = false,
    this.animatorWaveType = 0,
    this.defaultSliderDeg = 30.0,
    this.thetaMin = 0.0,
    this.thetaMax = 360.0,
    this.thetaMajorStep = 30.0,
    this.yMin = -2.0,
    this.yMax = 2.0,
    this.yMajorStep = 1.0,
    this.curves = const [],
    this.markers = const [],
    this.symmetryLines = const [],
    this.horizontalTarget,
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

/// Curated 1-tap SS1 & WAEC Sine/Cosine Graph preset.
///
/// [graphMode] mapping:
/// - `0`: Unit-Circle to Wave Animator (`variant`: 0=sin, 1=cos, 2=both; `a1`: starting angle)
/// - `1`: 30°-Interval Table Evaluator (`variant`: 0=single term, 1=two terms; `fn1`/`fn2`: 0=sin, 1=cos)
/// - `2`: Single Curve Plotter & Table Builder (WAEC Max/Min/Roots/Symmetry)
/// - `3`: Dual-Curve Graphical Equation Solver (`y₁ = y₂`)
/// - `4`: Horizontal-Line Root Finder (`f(θ) = targetY`)
class TrigGraphPreset {
  final String chipLabel;
  final int graphMode;
  final int variant;
  final int fn1;
  final int fn2;
  final String a1;
  final String k1;
  final String phi1;
  final String b1;
  final String m1;
  final String phi2;
  final String c1;
  final String a2;
  final String k2;
  final String phi3;
  final String b2;
  final String m2;
  final String phi4;
  final String c2;
  final String thetaMin;
  final String thetaMax;
  final String thetaStep;
  final String targetY;
  final String typoNote;

  const TrigGraphPreset({
    required this.chipLabel,
    required this.graphMode,
    this.variant = 0,
    this.fn1 = 0,
    this.fn2 = 0,
    this.a1 = '',
    this.k1 = '',
    this.phi1 = '',
    this.b1 = '',
    this.m1 = '',
    this.phi2 = '',
    this.c1 = '',
    this.a2 = '',
    this.k2 = '',
    this.phi3 = '',
    this.b2 = '',
    this.m2 = '',
    this.phi4 = '',
    this.c2 = '',
    this.thetaMin = '',
    this.thetaMax = '',
    this.thetaStep = '',
    this.targetY = '',
    this.typoNote = '',
  });
}

/// Complete evaluated Graphs of Sine and Cosine result.
class TrigGraphResult {
  final int graphMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final String typoNotice;
  final TrigValueTable? valueTable;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<TrigGraphStep> steps;
  final TrigGraphCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const TrigGraphResult({
    required this.graphMode,
    this.ruleRecallTitle = '',
    this.ruleRecallBody = '',
    this.typoNotice = '',
    this.valueTable,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory TrigGraphResult.error({
    required int graphMode,
    required String message,
  }) {
    return TrigGraphResult(
      graphMode: graphMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const TrigGraphCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}