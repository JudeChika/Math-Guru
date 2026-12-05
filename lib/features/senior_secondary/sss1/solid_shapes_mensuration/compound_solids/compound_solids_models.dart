/// Represents a single zero-skipped-step pedagogical card in the SS1
/// Solid Shapes: Mensuration — Surface Areas and Volumes of Compound Shapes solver.
/// Every element in [mathLinesLaTeX] is rendered on its own dedicated vertical
/// line via `Math.tex`.
class CompoundSolidStep {
  final int stepNumber;
  final String ruleUsed;
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  /// Marks Step 1 formula/theorem recall cards for highlighted amber styling.
  final bool isRuleRecall;

  const CompoundSolidStep({
    required this.stepNumber,
    required this.ruleUsed,
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
    this.isRuleRecall = false,
  });
}

/// 3D / 2D composite visual family rendered on the Compound Shapes Canvas.
enum CompoundVisualKind {
  coneOnCylinder, // Hut, tent, silo, or bullet (cone mounted on cylinder)
  hemisphereOnCylinder, // Cylinder surmounted by 1 hemisphere (dome/bowl)
  capsule, // Cylinder with 2 hemispherical caps (drug capsule)
  doubleConePencil, // Cylinder sharpened into 2 cones at both ends
  steppedLPrism, // Extruded L-shaped cross-section prism
  cylindricalWedge, // Sector slice of a right circular cylinder
  joinedSemicircles, // 2D Example 18 WAEC joined semicircles (PXROY)
  archWindow, // 2D Ex. 18.4 #7 WAEC rectangle + semicircular top
  squareCutOut, // 2D Rev. Ex. 18 #7 & #15 square with circular/sector cut-out
}

/// Complete scene specification for the Compound 3D & 2D Canvas Board.
class CompoundSolidCanvasData {
  final int totalSteps;
  final CompoundVisualKind visualKind;
  final String unit;

  // Geometric parameters for proportional rendering
  final double radiusOrWidth; // r (or square side s / L-prism width W)
  final double height1; // h_cyl (or rect height / L-prism tall H / big R)
  final double height2; // h_cone (or step height / small r)
  final double slantOrExtra; // slant height l (or step width / depth d)
  final double depthOrAngle; // extrusion depth d or sector angle θ°
  final bool closedBase; // whether bottom base of cone+cylinder is closed

  // Computed outputs
  final double surfaceAreaVal;
  final double volumeVal;

  /// Step indices when specific parts glow deep orange during playback.
  final List<int> part1HighlightSteps;
  final List<int> part2HighlightSteps;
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

  const CompoundSolidCanvasData({
    this.totalSteps = 1,
    this.visualKind = CompoundVisualKind.coneOnCylinder,
    this.unit = 'cm',
    this.radiusOrWidth = 10.0,
    this.height1 = 30.0,
    this.height2 = 15.0,
    this.slantOrExtra = 18.03,
    this.depthOrAngle = 120.0,
    this.closedBase = true,
    this.surfaceAreaVal = 0.0,
    this.volumeVal = 0.0,
    this.part1HighlightSteps = const [],
    this.part2HighlightSteps = const [],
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

/// Pre-configured SS1 & WAEC Compound Shapes preset for instant 1-tap loading.
///
/// [compMode] mapping:
/// - `0`: Cone + Cylinder Composite Studio (Hut, Tent, Silo & Bullet)
///        `variant`: 0 = Open Floor (Tent/Hut), 1 = Closed Base (Silo/Bullet)
/// - `1`: Cylinder + Hemisphere(s) Studio (Bowl Dome & Drug Capsule)
///        `variant`: 0 = 1 Hemisphere on Closed Cylinder,
///                   1 = 2 Hemispheres (Capsule; `subVariant`: 0 = h_cyl given, 1 = Total Length L given)
/// - `2`: Cylinder + 2 Cones Studio (Double-Sharpened Pencil)
/// - `3`: Stepped L-Prism & Cylindrical Wedge Slice Studio
///        `variant`: 0 = Stepped L-Prism (`p1=W, p2=H, p3=h_step, p4=w_step, p5=depth d`),
///                   1 = Cylindrical Wedge Slice (`p1=r or d, p2=height h, p3=sector angle θ°`)
/// - `4`: Compound 2D Semicircular & Square Cut-Out Regions
///        `variant`: 0 = Joined Semicircles (`p1=Big R, p2=Small r`),
///                   1 = Rectangle + Semicircular Arch Window (`p1=Semicircle r, p2=Rect h`),
///                   2 = Square Minus Circle/Sector Cut-Out (`p1=Square s, p2=Radius r, p3=Angle θ°`)
class CompoundSolidPreset {
  final String chipLabel;
  final int compMode;
  final int variant;
  final int subVariant;
  final bool useDiameter;
  final int piMode; // 0 = 22/7, 1 = 3.142, 2 = Exact π
  final String unit;
  final String p1;
  final String p2;
  final String p3;
  final String p4;
  final String p5;
  final String typoNote;

  const CompoundSolidPreset({
    required this.chipLabel,
    required this.compMode,
    this.variant = 0,
    this.subVariant = 0,
    this.useDiameter = false,
    this.piMode = 0,
    this.unit = 'cm',
    this.p1 = '',
    this.p2 = '',
    this.p3 = '',
    this.p4 = '',
    this.p5 = '',
    this.typoNote = '',
  });
}

/// Complete evaluated Compound Shapes result.
class CompoundSolidResult {
  final int compMode;
  final String ruleRecallTitle;
  final String ruleRecallBody;
  final String typoNotice;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<CompoundSolidStep> steps;
  final CompoundSolidCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const CompoundSolidResult({
    required this.compMode,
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

  factory CompoundSolidResult.error({
    required int compMode,
    required String message,
  }) {
    return CompoundSolidResult(
      compMode: compMode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const CompoundSolidCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}