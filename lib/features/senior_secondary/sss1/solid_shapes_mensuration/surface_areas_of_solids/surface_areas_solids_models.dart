/// Represents a single zero-skipped-step pedagogical card in the SS1
/// Solid Shapes: Mensuration — Surface Areas of Solids solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class SolidSurfaceStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 formula/theorem recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const SolidSurfaceStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// 3D solid family rendered on the Split-Canvas (3D Isometric + 2D Unfolded Net).
enum SolidSurfaceKind {
  cube,
  cuboid,
  cylinder,
  cone,
  triangularPrism,
  trapezoidalPrism,
  squarePyramid,
}

/// Complete scene specification for the 3D Isometric + 2D Net Board.
class SolidSurfaceCanvasData {
  final int totalSteps;
  final SolidSurfaceKind solidKind;
  final String unit;

  // Normalized / real dimensions for proportional 3D & net rendering
  final double dim1; // Cube s, Cuboid x, Cyl/Cone r, Prism a, Pyramid s
  final double dim2; // Cuboid y, Cyl/Cone h, Prism b, Pyramid h
  final double dim3; // Cuboid z, Cone l, Prism c / s, Pyramid l_face
  final double dim4; // Prism length L, Pyramid slant corner edge e

  /// Closure case for Cylinder (0=hollow open, 1=one end closed, 2=both closed)
  /// or Cube/Cuboid (0=closed 6 faces, 1=open top 5 faces, 2=4 walls only).
  final int closureCase;

  // Computed surface areas
  final double baseOrEndArea;
  final double lateralArea;
  final double totalSurfaceArea;

  /// Step indices when specific 3D/net parts glow deep orange during playback.
  final List<int> baseHighlightSteps;
  final List<int> lateralHighlightSteps;
  final List<int> totalHighlightSteps;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const SolidSurfaceCanvasData({
    this.totalSteps = 1,
    this.solidKind = SolidSurfaceKind.cube,
    this.unit = 'cm',
    this.dim1 = 5.0,
    this.dim2 = 5.0,
    this.dim3 = 5.0,
    this.dim4 = 5.0,
    this.closureCase = 0,
    this.baseOrEndArea = 25.0,
    this.lateralArea = 100.0,
    this.totalSurfaceArea = 150.0,
    this.baseHighlightSteps = const [],
    this.lateralHighlightSteps = const [],
    this.totalHighlightSteps = const [],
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

/// Pre-configured SS1 & WAEC Surface Area of Solids preset for 1-tap loading.
///
/// [solidMode] mapping:
/// - `0`: Cube & Cuboid Surface Area Studio
///        `variant`: 0=Cube (closureCase 0=Closed, 1=Open-Top, 2=Reverse Edge from SA),
///                   1=Cuboid (closureCase 0=Closed 6-Face, 1=Open-Top 5-Face, 2=4 Walls Only, 3=Reverse Height z)
/// - `1`: Cylinder Surface Area Studio (All 3 Closure Cases + Reverse Height)
///        `variant`: 0=Hollow (Both Open), 1=One End Closed, 2=Both Ends Closed, 3=Reverse Height h
/// - `2`: Cone Surface Area & Sector-Folded Cone Studio
///        `variant`: 0=Given r/d & Slant l, 1=Given r/d & Height h, 2=Folded from Sector (l & θ)
/// - `3`: Triangular & Trapezoidal Prism Surface Area Studio
///        `variant`: 0=Right-Triangular Prism (legs a, b & length L),
///                   1=General Triangular Prism (sides a, b, c & length L),
///                   2=Trapezoidal Prism (top a, bottom b, slant s, length L)
/// - `4`: Regular Square-Based Pyramid Surface Area Studio
///        `variant`: 0=Given Base Side s & Height h, 1=Given Base Side s & Face Slant l_face
class SolidSurfacePreset {
  final String chipLabel;
  final int solidMode;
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

  const SolidSurfacePreset({
    required this.chipLabel,
    required this.solidMode,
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

/// Complete evaluated Surface Area of Solids result.
class SolidSurfaceResult {
  final int solidMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final String typoNotice;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<SolidSurfaceStep> steps;
  final SolidSurfaceCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const SolidSurfaceResult({
    required this.solidMode,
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

  factory SolidSurfaceResult.error({
    required int solidMode,
    required String message,
  }) {
    return SolidSurfaceResult(
      solidMode: solidMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const SolidSurfaceCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}