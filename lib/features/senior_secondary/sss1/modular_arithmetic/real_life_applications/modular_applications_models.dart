/// Represents a single pedagogical step in Real-Life Applications of Modular Arithmetic.
class ModularAppStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const ModularAppStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual elements for CustomPainters (Star Cycle, Circular Track, Mod Disc) & Summary Tables.
class ModularAppCanvasData {
  final int visualType;
  // 0: 7-Day Rotational Star Cycle Painter
  // 1: Circular Running Track Painter
  // 2: Clockwise/Anticlockwise Mod-m Disc Painter
  // 3: LaTeX Summary Table (Market Days / Meetings / Age)

  final List<int> visitedDayIndices; // For Star Cycle Painter (0=Sun..6=Sat)
  final double trackLength; // For Track Painter
  final double distanceRun; // For Track Painter
  final int discModulus; // For Mod-m Disc Painter
  final int discStart; // For Mod-m Disc Painter
  final int discEnd; // For Mod-m Disc Painter

  final String headerLaTeX;
  final String subHeaderLaTeX;
  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;
  final String mainBoxLaTeX;
  final String bottomSummaryLaTeX;

  const ModularAppCanvasData({
    this.visualType = 3,
    this.visitedDayIndices = const [],
    this.trackLength = 440,
    this.distanceRun = 900,
    this.discModulus = 6,
    this.discStart = 0,
    this.discEnd = 0,
    this.headerLaTeX = '',
    this.subHeaderLaTeX = '',
    this.card1Title = '',
    this.card1LaTeX = '',
    this.card2Title = '',
    this.card2LaTeX = '',
    this.card3Title = '',
    this.card3LaTeX = '',
    this.mainBoxLaTeX = '',
    this.bottomSummaryLaTeX = '',
  });
}

/// Pre-configured practice & examination preset.
class ModularAppPreset {
  final String chipLabel;
  final int mode;
  // 0: Rotational Duty / Shift Schedule (Drivers, Security Men, Doctor Call Duty)
  // 1: Market Days & Recurring Weekly Meetings (Forward / Backward / Exact Dates)
  // 2: Circular Track Distance Modulo Problem
  // 3: Clockwise / Anticlockwise Modular Disc (WAEC Standard)
  // 4: Age & Birth-Year Difference
  final String input1;
  final String input2;
  final String input3;
  final String input4;
  final String subOption;

  const ModularAppPreset({
    required this.chipLabel,
    required this.mode,
    required this.input1,
    this.input2 = '',
    this.input3 = '',
    this.input4 = '',
    this.subOption = '',
  });
}

/// Holds the complete evaluated results, line-by-line workings, steps, and visualizer state.
class ModularAppResult {
  final int mode;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<ModularAppStep> steps;
  final ModularAppCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const ModularAppResult({
    required this.mode,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory ModularAppResult.error({
    required int mode,
    required String message,
  }) {
    return ModularAppResult(
      mode: mode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const ModularAppCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}