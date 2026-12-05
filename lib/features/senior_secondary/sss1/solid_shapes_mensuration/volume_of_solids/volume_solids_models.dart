/// Represents a single zero-skipped-step pedagogical card in the SS1
/// Solid Shapes: Mensuration — Volume of Solid Shapes solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class SolidVolumeStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 formula/theorem recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const SolidVolumeStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// 3D solid family rendered on the Volume & Cross-Section Canvas.
enum SolidVolumeKind {
  cube,
  cuboid,
  triangularPrism,
  trapezoidalPrism,
  cylinder,
  cone,
  pyramid,
  liquidTransfer, // Two containers side-by-side showing V₁ = V₂ water transfer
  ratioComparison, // Cylinder vs. Cone (3 : 1 volume ratio) side-by-side
}

/// Complete scene specification for the 3D Volume & Cross-Section Board.
class SolidVolumeCanvasData {
  final int totalSteps;
  final SolidVolumeKind visualKind;
  final String unit;

  // Primary dimensions for proportional 3D rendering
  final double dim1; // Cube s, Cuboid x, Cyl/Cone r1, Prism a, Pyramid l
  final double dim2; // Cuboid y, Cyl/Cone h1, Prism b, Pyramid w
  final double dim3; // Cuboid z, Cone slant l, Prism c / trap h, Pyramid h
  final double dim4; // Prism length L, Transfer r2

  final double fillFraction; // 1.0 = full, 0.5 = half-full, etc.
  final double secondHeightVal; // Transferred height h2 in liquidTransfer mode
  final bool transferFromCone; // Container 1 is cone vs cylinder
  final bool transferToCone; // Container 2 is cone vs cylinder

  final double crossSectionArea;
  final double totalVolume;
  final double litresCapacity;

  /// Step indices when specific 3D layers glow deep orange during playback.
  final List<int> baseHighlightSteps;
  final List<int> heightHighlightSteps;
  final List<int> volumeHighlightSteps;

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String bottomSummaryLaTeX;

  const SolidVolumeCanvasData({
    this.totalSteps = 1,
    this.visualKind = SolidVolumeKind.cube,
    this.unit = 'cm',
    this.dim1 = 5.0,
    this.dim2 = 5.0,
    this.dim3 = 5.0,
    this.dim4 = 5.0,
    this.fillFraction = 1.0,
    this.secondHeightVal = 0.0,
    this.transferFromCone = false,
    this.transferToCone = false,
    this.crossSectionArea = 25.0,
    this.totalVolume = 125.0,
    this.litresCapacity = 0.125,
    this.baseHighlightSteps = const [],
    this.heightHighlightSteps = const [],
    this.volumeHighlightSteps = const [],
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

/// Pre-configured SS1 & WAEC Volume of Solid Shapes preset for 1-tap loading.
///
/// [volMode] mapping:
/// - `0`: Cube, Cuboid & Prism Volume Studio
///        `variant`: 0=Cube (subVariant 0=Forward, 1=Reverse Edge from V),
///                   1=Cuboid (subVariant 0=Forward, 1=Reverse Height z from V),
///                   2=Triangular Prism (subVariant 0=2 Legs a,b & L, 1=Leg & Hypotenuse & L, 2=Base, Height & L),
///                   3=Trapezoidal Prism (subVariant 0=Direct Height h, 1=Slant Side s -> Pythagoras h)
/// - `1`: Cylinder Volume, Reverse Dimensions & Litres Capacity
///        `variant`: 0=Forward Volume & Litres (with optional fillFraction e.g. 1 or 0.5),
///                   1=Reverse Height h (given V & r/d),
///                   2=Reverse Radius r (given V & h)
/// - `2`: Cone & Pyramid Volume Studio
///        `variant`: 0=Cone from r/d & Height h (with optional fillFraction),
///                   1=Cone from r/d & Slant Height l (Pythagoras h first!),
///                   2=Cone from Base Area A & Height h,
///                   3=Reverse Cone (subVariant 0=Find r given V & h, 1=Find h given V & r),
///                   4=Square / Rectangular Pyramid (V = 1/3 × Base Area × h)
/// - `3`: Liquid-Transfer & Melting Conservation Solver (`V₁ = V₂ → h₂`)
///        `variant`: 0=Cylinder → Cylinder, 1=Cone → Cylinder, 2=Cylinder → Cone
/// - `4`: 1/3 Volume Ratio Lab (`Cylinder vs. Cone` & `Prism vs. Pyramid`)
class SolidVolumePreset {
  final String chipLabel;
  final int volMode;
  final int variant;
  final int subVariant;
  final bool useDiameter;
  final int piMode; // 0 = 22/7, 1 = 3.142, 2 = Exact π
  final String unit;
  final String p1;
  final String p2;
  final String p3;
  final String p4;
  final String typoNote;

  const SolidVolumePreset({
    required this.chipLabel,
    required this.volMode,
    this.variant = 0,
    this.subVariant = 0,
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

/// Complete evaluated Volume of Solid Shapes result.
class SolidVolumeResult {
  final int volMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final String typoNotice;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<SolidVolumeStep> steps;
  final SolidVolumeCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const SolidVolumeResult({
    required this.volMode,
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

  factory SolidVolumeResult.error({
    required int volMode,
    required String message,
  }) {
    return SolidVolumeResult(
      volMode: volMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const SolidVolumeCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}