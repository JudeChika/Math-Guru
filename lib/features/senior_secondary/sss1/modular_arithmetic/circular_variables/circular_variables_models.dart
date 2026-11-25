/// Represents a single pedagogical step in Circular Variables & Modular Arithmetic.
class CircularVarStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const CircularVarStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual data for the Clock Face Painter, 7-Day Wheel Painter, or Residue Table.
class CircularVarCanvasData {
  final int visualType; // 0: Clock Face, 1: 7-Day Week Wheel, 2: Residue/Congruence Table
  final int startIndex; // Clock hour (1–12) or Day index (0=Sun..6=Sat)
  final int endIndex; // Landing clock hour (1–12) or Day index (0–6)
  final String startLabel;
  final String endLabel;
  final int stepsMoved;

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

  const CircularVarCanvasData({
    this.visualType = 2,
    this.startIndex = 0,
    this.endIndex = 0,
    this.startLabel = '',
    this.endLabel = '',
    this.stepsMoved = 0,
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
class CircularVarPreset {
  final String chipLabel;
  final int mode;
  // 0: 12-Hour Clock Arithmetic (e.g. Reference 7:00 a.m. + 6, 8, 12, 14, 20 hrs)
  // 1: Days of the Week Cyclic Wheel (e.g. Reference Sunday + 6, 18, 24 days)
  // 2: Set of Integers in Modulo m (Z_m) & Equivalence Classes
  // 3: Simplify a (mod m) & Compare Two Integers for Congruence
  final String input1;
  final String input2;
  final String input3;

  const CircularVarPreset({
    required this.chipLabel,
    required this.mode,
    required this.input1,
    this.input2 = '',
    this.input3 = '',
  });
}

/// Holds the complete evaluated results, workings, steps, and visualizer state.
class CircularVarResult {
  final int mode;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<CircularVarStep> steps;
  final CircularVarCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const CircularVarResult({
    required this.mode,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory CircularVarResult.error({
    required int mode,
    required String message,
  }) {
    return CircularVarResult(
      mode: mode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const CircularVarCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}