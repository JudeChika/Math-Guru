/// Represents a single pedagogical step in Number Base Basic Operations (+, -, ×, ÷).
class NumberBaseOpStep {
  final String title;
  final String description;
  final List<String> mathLinesLaTeX;

  const NumberBaseOpStep({
    required this.title,
    required this.description,
    required this.mathLinesLaTeX,
  });
}

/// Encapsulates visual elements for the Interactive Column Working Visualizer.
class NumberBaseOpCanvasData {
  final String headerLaTeX;
  final String subHeaderLaTeX;

  final String card1Title;
  final String card1LaTeX;
  final String card2Title;
  final String card2LaTeX;
  final String card3Title;
  final String card3LaTeX;

  final String mainBoxLaTeX; // Column Working / Long Division Layout rendered via Math.tex
  final String bottomSummaryLaTeX;

  const NumberBaseOpCanvasData({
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
class NumberBaseOpPreset {
  final String chipLabel;
  final int mode;
  // 0: Addition (+), 1: Subtraction (-), 2: Multiplication (×), 3: Division (÷)
  final String operand1;
  final String operand2;
  final String operand3; // Optional 3rd number for Addition
  final String baseInput;

  const NumberBaseOpPreset({
    required this.chipLabel,
    required this.mode,
    required this.operand1,
    required this.operand2,
    this.operand3 = '',
    required this.baseInput,
  });
}

/// Holds the complete evaluated results, line-by-line workings, steps, and visualizer state.
class NumberBaseOpResult {
  final int mode;
  final Map<String, String> finalAnswersLaTeX;
  final List<String> workingsLaTeX;
  final List<NumberBaseOpStep> steps;
  final NumberBaseOpCanvasData canvasData;
  final bool valid;
  final String? errorMessage;

  const NumberBaseOpResult({
    required this.mode,
    required this.finalAnswersLaTeX,
    required this.workingsLaTeX,
    required this.steps,
    required this.canvasData,
    this.valid = true,
    this.errorMessage,
  });

  factory NumberBaseOpResult.error({
    required int mode,
    required String message,
  }) {
    return NumberBaseOpResult(
      mode: mode,
      finalAnswersLaTeX: const {},
      workingsLaTeX: const [],
      steps: const [],
      canvasData: const NumberBaseOpCanvasData(),
      valid: false,
      errorMessage: message,
    );
  }
}