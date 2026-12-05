/// Represents a single zero-skipped-step pedagogical card in the SS1
/// Solid Shapes: Mensuration — Surface Area and Volume of Frustum solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class FrustumStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 formula/theorem recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const FrustumStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// 3D frustum visual mode rendered on the Frustum & Similar-Triangles Canvas.
enum FrustumVisualKind {
  conicalVolume, // 3D conical frustum + ghost removed apex cone (showing x, h, R, r)
  conicalSurface, // 3D conical frustum highlighting slant height l_f & open/closed circular ends
  bucketTransfer, // Inverted frustum bucket pouring into receiving cylinder (V_bucket = V_cyl)
  pyramidalFrustum, // 3D square-based pyramidal frustum + ghost apex pyramid
}

/// Complete scene specification for the 3D Frustum & Similar-Triangles Board.
class FrustumCanvasData {
  final int totalSteps;
  final FrustumVisualKind visualKind;
  final String unit;

  final double topDim; // Top radius r_top (or top square side a)
  final double bottomDim; // Bottom radius r_bot (or bottom square side b)
  final double heightH; // Vertical height/depth h of frustum
  final double apexHeightX; // Ghost removed top cone/pyramid height x
  final double slantHeightLf; // Slant height l_f of frustum
  final int closureCase; // 0 = Open both ends, 1 = Bottom closed (bucket), 2 = Both ends closed

  // Liquid transfer parameters (used when visualKind == bucketTransfer)
  final double cylinderRadiusRc;
  final double cylinderWaterDepth;

  // Computed outputs
  final double primaryValue;
  final double secondaryValue;

  /// Step indices when specific 3D layers glow deep orange during playback.
  final List<int> apexHighlightSteps;
  final List<int> slantHighlightSteps;
  final List<int> bodyHighlightSteps;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const FrustumCanvasData({
    this.totalSteps = 1,
    this.visualKind = FrustumVisualKind.conicalVolume,
    this.unit = 'cm',
    this.topDim = 5.0,
    this.bottomDim = 7.0,
    this.heightH = 9.0,
    this.apexHeightX = 22.5,
    this.slantHeightLf = 9.22,
    this.closureCase = 0,
    this.cylinderRadiusRc = 20.0,
    this.cylinderWaterDepth = 40.3,
    this.primaryValue = 1027.7,
    this.secondaryValue = 0.0,
    this.apexHighlightSteps = const [],
    this.slantHighlightSteps = const [],
    this.bodyHighlightSteps = const [],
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

/// Pre-configured SS1 & WAEC Frustum preset for instant 1-tap loading.
///
/// [frustumMode] mapping:
/// - `0`: Conical Frustum Volume Studio (Similar-Triangles Apex Proof + Direct Formula)
/// - `1`: Conical Frustum Surface Area Studio
///        `variant`: 0 = Vertical Height h Given, 1 = Frustum Slant Height l_f Given,
///                   2 = Original Full Cone & Removed Top Cone Given
///        `closureCase`: 0 = Open Both Ends (Lampshade), 1 = Bucket (Bottom Closed), 2 = Closed Both Ends
/// - `2`: Bucket-to-Cylinder Liquid Transfer Solver (`V_bucket = V_cylinder → h_water`)
/// - `3`: Square-Based Pyramidal Frustum Studio (`a`, `b`, and `h` or `l_f`)
class FrustumPreset {
  final String chipLabel;
  final int frustumMode;
  final int variant;
  final int closureCase;
  final bool useDiameter;
  final int piMode; // 0 = 22/7, 1 = 3.142, 2 = Exact π
  final String unit;
  final String p1;
  final String p2;
  final String p3;
  final String p4;
  final String typoNote;

  const FrustumPreset({
    required this.chipLabel,
    required this.frustumMode,
    this.variant = 0,
    this.closureCase = 0,
    this.useDiameter = false,
    this.piMode = 0,
    this.unit = 'cm',
    this.p1 = '',
    this.p2 = '',
    this.p3 = '',
    this.p4 = '',
    this.typoNote = '',
  });
}

/// Complete evaluated Frustum result.
class FrustumResult {
  final int frustumMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final String typoNotice;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<FrustumStep> steps;
  final FrustumCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const FrustumResult({
    required this.frustumMode,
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

  factory FrustumResult.error({
    required int frustumMode,
    required String message,
  }) {
    return FrustumResult(
      frustumMode: frustumMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const FrustumCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}