/// Represents a single pedagogical step in the Other Bases to Base 10 solver.
class OtherToBase10Step {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const OtherToBase10Step({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates all visual elements for the Interactive Place-Value Expansion Visualizer.
class OtherToBase10CanvasData {
  final String headerLaTeX;
  final String subHeaderLaTeX;

  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;

  final String mainBoxLaTeX; // Place-Value Table / Bridge Diagram rendered via Math.tex
  final String bottomSummaryLaTeX;

  const OtherToBase10CanvasData({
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

/// Pre-configured examination & practice preset for instant one-tap loading.
class OtherToBase10Preset {
  final String chipLabel;
  final int mode;
  // 0: Convert from Base b (2–16) to Base 10 (Shows BOTH Expanded Notation & Repeated Multiplication)
  // 1: Two-Stage Bridge Conversion: Base b1 -> Base 10 -> Base b2 (Classic WAEC/NECO question)
  final String numberInput;
  final String sourceBaseInput;
  final String targetBaseInput; // Used in Mode 1

  const OtherToBase10Preset({
    required this.chipLabel,
    required this.mode,
    required this.numberInput,
    required this.sourceBaseInput,
    this.targetBaseInput = '10',
  });
}

/// Holds the complete evaluated results, line-by-line workings, steps, and visualizer state.
class OtherToBase10Result {
  final int mode;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<OtherToBase10Step> steps;
  final OtherToBase10CanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const OtherToBase10Result({
    required this.mode,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory OtherToBase10Result.error({
    required int mode,
    required String message,
  }) {
    return OtherToBase10Result(
      mode: mode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const OtherToBase10CanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}